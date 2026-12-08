package rv32i

import chisel3._
import chisel3.util._

/** SPI master, mode 0 (SCK low when idle, data sampled on the rising edge, changed on the falling one), most
  * significant bit first, full duplex: for the SX1278 LoRa modem. A write of `wdata` (when `done`) sends the byte on
  * MOSI and receives one from MISO at the same time; `done` goes back to 1 after the 8th bit, with the received byte
  * in `rdata`. SCK = clock / (2 * halfBit) (25 MHz / 8 = 3.125 MHz with halfBit = 4; the SX1278 takes up to 10 MHz).
  *
  * MISO goes through two synchronising flip-flops; it is sampled at the end of each high phase of SCK, half a period
  * after the slave set it (after the previous falling edge, or before the first bit for bit 7), which leaves time
  * for those two flip-flops as long as halfBit >= 3.
  */
class SpiMaster(halfBit: Int) extends Module {
  require(halfBit >= 3, "MISO is synchronised by two flip-flops: halfBit must be at least 3")
  val io = IO(new Bundle {
    val wvalid = Input(Bool())
    val wdata  = Input(UInt(8.W))
    val done   = Output(Bool())       // 1: no transfer running, rdata holds the last byte received
    val rdata  = Output(UInt(8.W))
    val sck    = Output(Bool())
    val mosi   = Output(Bool())
    val miso   = Input(Bool())
  })
  val busy  = RegInit(false.B)
  val shift = RegInit(0.U(8.W))
  val rx    = RegInit(0.U(8.W))
  val bit   = RegInit(0.U(3.W))
  val phase = RegInit(0.U(log2Ceil(2 * halfBit).W))     // 0 .. halfBit-1: SCK low; halfBit .. 2*halfBit-1: SCK high
  val misoS = RegNext(RegNext(io.miso, false.B), false.B)

  when(!busy) {
    when(io.wvalid) { shift := io.wdata; busy := true.B; bit := 0.U; phase := 0.U }
  }.otherwise {
    when(phase === (2 * halfBit - 1).U) {               // end of the high phase: sample MISO, SCK falls
      phase := 0.U
      rx := Cat(rx(6, 0), misoS)
      shift := shift << 1
      bit := bit + 1.U
      when(bit === 7.U) { busy := false.B }
    }.otherwise { phase := phase + 1.U }
  }
  io.done  := !busy
  io.rdata := rx
  io.sck   := busy && phase >= halfBit.U
  io.mosi  := busy && shift(7)
}

/** The SX1278 module's lines as the SoC sees them. */
class LoraPins extends Bundle {
  val nss  = Output(Bool())          // chip select, active low
  val sck  = Output(Bool())
  val mosi = Output(Bool())
  val miso = Input(Bool())
  val rst  = Output(Bool())          // reset, active low
  val dio0 = Input(Bool())           // the modem's interrupt line 0 (TxDone here), read by polling
}
