package rv32i

import chisel3._
import chisel3.util._
import chisel3.experimental.{annotate, attach, Analog, ChiselAnnotation}
import firrtl.annotations.MemoryArrayInitAnnotation

/** Memory map of the MicroPython system. */
object MpyMap {
  val RomBase   = 0x00000000L   // boot ROM (block RAM, in the bitstream): copies MicroPython from the flash
  val RomWords  = 1024          // 4 KiB
  val SdramBase = 0x80000000L   // 32 MiB SDRAM, through the caches
  val SdramBits = 25
  val ClintBase = 0x02000000L
  val IoBase    = 0x10000000L   // as FpgaMap, but 0x20-0x28: the SPI flash instead of the LoRa modem
  val FlashData = 0x20          //   FLASH_DATA   W: starts an SPI byte; R: the byte received
  val FlashStat = 0x24          //   FLASH_STATUS R bit 0: no transfer running
  val FlashCtrl = 0x28          //   FLASH_CTRL   R/W bit 0: chip select active (CS# low)
  val Uart1Tx   = 0x2c          //   UART1_TX     W: byte to send to the ESP32 (only when UART1_STATUS.0 = 1)
  val Uart1Stat = 0x30          //   UART1_STATUS R bit 0: transmitter ready, bit 1: a byte is waiting, bit 2: lost
  val Uart1Rx   = 0x34          //   UART1_RX     R: the oldest received byte (256-byte FIFO)
  val VidBase   = 0x20000000L   // the HDMI video: framebuffer, palette, control (Video in Hdmi.scala)
}

/** The SPI flash's lines (the clock goes out through the ECP5's USRMCLK, the configuration clock pin). */
class FlashPins extends Bundle {
  val csN  = Output(Bool())
  val sck  = Output(Bool())
  val mosi = Output(Bool())
  val miso = Input(Bool())
}

/** The MicroPython system: the RV32IMF core (with memory waits), a 4 KiB boot ROM, the 32 MiB SDRAM behind an 8 KiB
  * instruction cache and an 8 KiB write-through data cache, the CLINT, the RGB LED, the UART, the LCD's SPI port, the
  * I2C port, an SPI port to the configuration flash (where the MicroPython image is) and UART1 with a 256-byte
  * receive FIFO, to the ESP32 that runs the WiFi access point and the web page of the throw (as in the FreeRTOS
  * throw-wifi project, at other addresses: UART1_* above).
  *
  *  - The boot ROM is read synchronously at the core's next address (fetch and data: two read ports, so two copies
  *    of 4 KiB): it answers at once.
  *  - The SDRAM: a cache hit answers at once; a miss waits for a 16-byte line (about 13 cycles); a store waits for the
  *    SDRAM write (about 6 cycles).
  *  - I/O and CLINT registers: at once, as before.
  */
class MpySoC(bootRom: Seq[Long], uartDivisor: Int, mtimeDiv: Int = 25, mtimeInc: Int = 1, sdramInit: Int = 5000,
             spiHalfBit: Int = 2, flashHalfBit: Int = 3, cacheLines: Int = 512,
             videoMode: VideoMode = VideoMode.hd720, video: Boolean = true) extends Module {
  // video = false: no HDMI (the framebuffer is a Verilog black box, which the Chisel simulator cannot run)
  import MpyMap._
  require(bootRom.length <= RomWords, s"boot ROM has ${bootRom.length} words, room for $RomWords")
  val io = IO(new Bundle {
    val led    = Output(UInt(3.W))
    val uartTx = Output(Bool())
    val uartRx = Input(Bool())
    val uart1Tx = Output(Bool())     // UART1: to the ESP32
    val uart1Rx = Input(Bool())      // UART1: from the ESP32
    val lcd    = Output(Vec(Headers.lcdSpots.length, Vec(8, Bool())))
    val i2c    = new I2cPins
    val sdram  = new SdramPins
    val flash  = new FlashPins
    val sdramReady = Output(Bool())
    // HDMI: the pixel clock (from the PLL) and its reset; the TMDS words (pixel clock) to the serializer
    val pixClk = Input(Clock())
    val pixRst = Input(Bool())
    val tmds   = Output(Vec(3, UInt(10.W)))
    val vidDe  = Output(Bool())        // for the simulation: display enable and syncs, aligned with tmds
    val vidHs  = Output(Bool())
    val vidVs  = Output(Bool())
  })

  val core  = Module(new Core(resetPc = RomBase))
  val clint = Module(new Clint(mtimeDiv, mtimeInc))
  core.io.timerIrq := clint.io.mtip

  private def isRom(a: UInt): Bool   = a(31, 12) === (RomBase >> 12).U
  private def isSdram(a: UInt): Bool = a(31, SdramBits) === (SdramBase >> SdramBits).U

  // ---------------- boot ROM: one word memory, read at the next address (two read ports) ----------------
  val rom = Mem(RomWords, UInt(32.W))
  annotate(new ChiselAnnotation {
    override def toFirrtl = MemoryArrayInitAnnotation(rom.toTarget,
      (bootRom ++ Seq.fill(RomWords - bootRom.length)(0L)).map(BigInt(_)))
  })
  val romIdxBits = log2Ceil(RomWords)
  val romIAt = RegNext(core.io.imem.nextAddr(romIdxBits + 1, 2))
  val romDAt = RegNext(core.io.dmem.nextAddr(romIdxBits + 1, 2))
  val romIWord = rom(romIAt)
  val romDWord = rom(romDAt)
  val romIOk = RegNext(core.io.imem.nextAddr) === core.io.imem.addr
  val romDOk = RegNext(core.io.dmem.nextAddr(31, 2)) === core.io.dmem.addr(31, 2)

  // ---------------- SDRAM and caches ----------------
  val ctrl = Module(new SdramCtrl(sdramInit))
  val arb  = Module(new SdramArbiter)
  val ic   = Module(new LineCache(cacheLines, writable = false))
  val dc   = Module(new LineCache(cacheLines, writable = true))
  arb.io.out <> ctrl.io.req
  ic.io.mem <> arb.io.i
  dc.io.mem <> arb.io.d
  io.sdram <> ctrl.io.pins
  io.sdramReady := ctrl.io.ready

  // ---------------- instruction side ----------------
  val fAddr = core.io.imem.addr
  ic.io.en       := isSdram(fAddr)
  ic.io.addr     := fAddr(SdramBits - 1, 0)
  ic.io.nextAddr := core.io.imem.nextAddr(SdramBits - 1, 0)
  ic.io.write    := false.B
  ic.io.wdata    := 0.U
  ic.io.wstrb    := 0.U
  core.io.imem.data  := Mux(isRom(fAddr), romIWord, Mux(isSdram(fAddr), ic.io.rdata, 0.U))   // 0: illegal
  core.io.imem.ready := Mux(isRom(fAddr), romIOk, Mux(isSdram(fAddr), ic.io.ready, true.B))

  // ---------------- data side ----------------
  val addr    = core.io.dmem.addr
  val access  = core.io.dmem.re || core.io.dmem.we
  val isIo    = addr(31, 6) === (IoBase >> 6).U
  val isClint = addr(31, 16) === (ClintBase >> 16).U
  val isVid   = addr(31, 16) === (VidBase >> 16).U
  dc.io.en       := access && isSdram(addr)
  dc.io.addr     := addr(SdramBits - 1, 0)
  dc.io.nextAddr := core.io.dmem.nextAddr(SdramBits - 1, 0)
  dc.io.write    := core.io.dmem.we
  dc.io.wdata    := core.io.dmem.wdata
  dc.io.wstrb    := core.io.dmem.wstrb
  core.io.dmem.ready := Mux(isSdram(addr), dc.io.ready, Mux(isRom(addr) && core.io.dmem.re, romDOk, true.B))

  clint.io.reg   := addr(15, 0)
  clint.io.we    := core.io.dmem.we && isClint
  clint.io.wdata := core.io.dmem.wdata
  clint.io.wstrb := core.io.dmem.wstrb

  // ---------------- I/O registers ----------------
  import FpgaMap.{Led, UartTx, UartStat, UartRx, LcdTx, LcdCtrl, LcdStat, I2c}
  val ioReg   = addr(5, 0)
  val ioWrite = core.io.dmem.we && isIo
  val ioRead  = core.io.dmem.re && isIo
  val leds = RegInit(0.U(3.W))
  when(ioWrite && ioReg === Led.U) { leds := core.io.dmem.wdata(2, 0) }
  val tx = Module(new UartTx(uartDivisor))
  val rx = Module(new UartRxFifo(uartDivisor, 256))    // MicroPython's REPL: text pasted at full speed is kept
  tx.io.valid := ioWrite && ioReg === UartTx.U
  tx.io.data  := core.io.dmem.wdata(7, 0)
  rx.io.rx    := io.uartRx
  rx.io.take  := ioRead && ioReg === UartRx.U

  val spi     = Module(new SpiTx(spiHalfBit))
  val lcdPins = Module(new LcdPins)
  val lcdCtrl = RegInit(0.U(4.W))
  when(ioWrite && ioReg === LcdCtrl.U) { lcdCtrl := core.io.dmem.wdata(3, 0) }
  spi.io.wvalid := ioWrite && ioReg === LcdTx.U
  spi.io.wdata  := core.io.dmem.wdata(8, 0)
  lcdPins.io.csOn  := lcdCtrl(0)
  lcdPins.io.rstOn := lcdCtrl(1)
  lcdPins.io.place := lcdCtrl(3, 2)
  lcdPins.io.sck   := spi.io.sck
  lcdPins.io.mosi  := spi.io.mosi
  lcdPins.io.dc    := spi.io.dc
  io.lcd := lcdPins.io.grp

  val i2cOut = RegInit(3.U(2.W))
  when(ioWrite && ioReg === I2c.U) { i2cOut := core.io.dmem.wdata(1, 0) }
  io.i2c.sclLow := !i2cOut(0)
  io.i2c.sdaLow := !i2cOut(1)
  val i2cIn = RegNext(RegNext(Cat(io.i2c.sda, io.i2c.scl), 3.U), 3.U)

  val flash     = Module(new SpiMaster(flashHalfBit))
  val flashCtrl = RegInit(0.U(1.W))
  when(ioWrite && ioReg === FlashCtrl.U) { flashCtrl := core.io.dmem.wdata(0) }
  flash.io.wvalid := ioWrite && ioReg === FlashData.U
  flash.io.wdata  := core.io.dmem.wdata(7, 0)
  flash.io.miso   := io.flash.miso
  io.flash.csN  := !flashCtrl(0)
  io.flash.sck  := flash.io.sck
  io.flash.mosi := flash.io.mosi

  val tx1 = Module(new UartTx(uartDivisor))                       // UART1, same speed: the link to the ESP32
  val rx1 = Module(new UartRxFifo(uartDivisor, 256))
  tx1.io.valid := ioWrite && ioReg === Uart1Tx.U
  tx1.io.data  := core.io.dmem.wdata(7, 0)
  io.uart1Tx   := tx1.io.tx
  rx1.io.rx    := io.uart1Rx
  rx1.io.take  := ioRead && ioReg === Uart1Rx.U

  val ioData = MuxLookup(ioReg, 0.U)(Seq(
    Led.U       -> leds,
    UartStat.U  -> Cat(rx.io.overflow, rx.io.valid, tx.io.ready),
    UartRx.U    -> rx.io.data,
    LcdCtrl.U   -> lcdCtrl,
    LcdStat.U   -> Cat(spi.io.idle, spi.io.ready),
    I2c.U       -> Cat(i2cIn, i2cOut),
    FlashData.U -> flash.io.rdata,
    FlashStat.U -> flash.io.done,
    FlashCtrl.U -> flashCtrl,
    Uart1Stat.U -> Cat(rx1.io.overflow, rx1.io.valid, tx1.io.ready),
    Uart1Rx.U   -> rx1.io.data
  ))

  // ---------------- HDMI video ----------------
  val vidData = if (video) {
    val v = Module(new Video(videoMode))
    v.io.pixClk := io.pixClk
    v.io.pixRst := io.pixRst
    v.io.sel    := isVid && access
    v.io.we     := core.io.dmem.we
    v.io.addr   := addr(15, 0)
    v.io.wdata  := core.io.dmem.wdata
    io.tmds  := v.io.tmds
    io.vidDe := v.io.de
    io.vidHs := v.io.hsync
    io.vidVs := v.io.vsync
    v.io.rdata
  } else {
    io.tmds := VecInit(Seq.fill(3)(0.U(10.W)))
    io.vidDe := false.B; io.vidHs := false.B; io.vidVs := false.B
    0.U
  }

  core.io.dmem.rdata := Mux(isSdram(addr), dc.io.rdata, Mux(isRom(addr), romDWord,
                        Mux(isIo, ioData, Mux(isClint, clint.io.rdata, Mux(isVid, vidData, 0.U)))))
  io.led    := leds
  io.uartTx := tx.io.tx
}

/** ECP5 output DDR register: Q = D0 in the first half of each SCLK cycle, D1 in the second. With D0 = 0, D1 = 1 it
  * puts out SCLK inverted: the SDRAM clock. */
class ODDRX1F extends BlackBox {
  val io = IO(new Bundle {
    val D0   = Input(Bool())
    val D1   = Input(Bool())
    val SCLK = Input(Clock())
    val RST  = Input(Bool())
    val Q    = Output(Bool())
  })
}

/** ECP5: drives the configuration clock pin (the SPI flash's clock) from the fabric after configuration. */
class USRMCLK extends BlackBox {
  val io = IO(new Bundle {
    val USRMCLKI  = Input(Bool())
    val USRMCLKTS = Input(Bool())
  })
}

/** Top level of the MicroPython system on the iCESugar-Pro: 25 MHz clock, RGB LED, USB UART, the LCD on P3, the
  * SHT40 on P5 (I2C), the on-board SDRAM (IS42S16160B) and the on-board SPI flash (W25Q256JV, where MicroPython is,
  * after the bitstream). Pins: see tools/headers.py (fpga/icesugar_pro.lpf). */
class MpyTop(bootRom: Seq[Long], clockHz: Int = 25000000, baud: Int = 115200,
             videoMode: VideoMode = VideoMode.hd720) extends RawModule {
  val clk_i   = IO(Input(Clock()))
  val led_r   = IO(Output(Bool()))
  val led_g   = IO(Output(Bool()))
  val led_b   = IO(Output(Bool()))
  val uart_tx = IO(Output(Bool()))
  val uart_rx = IO(Input(Bool()))
  val i2c_scl = IO(Analog(1.W))
  val i2c_sda = IO(Analog(1.W))
  val lcdPins = Headers.lcdSpots.map(_._2.map(b => IO(Output(Bool())).suggestName(s"io_$b")))
  val sdram_clk  = IO(Output(Bool()))
  val sdram_a    = IO(Output(UInt(13.W)))
  val sdram_ba   = IO(Output(UInt(2.W)))
  val sdram_cs_n = IO(Output(Bool()))
  val sdram_ras_n = IO(Output(Bool()))
  val sdram_cas_n = IO(Output(Bool()))
  val sdram_we_n = IO(Output(Bool()))
  val sdram_cke  = IO(Output(Bool()))
  val sdram_dm   = IO(Output(UInt(2.W)))
  val sdram_dq   = Seq.tabulate(16)(k => IO(Analog(1.W)).suggestName(s"sdram_dq_$k"))
  val flash_cs_n = IO(Output(Bool()))
  val flash_mosi = IO(Output(Bool()))
  val flash_miso = IO(Input(Bool()))
  val esp_tx     = IO(Output(Bool()))  // UART1 to the ESP32: P2 left, column 1, row A (F2) -> ESP32-C3 GPIO1 (RX)
  val esp_rx     = IO(Input(Bool()))   // UART1 from the ESP32: P2 left, column 2, row A (D1) <- ESP32-C3 GPIO0 (TX)
  // HDMI (the board's GPDI socket): lanes 0 blue, 1 green, 2 red, and the clock; each pair two LVCMOS33 outputs
  val hdmi_p = Seq.tabulate(4)(k => IO(Output(Bool())).suggestName(s"hdmi_p_$k"))
  val hdmi_n = Seq.tabulate(4)(k => IO(Output(Bool())).suggestName(s"hdmi_n_$k"))

  val porCount = withClockAndReset(clk_i, false.B) { RegInit(0.U(4.W)) }
  val porDone  = porCount.andR
  withClockAndReset(clk_i, false.B) { when(!porDone) { porCount := porCount + 1.U } }

  val soc = withClockAndReset(clk_i, !porDone) {
    Module(new MpySoC(bootRom, (clockHz + baud / 2) / baud, mtimeDiv = clockHz / 1000000, videoMode = videoMode))
  }

  // HDMI: the PLL (pixel clock and 5 times it), the pixel domain's reset (until the PLL has locked), the serializer
  val pll = Module(new HdmiPll(videoMode))
  pll.io.clkin := clk_i
  val pixRst = withClockAndReset(pll.io.clkpix, false.B) { RegNext(RegNext(!pll.io.locked || !porDone)) }
  soc.io.pixClk := pll.io.clkpix
  soc.io.pixRst := pixRst
  val ser = withClockAndReset(pll.io.clk5x, false.B) { Module(new TmdsSerializer) }
  ser.io.words := soc.io.tmds
  ser.io.pixToggle := withClockAndReset(pll.io.clkpix, false.B) { val t = RegInit(false.B); t := !t; t }
  for (k <- 0 until 4) { hdmi_p(k) := ser.io.p(k); hdmi_n(k) := ser.io.n(k) }
  soc.io.uartRx := uart_rx
  uart_tx := soc.io.uartTx
  led_r := soc.io.led(0)
  led_g := soc.io.led(1)
  led_b := soc.io.led(2)
  for ((spot, g) <- lcdPins.zipWithIndex; (pin, k) <- spot.zipWithIndex) pin := soc.io.lcd(g)(k)

  private def bidir(pin: Analog, drive: Bool, value: Bool, name: String): Bool = {
    val bb = Module(new BB).suggestName(name)
    bb.io.I := value
    bb.io.T := !drive
    attach(bb.io.B, pin)
    bb.io.O
  }
  soc.io.i2c.scl := bidir(i2c_scl, soc.io.i2c.sclLow, false.B, "scl_buf")
  soc.io.i2c.sda := bidir(i2c_sda, soc.io.i2c.sdaLow, false.B, "sda_buf")

  // SDRAM: the clock is the system clock inverted (the SDRAM samples in the middle of our cycle)
  val clkOut = Module(new ODDRX1F)
  clkOut.io.D0 := false.B
  clkOut.io.D1 := true.B
  clkOut.io.SCLK := clk_i
  clkOut.io.RST := false.B
  sdram_clk := clkOut.io.Q
  val s = soc.io.sdram
  sdram_a := s.a; sdram_ba := s.ba; sdram_cs_n := s.csN; sdram_ras_n := s.rasN; sdram_cas_n := s.casN
  sdram_we_n := s.weN; sdram_cke := s.cke; sdram_dm := s.dqm
  s.dqIn := Cat(Seq.tabulate(16)(k => bidir(sdram_dq(k), s.dqOe, s.dqOut(k), s"dq_buf_$k")).reverse)

  // SPI flash: the clock through USRMCLK
  val mclk = Module(new USRMCLK)
  mclk.io.USRMCLKI  := soc.io.flash.sck
  mclk.io.USRMCLKTS := false.B
  flash_cs_n := soc.io.flash.csN
  flash_mosi := soc.io.flash.mosi
  soc.io.flash.miso := flash_miso
  esp_tx := soc.io.uart1Tx
  soc.io.uart1Rx := esp_rx
}

/** Generates fpga/build/MpyTop.v (plain Verilog for Yosys) with the boot ROM (boot/boot.hex) in the block RAM.
  * Run: sbt "runMain rv32i.EmitMpy"   (build the ROM first: make -C boot), then make -C fpga
  */
object EmitMpy extends App {
  val hex = args.headOption.getOrElse("boot/boot.hex")
  val mode = if (args.contains("vga")) VideoMode.vga480 else VideoMode.hd720     // runMain rv32i.EmitMpy boot/boot.hex vga
  val rom = FpgaMap.readHex(hex)
  println(s"$hex: ${rom.length} words, video ${mode.name}")
  val v = (new chisel3.stage.ChiselStage).emitVerilog(new MpyTop(rom, videoMode = mode), Array("--target-dir", "fpga/build"))
  // The ROM contents are emitted as `rom[i] = v;` inside the simulation-only `ifndef SYNTHESIS initial block, which
  // Yosys skips. Move them into their own initial block so that the bitstream carries them.
  val isInit = """^\s*rom\[\d+\] = .*;$""".r
  val lines = v.split("\n", -1).toSeq
  val init = lines.filter(l => isInit.matches(l))
  require(init.length == MpyMap.RomWords, s"expected ${MpyMap.RomWords} ROM init lines, found ${init.length}")
  val firstInit = lines.indexWhere(l => isInit.matches(l))
  val socEnd = lines.indexWhere(_.startsWith("endmodule"), firstInit)
  val block = Seq("// boot ROM image: outside the SYNTHESIS guard, so that Yosys loads it into the block RAM", "initial begin") ++
    init ++ Seq("end")
  val out = (lines.take(socEnd).filterNot(l => isInit.matches(l)) ++ block ++ lines.drop(socEnd)).mkString("\n") +
    "\n" + FbRam.verilog + HdmiPll.verilog(mode)
  java.nio.file.Files.write(java.nio.file.Paths.get("fpga/build/MpyTop.v"), out.getBytes("UTF-8"))
  println(s"wrote fpga/build/MpyTop.v (${init.length} ROM words)")
}

/** MpySoC alone with the board parameters, as Verilog for the CXXRTL simulation in hwsim/:
  * runMain rv32i.EmitSocSim boot/boot.hex hwsim/build/soc.v */
object EmitSocSim extends App {
  val rom = FpgaMap.readHex(args(0))
  val v = (new chisel3.stage.ChiselStage).emitVerilog(new MpySoC(rom, 217, mtimeDiv = 25),
    Array("--target-dir", "hwsim/build"))
  val isInit = """^\s*rom\[\d+\] = .*;$""".r            // the ROM contents out of the simulation-only block
  val lines = v.split("\n", -1).toSeq
  val init = lines.filter(l => isInit.matches(l))
  val socEnd = lines.indexWhere(_.startsWith("endmodule"), lines.indexWhere(l => isInit.matches(l)))
  val out = (lines.take(socEnd).filterNot(l => isInit.matches(l)) ++ Seq("initial begin") ++ init ++ Seq("end") ++
    lines.drop(socEnd)).mkString("\n") + "\n" + FbRam.verilog
  java.nio.file.Files.write(java.nio.file.Paths.get(args(1)), out.getBytes("UTF-8"))
  println(s"wrote ${args(1)} (${init.length} ROM words)")
}
