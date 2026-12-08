package rv32i

import chisel3._
import chisel3.util._

/** SPI transmitter for the PMOD-LCD 0.96 inch v1.0 (Muse Lab): a 0.96-inch 160 x 80 IPS TFT with an ST7735S
  * controller, written over 4-wire SPI (CS, SCK, MOSI = "SDA", DC = data/command), plus a reset line. Write only.
  *
  * One byte at a time: `wvalid` with `wdata` = {dc, byte} puts the byte in a holding register (accepted when
  * `ready`); the shifter sends it MSB first, SPI mode 0 (SCK idles low, the LCD samples MOSI on the rising edge), with
  * RS = dc during the whole byte (the controller samples RS with the last bit). `halfBit` clock cycles per SCK
  * half-period: 2 at 25 MHz gives 6.25 MHz, below the ST7735S's 15 MHz write limit (66 ns cycle). While one byte is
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

/** Drives the LCD's signals onto one of the four possible placements of the PMOD-LCD 0.96 inch module on header P3,
  * and keeps the other placements inactive. The module's connector J2 has its signals on one row: CS (pin 12), MOSI
  * (pin 11), DC (pin 10), SCK (pin 9, next to GND), and RESET on the other row, facing SCK (pin 4); pins 1 to 3 are
  * not connected. P3 has two PMOD-shaped spots (left and right, `Headers.lcdSpots`), and in each the signal row can
  * land on row A or row B (`swap` 0 or 1). Per spot, the eight driven positions are q1 ... q4 on row A, then q1 ... q4
  * on row B, q4 being next to GND. For the selected placement:
  *
  *  - signal row: q1 = CS (low when `csOn`), q2 = MOSI, q3 = DC, q4 = SCK
  *  - other row:  q4 = RESET (low when `rstOn`), q1 = HIGH (the other orientation's CS), q2, q3 = LOW (not connected)
  *
  * A spot that is not selected has q1 and q4 HIGH on both rows (CS and RESET inactive, whatever the orientation) and
  * q2, q3 LOW. Within a spot the two orientations cannot both be served at once: the SCK of one is the RESET of the
  * other. So the firmware tries one placement at a time and re-initialises the display each time. `place` is the
  * index in `Headers.placements`. All outputs are registered.
  */
class LcdPins(spots: Int = Headers.lcdSpots.length, placements: Seq[(Int, Int, String)] = Headers.placements)
    extends Module {
  val io = IO(new Bundle {
    val csOn  = Input(Bool())
    val rstOn = Input(Bool())
    val place = Input(UInt(2.W))
    val sck   = Input(Bool())
    val mosi  = Input(Bool())
    val dc    = Input(Bool())
    val grp   = Output(Vec(spots, Vec(8, Bool())))   // per spot: row A q1..q4, row B q1..q4
  })
  private def selected(g: Int, swap: Int): Bool = {
    val k = placements.indexWhere(p => p._1 == g && p._2 == swap)
    if (k < 0) false.B else io.place === k.U
  }
  for (g <- 0 until spots) {
    val sel = Seq(selected(g, 0), selected(g, 1))          // signal row on A / on B
    for (row <- 0 until 2) {
      val signal = sel(row)                                // this row carries CS, MOSI, DC, SCK
      val other  = sel(1 - row)                            // this row carries RESET (q4)
      val q = Seq(
        Mux(signal, !io.csOn, true.B),                                       // q1: CS, else inactive
        signal && io.mosi,                                                   // q2: MOSI
        signal && io.dc,                                                     // q3: DC
        Mux(signal, io.sck, Mux(other, !io.rstOn, true.B)))                  // q4: SCK / RESET / inactive
      for (k <- 0 until 4) {
        val reset = k == 0 || k == 3                                         // q1, q4 HIGH out of reset
        io.grp(g)(4 * row + k) := RegNext(q(k), reset.B)
      }
    }
  }
}
