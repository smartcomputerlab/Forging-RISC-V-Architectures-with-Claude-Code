package rv32i

import chisel3._
import chisel3.util._

/** A video mode: the timing of the HDMI (DVI) signal and where the 320 x 180 framebuffer goes on the screen.
  * Pixel clock: 74 MHz for 720p (the PLL's nearest to the standard 74.25 MHz from 25 MHz: -0.34 %, 59.8 Hz),
  * 25 MHz for 640 x 480 (the fallback, as LiteX's video on this board). */
case class VideoMode(name: String, hActive: Int, hFront: Int, hSync: Int, hBack: Int,
                     vActive: Int, vFront: Int, vSync: Int, vBack: Int, syncPositive: Boolean,
                     scale: Int, xOff: Int, yOff: Int) {
  val hTotal = hActive + hFront + hSync + hBack
  val vTotal = vActive + vFront + vSync + vBack
  require(isPow2(scale))
  require(xOff + Video.FbW * scale <= hActive && yOff + Video.FbH * scale <= vActive)
}

object VideoMode {
  /** CEA-861 1280 x 720 at 60 Hz (VIC 4): the framebuffer scaled 4 times fills the screen exactly. */
  val hd720 = VideoMode("1280x720@60", 1280, 110, 40, 220, 720, 5, 5, 20, syncPositive = true, scale = 4, 0, 0)
  /** 640 x 480 at 60 Hz: the framebuffer scaled twice, with black bars above and below. */
  val vga480 = VideoMode("640x480@60", 640, 16, 96, 48, 480, 10, 2, 33, syncPositive = false, scale = 2, 0, 60)
}

/** The video's registers, in the region at 0x20000000 (MpyMap.VidBase):
  *   0x0000-0x707C  the framebuffer: 320 x 180 pixels of 4 bits (a colour of the palette), 8 pixels a word, pixel x
  *                  in bits 4(x%8)+3..4(x%8) of word y*40 + x/8. Write only, whole words (the software keeps a copy).
  *   0x8000-0x803C  the palette: 16 colours, 0xRRGGBB (read / write)
  *   0x8040         VID_CTRL  bit 0: picture on (off: black, the signal stays); read: bit 1 in the vertical blank
  *   0x8044         VID_FRAMES  R: frames since reset (counts at the start of each vertical blank)
  *   0x8048         VID_INFO  R: framebuffer width | height << 16 (320 | 180 << 16)
  *   0x804C         VID_MODE  R: screen width | height << 16 (1280 | 720 << 16) */
object Video {
  val FbW = 320
  val FbH = 180
  val Words = FbW * FbH / 8        // 7200
  val Palette = 0x8000
  val Ctrl    = 0x8040
  val Frames  = 0x8044
  val Info    = 0x8048
  val Mode    = 0x804c
}

/** Framebuffer memory: written by the core (system clock), read by the video (pixel clock). Plain Verilog so that
  * Yosys makes block RAM of it (simple dual port, two clocks): 7200 x 32 bits, 15 DP16KD. */
class FbRam extends BlackBox with HasBlackBoxInline {
  val io = IO(new Bundle {
    val wclk  = Input(Clock())
    val we    = Input(Bool())
    val waddr = Input(UInt(13.W))
    val wdata = Input(UInt(32.W))
    val rclk  = Input(Clock())
    val raddr = Input(UInt(13.W))
    val rdata = Output(UInt(32.W))
  })
  setInline("FbRam.v", FbRam.verilog)
}

object FbRam {
  val verilog: String =
    s"""module FbRam(input wclk, input we, input [12:0] waddr, input [31:0] wdata,
       |             input rclk, input [12:0] raddr, output reg [31:0] rdata);
       |  reg [31:0] mem [0:${Video.Words - 1}];
       |  always @(posedge wclk) if (we && waddr < ${Video.Words}) mem[waddr] <= wdata;
       |  always @(posedge rclk) rdata <= mem[raddr];
       |endmodule
       |""".stripMargin
}

/** TMDS encoder (DVI 1.0, section 3.2): 8 bits of a colour to 10 bits with few transitions and a running DC balance;
  * in blanking, the two control bits as the four control symbols. Three pipeline stages (the XOR / XNOR chain, the
  * count of ones, the DC balance): the output is the input of `TmdsEncoder.Latency` cycles earlier. The 10 bits go
  * out least significant first. */
class TmdsEncoder extends Module {
  val io = IO(new Bundle {
    val data = Input(UInt(8.W))
    val c    = Input(UInt(2.W))     // c1 c0 (blue: vsync, hsync)
    val de   = Input(Bool())        // display enable: data, else the control symbol
    val out  = Output(UInt(10.W))
  })
  // stage 1: transition minimisation (XOR or XNOR chain)
  val d  = io.data
  val n1 = PopCount(d)
  val useXnor = n1 > 4.U || (n1 === 4.U && !d(0))
  val qm = Wire(Vec(8, Bool()))
  qm(0) := d(0)
  for (i <- 1 until 8) qm(i) := Mux(useXnor, !(qm(i - 1) ^ d(i)), qm(i - 1) ^ d(i))
  val qm1 = RegNext(Cat(!useXnor, qm.asUInt))    // q_m(8) = 1: XOR
  val de1 = RegNext(io.de, false.B)
  val c1  = RegNext(io.c, 0.U)

  // stage 2: the ones of q_m, as n1 - n0
  val qm2  = RegNext(qm1)
  val diff = RegNext(((PopCount(qm1(7, 0)).zext << 1) - 8.S).asSInt)    // n1 - n0: -8..8
  val de2  = RegNext(de1, false.B)
  val c2   = RegNext(c1, 0.U)

  // stage 3: DC balance
  val cnt  = RegInit(0.S(6.W))                    // running disparity (ones minus zeros): stays in -16..16
  val q8   = qm2(8)
  val q    = qm2(7, 0)
  val out  = RegInit(0.U(10.W))
  when(!de2) {
    out := MuxLookup(c2, "b1101010100".U)(Seq(0.U -> "b1101010100".U, 1.U -> "b0010101011".U,
                                               2.U -> "b0101010100".U, 3.U -> "b1010101011".U))
    cnt := 0.S
  }.elsewhen(cnt === 0.S || diff === 0.S) {
    out := Cat(!q8, q8, Mux(q8, q, ~q))
    cnt := Mux(q8, cnt + diff, cnt - diff)
  }.elsewhen((cnt > 0.S && diff > 0.S) || (cnt < 0.S && diff < 0.S)) {
    out := Cat(true.B, q8, ~q)
    cnt := cnt + Mux(q8, 2.S, 0.S) - diff
  }.otherwise {
    out := Cat(false.B, q8, q)
    cnt := cnt - Mux(q8, 0.S, 2.S) + diff
  }
  io.out := out
}

object TmdsEncoder {
  val Latency = 3
}

/** The video: registers (system clock) and, in the pixel clock domain, the timing, the framebuffer read, the palette
  * and the three TMDS encoders. The 10-bit words leave in the pixel clock domain; the serializer (MpyTop) sends
  * them at 5 times the pixel clock, two bits a cycle. */
class Video(mode: VideoMode) extends Module {
  import Video._
  val io = IO(new Bundle {
    val pixClk = Input(Clock())
    val pixRst = Input(Bool())            // in the pixel clock domain (held until the PLL has locked)
    // the core's data port, already decoded for the region (system clock)
    val sel   = Input(Bool())
    val we    = Input(Bool())
    val addr  = Input(UInt(16.W))         // byte offset in the region
    val wdata = Input(UInt(32.W))
    val rdata = Output(UInt(32.W))
    // to the serializer (pixel clock): blue (+ syncs), green, red
    val tmds  = Output(Vec(3, UInt(10.W)))
    // for the simulation: what is on the screen (pixel clock, same delay as tmds)
    val de    = Output(Bool())
    val hsync = Output(Bool())
    val vsync = Output(Bool())
  })

  // ---------------- registers (system clock) ----------------
  val palette = RegInit(VecInit(Seq(0x000000, 0x0000aa, 0x00aa00, 0x00aaaa, 0xaa0000, 0xaa00aa, 0xaa5500, 0xaaaaaa,
    0x555555, 0x5555ff, 0x55ff55, 0x55ffff, 0xff5555, 0xff55ff, 0xffff55, 0xffffff).map(_.U(24.W))))
  val enable  = RegInit(false.B)
  val isFb    = !io.addr(15)
  val write   = io.sel && io.we
  val ram = Module(new FbRam)
  ram.io.wclk  := clock
  ram.io.we    := write && isFb
  ram.io.waddr := io.addr(14, 2)
  ram.io.wdata := io.wdata
  when(write && io.addr(15, 6) === (Palette >> 6).U) { palette(io.addr(5, 2)) := io.wdata(23, 0) }
  when(write && io.addr === Ctrl.U) { enable := io.wdata(0) }

  // ---------------- the picture (pixel clock) ----------------
  val tmds = withClockAndReset(io.pixClk, io.pixRst) {
    val h = RegInit(0.U(12.W))
    val v = RegInit(0.U(11.W))
    val lineEnd = h === (mode.hTotal - 1).U
    h := Mux(lineEnd, 0.U, h + 1.U)
    when(lineEnd) { v := Mux(v === (mode.vTotal - 1).U, 0.U, v + 1.U) }

    // stage A (counters): sync, display enable, the framebuffer word to read
    val pol = mode.syncPositive.B
    val hsA = (h >= (mode.hActive + mode.hFront).U && h < (mode.hActive + mode.hFront + mode.hSync).U) === pol
    val vsA = (v >= (mode.vActive + mode.vFront).U && v < (mode.vActive + mode.vFront + mode.vSync).U) === pol
    val deA = h < mode.hActive.U && v < mode.vActive.U
    val sh  = log2Ceil(mode.scale)
    val xs  = h - mode.xOff.U
    val ys  = v - mode.yOff.U
    val inA = deA && h >= mode.xOff.U && h < (mode.xOff + FbW * mode.scale).U &&
              v >= mode.yOff.U && v < (mode.yOff + FbH * mode.scale).U
    val fx  = (xs >> sh)(8, 0)                              // 0..319
    val fy  = (ys >> sh)(7, 0)                              // 0..179
    ram.io.rclk  := io.pixClk
    ram.io.raddr := Mux(inA, ((fy << 5).asUInt +& (fy << 3).asUInt +& fx(8, 3))(12, 0), 0.U)   // fy * 40 + fx / 8
    // stage B: the block RAM's word (it comes late in the cycle: straight into a register)
    val wordC = RegNext(ram.io.rdata)
    // stage C: the pixel's nibble
    val nibC  = ShiftRegister(fx(2, 0), 2)
    val on    = RegNext(RegNext(enable, false.B), false.B)   // the enable bit, synchronized
    val idxD  = RegNext((wordC >> (nibC ## 0.U(2.W)))(3, 0))
    // stage D: its colour
    val inD   = ShiftRegister(inA, 3, false.B, true.B)
    val rgbE  = RegNext(Mux(inD && on, palette(idxD), 0.U(24.W)), 0.U)
    // stage E: the encoders (TmdsEncoder.Latency more stages)
    val deE = ShiftRegister(deA, 4, false.B, true.B)
    val hsE = ShiftRegister(hsA, 4, !pol, true.B)
    val vsE = ShiftRegister(vsA, 4, !pol, true.B)
    val enc = Seq.fill(3)(Module(new TmdsEncoder))
    for ((e, k) <- enc.zipWithIndex) {
      e.io.data := rgbE(8 * k + 7, 8 * k)                  // 0 blue, 1 green, 2 red
      e.io.de   := deE
      e.io.c    := (if (k == 0) Cat(vsE, hsE) else 0.U)
    }
    io.de    := ShiftRegister(deE, TmdsEncoder.Latency, false.B, true.B)
    io.hsync := ShiftRegister(hsE, TmdsEncoder.Latency, !pol, true.B)
    io.vsync := ShiftRegister(vsE, TmdsEncoder.Latency, !pol, true.B)
    // the vertical blank, for the core: a toggle at its start, and the level
    val vblank  = v >= mode.vActive.U
    val vbStart = RegNext(vblank, false.B) =/= vblank && vblank
    val toggle  = RegInit(false.B)
    when(vbStart) { toggle := !toggle }
    (VecInit(enc.map(_.io.out)), toggle, vblank)
  }
  io.tmds := tmds._1

  // ---------------- back in the system clock: frames, the blank ----------------
  val tSync  = RegNext(RegNext(RegNext(tmds._2, false.B), false.B), false.B)
  val tPrev  = RegNext(tSync, false.B)
  val frames = RegInit(0.U(32.W))
  when(tSync =/= tPrev) { frames := frames + 1.U }
  val vbSync = RegNext(RegNext(tmds._3, false.B), false.B)

  io.rdata := MuxCase(0.U, Seq(
    (io.addr(15, 6) === (Palette >> 6).U) -> palette(io.addr(5, 2)),
    (io.addr === Ctrl.U)   -> Cat(vbSync, enable),
    (io.addr === Frames.U) -> frames,
    (io.addr === Info.U)   -> (FbW | (FbH << 16)).U,
    (io.addr === Mode.U)   -> (mode.hActive | (mode.vActive << 16)).U
  ))
}

/** ECP5 PLL for the HDMI clocks, from the board's 25 MHz: VCO 740 MHz, CLKOP 370 MHz (the serializer: 2 bits a
  * cycle, 740 Mbit/s a lane), CLKOS 74 MHz (the pixel clock), the two aligned (VCO / 2 and VCO / 10). Settings from
  * ecppll -i 25 -o 370 --clkout1 74. For 640 x 480: 125 and 25 MHz. */
class HdmiPll(mode: VideoMode) extends BlackBox with HasBlackBoxInline {
  val io = IO(new Bundle {
    val clkin   = Input(Clock())
    val clk5x   = Output(Clock())
    val clkpix  = Output(Clock())
    val locked  = Output(Bool())
  })
  setInline("HdmiPll.v", HdmiPll.verilog(mode))
}

object HdmiPll {
  /** (CLKI_DIV, CLKFB_DIV, CLKOP_DIV, CLKOS_DIV, MHz 5x, MHz pixel) */
  def settings(mode: VideoMode): (Int, Int, Int, Int, String, String) =
    if (mode == VideoMode.hd720) (5, 74, 2, 10, "370", "74") else (1, 5, 4, 20, "125", "25")
  def verilog(mode: VideoMode): String = {
    val (ci, fb, op, os, f5, fp) = settings(mode)
    s"""module HdmiPll(input clkin, output clk5x, output clkpix, output locked);
       |(* FREQUENCY_PIN_CLKI="25" *)
       |(* FREQUENCY_PIN_CLKOP="$f5" *)
       |(* FREQUENCY_PIN_CLKOS="$fp" *)
       |(* ICP_CURRENT="12" *) (* LPF_RESISTOR="8" *) (* MFG_ENABLE_FILTEROPAMP="1" *) (* MFG_GMCREF_SEL="2" *)
       |EHXPLLL #(
       |  .PLLRST_ENA("DISABLED"), .INTFB_WAKE("DISABLED"), .STDBY_ENABLE("DISABLED"), .DPHASE_SOURCE("DISABLED"),
       |  .OUTDIVIDER_MUXA("DIVA"), .OUTDIVIDER_MUXB("DIVB"), .OUTDIVIDER_MUXC("DIVC"), .OUTDIVIDER_MUXD("DIVD"),
       |  .CLKI_DIV($ci), .CLKOP_ENABLE("ENABLED"), .CLKOP_DIV($op), .CLKOP_CPHASE(${op / 2}), .CLKOP_FPHASE(0),
       |  .CLKOS_ENABLE("ENABLED"), .CLKOS_DIV($os), .CLKOS_CPHASE(${op / 2}), .CLKOS_FPHASE(0),
       |  .FEEDBK_PATH("CLKOP"), .CLKFB_DIV($fb)
       |) pll_i (
       |  .RST(1'b0), .STDBY(1'b0), .CLKI(clkin), .CLKOP(clk5x), .CLKOS(clkpix), .CLKFB(clk5x), .CLKINTFB(),
       |  .PHASESEL0(1'b0), .PHASESEL1(1'b0), .PHASEDIR(1'b1), .PHASESTEP(1'b1), .PHASELOADREG(1'b1),
       |  .PLLWAKESYNC(1'b0), .ENCLKOP(1'b0), .LOCK(locked)
       |);
       |endmodule
       |""".stripMargin
  }
}

/** The serializer, at 5 times the pixel clock: each lane's 10-bit word, two bits a cycle (least significant first)
  * through an ODDRX1F, and the inverted bits through a second one for the lane's negative pin (the board drives each
  * pair with two LVCMOS33 outputs, as LiteX does). Lanes: 0 blue, 1 green, 2 red, 3 the clock (0000011111: five
  * ones, five zeros, one pixel period).
  *
  * The words come from the pixel clock domain. The two clocks come from the same PLL, aligned: a word changes just
  * after a pixel clock edge, which is also a fast clock edge E0, and stays until E5. `pixToggle` (it changes at
  * every pixel clock edge) shows the serializer where E0 is; each lane takes its word at E4, so the path has four
  * fast cycles (10.8 ns), not one, and the word holds one more. Each lane has its own phase ring (one-hot, five
  * bits): its `load` is a flip-flop next to its shift register (at 370 MHz there is no time to route one signal
  * across the chip). */
class TmdsSerializer(withOddr: Boolean = true) extends Module {
  val io = IO(new Bundle {
    val words     = Input(Vec(3, UInt(10.W)))   // from the pixel clock domain
    val pixToggle = Input(Bool())               // from the pixel clock domain: inverted at every pixel clock
    val p = Output(Vec(4, Bool()))              // to the pins, through the ODDRX1Fs: the bit pairs are outside
    val n = Output(Vec(4, Bool()))
    // for the test (withOddr = false: no ODDRX1F, which the simulator cannot run): the two bits of each lane, as they
    // go into the ODDRX1F (bit 0 first)
    val bits = if (withOddr) None else Some(Output(Vec(4, UInt(2.W))))
  })
  // Each lane resynchronizes its ring on the toggle: E0, the toggle changes; E1, t1 takes it; E2, t2 takes it and
  // e is set (t1 =/= t2); E3, the ring is set to "load now" (bit 0); E4, the shift register takes the word (it
  // was set at E0 and changes at E5). Then the ring turns by itself (the clocks are locked: every later resync
  // finds it already there).
  // The registers rotate rather than shift in zeros (a constant would become a synchronous reset, a LUT more in
  // the 370 MHz path). The clock lane is a lane like the others, its word the constant 0000011111: its rising edge
  // marks the first bit of every word.
  val all = io.words :+ "b0000011111".U(10.W)
  val shs = for ((w, k) <- all.zipWithIndex) yield {
    // four different (but equivalent) circuits, so that the synthesis does not merge the lanes' copies
    val t1   = RegNext(if (k == 1 || k == 3) !io.pixToggle else io.pixToggle, false.B).suggestName(s"t1_$k")
    val t2   = RegNext(if (k >= 2) !t1 else t1, false.B).suggestName(s"t2_$k")
    val e    = RegNext(if (k >= 2) t1 === t2 else t1 =/= t2, false.B).suggestName(s"e_$k")
    val ring = RegInit(1.U(5.W)).suggestName(s"ring_$k")
    ring := Mux(e, 1.U, ring(0) ## ring(4, 1))
    val sh = RegInit(0.U(10.W)).suggestName(s"sh_$k")
    sh := Mux(ring(0), w, sh(1, 0) ## sh(9, 2))
    sh
  }
  for ((sh, k) <- shs.zipWithIndex) {
    // an output register for each pin, next to its ODDRX1F (the negative one holds the inverted bits)
    val bp = RegNext(sh(1, 0)).suggestName(s"bits_p$k")
    val bn = RegNext(~sh(1, 0)).suggestName(s"bits_n$k")
    if (withOddr) {
      val pos = Module(new ODDRX1F).suggestName(s"oddr_p$k")
      val neg = Module(new ODDRX1F).suggestName(s"oddr_n$k")
      for (o <- Seq(pos, neg)) { o.io.SCLK := clock; o.io.RST := false.B }
      pos.io.D0 := bp(0); pos.io.D1 := bp(1)
      neg.io.D0 := bn(0); neg.io.D1 := bn(1)
      io.p(k) := pos.io.Q
      io.n(k) := neg.io.Q
    } else {
      io.bits.get(k) := bp
      io.p(k) := bp(0)
      io.n(k) := bn(0)
    }
  }
}
