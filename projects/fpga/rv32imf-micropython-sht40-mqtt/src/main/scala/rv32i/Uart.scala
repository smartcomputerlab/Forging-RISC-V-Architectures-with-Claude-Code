package rv32i

import chisel3._
import chisel3.util._

/** UART transmitter, 8 data bits, no parity, 1 stop bit (8N1), LSB first. `divisor` = clock cycles per bit.
  * `ready` is high when a new byte can be written (`valid`). The line idles high. */
class UartTx(divisor: Int) extends Module {
  require(divisor >= 2)
  val io = IO(new Bundle {
    val valid = Input(Bool())
    val data  = Input(UInt(8.W))
    val ready = Output(Bool())
    val tx    = Output(Bool())
  })
  val shift = RegInit("h3ff".U(10.W))          // stop bit, 8 data bits, start bit (sent LSB first)
  val bits  = RegInit(0.U(4.W))                // bits left to send
  val count = RegInit(0.U(log2Ceil(divisor).W))
  io.ready := bits === 0.U
  io.tx    := shift(0)
  when(io.ready && io.valid) {
    shift := Cat(1.U(1.W), io.data, 0.U(1.W))
    bits  := 10.U
    count := 0.U
  }.elsewhen(bits =/= 0.U) {
    when(count === (divisor - 1).U) {
      count := 0.U
      shift := Cat(1.U(1.W), shift(9, 1))
      bits  := bits - 1.U
    }.otherwise { count := count + 1.U }
  }
}

/** UART receiver, 8N1. The input is synchronized (two flip-flops), a falling edge starts a frame, each bit is
  * sampled in the middle of its period. `valid` stays high until `take` (the byte has been read). */
class UartRx(divisor: Int) extends Module {
  require(divisor >= 4)
  val io = IO(new Bundle {
    val rx    = Input(Bool())
    val valid = Output(Bool())
    val data  = Output(UInt(8.W))
    val take  = Input(Bool())
  })
  val rxSync = RegNext(RegNext(io.rx, true.B), true.B)
  val busy   = RegInit(false.B)
  val count  = RegInit(0.U(log2Ceil(divisor * 3 / 2 + 1).W))
  val bitIdx = RegInit(0.U(4.W))
  val shift  = RegInit(0.U(8.W))
  val full   = RegInit(false.B)
  val data   = RegInit(0.U(8.W))
  when(io.take) { full := false.B }
  when(!busy) {
    when(!rxSync) {                              // start bit: wait 1.5 bit periods to the middle of bit 0
      busy := true.B; count := (divisor * 3 / 2 - 1).U; bitIdx := 0.U
    }
  }.otherwise {
    when(count === 0.U) {
      when(bitIdx === 8.U) {                     // middle of the stop bit
        busy := false.B
        when(rxSync) { data := shift; full := true.B }   // keep the byte only if the stop bit is 1
      }.otherwise {
        shift := Cat(rxSync, shift(7, 1))
        bitIdx := bitIdx + 1.U
        count := (divisor - 1).U
      }
    }.otherwise { count := count - 1.U }
  }
  io.valid := full
  io.data  := data
}

/** UART receiver with a receive FIFO of `depth` bytes (a power of two): the same interface as [[UartRx]] (`valid`:
  * a byte is waiting, `data`: the oldest one, `take`: remove it), but up to `depth` bytes can arrive before the
  * software reads them. Bytes that arrive while the FIFO is full are dropped; `overflow` stays high from then on
  * until reset (a diagnostic). The FIFO is a memory with an asynchronous read (LUT RAM).
  */
class UartRxFifo(divisor: Int, depth: Int = 256) extends Module {
  require(depth >= 2 && isPow2(depth))
  val io = IO(new Bundle {
    val rx       = Input(Bool())
    val valid    = Output(Bool())
    val data     = Output(UInt(8.W))
    val take     = Input(Bool())
    val overflow = Output(Bool())
  })
  val rx = Module(new UartRx(divisor))
  rx.io.rx := io.rx
  rx.io.take := rx.io.valid                        // move every received byte into the FIFO at once

  val aw    = log2Ceil(depth)
  val mem   = Mem(depth, UInt(8.W))
  val head  = RegInit(0.U((aw + 1).W))             // next write (extra bit: full / empty)
  val tail  = RegInit(0.U((aw + 1).W))             // next read
  val empty = head === tail
  val full  = head(aw - 1, 0) === tail(aw - 1, 0) && head(aw) =/= tail(aw)
  val ovf   = RegInit(false.B)

  when(rx.io.valid) {
    when(!full) { mem(head(aw - 1, 0)) := rx.io.data; head := head + 1.U }
      .otherwise { ovf := true.B }
  }
  when(io.take && !empty) { tail := tail + 1.U }
  io.valid    := !empty
  io.data     := mem(tail(aw - 1, 0))
  io.overflow := ovf
}
