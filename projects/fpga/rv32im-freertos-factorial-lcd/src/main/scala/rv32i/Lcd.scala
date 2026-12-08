package rv32i

import chisel3._
import chisel3.util._

/** SPI transmitter for the PMOD-TFTLCD v1.1 (Muse Lab): a 2.8-inch 320 x 240 TFT with an ILI9341-class controller,
  * written over 4-wire SPI (CS, SCK, MOSI, RS = data/command). The module has no reset line (RESET is tied to 3V3 on
  * the module) and no read-back (SDO is not connected), so it is write-only.
  *
  * One byte at a time: `wvalid` with `wdata` = {dc, byte} puts the byte in a holding register (accepted when
  * `ready`); the shifter sends it MSB first, SPI mode 0 (SCK idles low, the LCD samples MOSI on the rising edge), with
  * RS = dc during the whole byte (the controller samples RS with the last bit). `halfBit` clock cycles per SCK
  * half-period: 2 at 25 MHz gives 6.25 MHz, below the ILI9341's 10 MHz write limit (100 ns cycle). While one byte is
  * shifted the next can wait in the holding register, so the bytes follow each other without a gap.
  *
  * `ready`: the holding register is free. `idle`: nothing waiting and nothing being shifted (wait for it before
  * releasing CS).
  */
class SpiTx(halfBit: Int) extends Module {
  require(halfBit >= 1)
  val io = IO(new Bundle {
    val wvalid = Input(Bool())
    val wdata  = Input(UInt(9.W))   // bit 8: dc (0 = command, 1 = data), bits 7:0: the byte
    val ready  = Output(Bool())
    val idle   = Output(Bool())
    val sck    = Output(Bool())
    val mosi   = Output(Bool())
    val dc     = Output(Bool())
  })
  val hold     = RegInit(0.U(9.W))
  val holdFull = RegInit(false.B)
  val busy     = RegInit(false.B)
  val shift    = RegInit(0.U(8.W))
  val dc       = RegInit(false.B)
  val bit      = RegInit(0.U(3.W))
  val phase    = RegInit(0.U(log2Ceil(2 * halfBit).W))   // 0 .. halfBit-1: SCK low; halfBit .. 2*halfBit-1: SCK high

  when(io.wvalid && !holdFull) { hold := io.wdata; holdFull := true.B }
  when(!busy) {
    when(holdFull) {
      shift := hold(7, 0); dc := hold(8); busy := true.B; bit := 0.U; phase := 0.U
      holdFull := io.wvalid                                   // a write in this very cycle refills it
      when(io.wvalid) { hold := io.wdata }
    }
  }.otherwise {
    when(phase === (2 * halfBit - 1).U) {
      phase := 0.U
      shift := shift << 1
      bit := bit + 1.U
      when(bit === 7.U) { busy := false.B }
    }.otherwise { phase := phase + 1.U }
  }
  io.ready := !holdFull
  io.idle  := !holdFull && !busy
  io.sck   := busy && phase >= halfBit.U
  io.mosi  := busy && shift(7)
  io.dc    := dc
}

/** Drives the SPI signals onto one of the possible placements of the LCD module on the iCESugar-Pro's extension
  * headers, and holds every other candidate CS line high (inactive). The placements come from `Headers` (generated
  * from Muse Lab's pin map by tools/headers.py): 9 PMOD-shaped spots on P2 to P6, each in two orientations, less one
  * that would need the flash's chip-select pin, 17 in all.
  *
  * The module's connector J2 carries CS on pin 1, MOSI on pin 2, SCK on pin 4 and RS on pin 11 (pin 11 faces pin 2;
  * pins 12 ... 7 face pins 1 ... 6). In a spot, its pin-1 row lands on row A or row B of the header (`swap` 0 or 1).
  * The six driven positions of each spot, in this order: p1, p2, p4 on row A and p12, p11, p9 facing them on row B.
  * Positions 3 and 10 are never driven: on the module's touch connector J3, pin 3 is the touch controller's output.
  *
  *  - swap 0: CS = p1, MOSI = p2, SCK = p4, RS = p11
  *  - swap 1: CS = p12, MOSI = p11, SCK = p9, RS = p2
  *
  * `place` is the index in `Headers.placements`. `csOn` pulls the CS of the selected placement low; every other CS
  * candidate stays high, so a byte sent with a wrong placement reaches no device. All outputs are registered.
  */
class LcdPins(spots: Int = Headers.spots.length, placements: Seq[(Int, Int, String)] = Headers.placements)
    extends Module {
  val io = IO(new Bundle {
    val csOn  = Input(Bool())
    val place = Input(UInt(5.W))
    val sck   = Input(Bool())
    val mosi  = Input(Bool())
    val dc    = Input(Bool())
    val grp   = Output(Vec(spots, Vec(6, Bool())))   // per spot: p1, p2, p4, p12, p11, p9
  })
  private def selected(g: Int, swap: Int): Bool = {
    val k = placements.indexWhere(p => p._1 == g && p._2 == swap)
    if (k < 0) false.B else io.place === k.U
  }
  for (g <- 0 until spots) {
    val use0 = selected(g, 0)
    val use1 = selected(g, 1)
    val pins = Seq(
      !(io.csOn && use0),                                       // p1:  CS (swap 0)
      Mux(use0, io.mosi, Mux(use1, io.dc, false.B)),            // p2:  MOSI (swap 0) / RS (swap 1)
      use0 && io.sck,                                           // p4:  SCK (swap 0)
      !(io.csOn && use1),                                       // p12: CS (swap 1)
      Mux(use1, io.mosi, Mux(use0, io.dc, false.B)),            // p11: MOSI (swap 1) / RS (swap 0)
      use1 && io.sck                                            // p9:  SCK (swap 1)
    )
    for (k <- 0 until 6) io.grp(g)(k) := RegNext(pins(k), (k == 0 || k == 3).B)   // registered: no glitches
  }
}
