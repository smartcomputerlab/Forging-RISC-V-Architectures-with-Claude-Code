package rv32i

import chisel3._
import chisel3.util._

/** Full test of the iCESugar-Pro's extension headers, without the processor: the 97 signal pins of P2 to P6
  * (`Headers.allPins`; R8, the flash's chip select, is left alone). Either all of them HIGH, all LOW, or one at a time
  * HIGH (3.3 V) with the others LOW, so each pin can be found with a multimeter or an LED with a resistor to GND. The
  * terminal (115200 baud) says which pin is HIGH and where it is; keys choose:
  *
  *   h  all HIGH        0  all LOW        space  step through the pins, 1 s each (the start-up mode)
  *   n  next pin, held  p  previous pin, held                ?  the help text
  *
  * RGB LED: blinks green while stepping, blue while a pin is held, red for all LOW, white for all HIGH.
  */
object PinTest {
  val pins: Seq[(String, String)] = Headers.allPins
  val n: Int = pins.length

  def help(n: Int): String =
    "\r\n\r\niCESugar-Pro header test: the " + n + " signal pins of P2, P3, P4, P5, P6 (not R8: flash chip select).\r\n" +
    "Board seen as in Muse Lab's pin map (HDMI socket at the top). P2, P3, P5, P6: column from the left, row A = the\r\n" +
    "row the pin map lists first. P4: row from the top, left or right column. HIGH = 3.3 V, LOW = 0 V.\r\n" +
    "Keys: h = all HIGH | 0 = all LOW | space = one pin HIGH at a time, 1 s each | n / p = next / previous pin, held |" +
    " ? = help\r\n"
  def pinMsg(k: Int, pins: Seq[(String, String)] = pins): String = {
    val (ball, where) = pins(k)
    f"pin ${k + 1}%2d of ${pins.length}: $ball%-3s HIGH   $where\r\n"
  }
  def messages(pins: Seq[(String, String)]): Seq[String] = {
    val n = pins.length
    Seq(help(n)) ++ pins.indices.map(pinMsg(_, pins)) ++
      Seq("all " + n + " pins LOW\r\n", "all " + n + " pins HIGH\r\n", "stepping: each pin HIGH for 1 s in turn\r\n")
  }

  object Mode extends ChiselEnum { val step, hold, allLow, allHigh = Value }
}

/** `pins`: the pins driven (all 97 on the board; a few in simulation, where the message table is slow). */
class PinTest(clockHz: Int, uartDivisor: Int, stepCycles: Int, pins: Seq[(String, String)] = PinTest.pins)
    extends Module {
  import PinTest.Mode
  val n = pins.length
  val messages = PinTest.messages(pins)
  val MsgHelp = 0; val MsgAllLow: Int = n + 1; val MsgAllHigh: Int = n + 2; val MsgStep: Int = n + 3
  val io = IO(new Bundle {
    val pins   = Output(Vec(n, Bool()))
    val led    = Output(UInt(3.W))        // {blue, green, red}
    val uartTx = Output(Bool())
    val uartRx = Input(Bool())
  })

  // ---------------- messages: one byte ROM, each message ends with 0 ----------------
  val bytes  = messages.flatMap(m => m.map(_.toInt) :+ 0)
  val starts = messages.scanLeft(0)((a, m) => a + m.length + 1).init
  private val abits = log2Ceil(bytes.length + 1)
  // the ROM as a balanced tree of 2-input multiplexers on the address bits (a flat table becomes a chain of
  // thousands of comparisons, too deep for Yosys)
  private def tree(addr: UInt, bit: Int, base: Int): UInt = {
    if (bit < 0) (if (base < bytes.length) bytes(base) else 0).U(8.W)
    else {
      val lo = tree(addr, bit - 1, base)
      val hiBase = base + (1 << bit)
      if (hiBase >= bytes.length) lo else Mux(addr(bit), tree(addr, bit - 1, hiBase), lo)
    }
  }
  val startOf = VecInit(starts.map(_.U(abits.W)))

  val tx = Module(new UartTx(uartDivisor))
  val rx = Module(new UartRx(uartDivisor))
  rx.io.rx := io.uartRx
  io.uartTx := tx.io.tx

  val ptr      = RegInit(0.U(abits.W))       // next byte to send (0 byte: done)
  val printing = RegInit(true.B)             // the help text at start-up
  val ch = tree(ptr, abits - 1, 0)
  tx.io.valid := printing && ch =/= 0.U && tx.io.ready
  tx.io.data  := ch
  when(printing) {
    when(ch === 0.U) { printing := false.B }.elsewhen(tx.io.ready) { ptr := ptr + 1.U }
  }
  val msgBits    = log2Ceil(messages.length)
  val pending    = RegInit(MsgStep.U(msgBits.W))   // after the help: "stepping ..." then pin 1
  val hasPending = RegInit(true.B)
  def say(m: UInt): Unit = { pending := m; hasPending := true.B }   // the newest message wins
  when(!printing && hasPending) { ptr := startOf(pending); printing := true.B; hasPending := false.B }

  // ---------------- what is driven ----------------
  val mode  = RegInit(Mode.step)
  val sel   = RegInit(0.U(log2Ceil(n).W))
  val timer = RegInit(0.U(log2Ceil(stepCycles + 1).W))
  val first = RegInit(true.B)                // the first pin waits for the "stepping" message
  val next  = Mux(sel === (n - 1).U, 0.U, sel + 1.U)
  val prev  = Mux(sel === 0.U, (n - 1).U, sel - 1.U)

  when(mode === Mode.step) {
    when(first) {
      when(!hasPending && !printing) { say(1.U); first := false.B; timer := 0.U }
    }.elsewhen(timer === (stepCycles - 1).U) {
      timer := 0.U; sel := next; say(next +& 1.U)
    }.otherwise { timer := timer + 1.U }
  }

  rx.io.take := rx.io.valid
  when(rx.io.valid) {
    val k = rx.io.data
    when(k === 'n'.U || k === 'N'.U) {
      mode := Mode.hold; first := false.B; sel := next; say(next +& 1.U)
    }.elsewhen(k === 'p'.U || k === 'P'.U) {
      mode := Mode.hold; first := false.B; sel := prev; say(prev +& 1.U)
    }.elsewhen(k === ' '.U) {
      mode := Mode.step; first := true.B; sel := 0.U; say(MsgStep.U)   // then pin 1 again
    }.elsewhen(k === '0'.U) {
      mode := Mode.allLow; say(MsgAllLow.U)
    }.elsewhen(k === 'h'.U || k === 'H'.U) {
      mode := Mode.allHigh; say(MsgAllHigh.U)
    }.elsewhen(k === '?'.U) {
      say(MsgHelp.U)
    }
  }

  for (k <- 0 until n) {
    io.pins(k) := RegNext(MuxCase(false.B, Seq(
      (mode === Mode.allHigh) -> true.B,
      (mode === Mode.allLow)  -> false.B,
      (!first || mode =/= Mode.step) -> (sel === k.U))), false.B)
  }

  // RGB LED
  val blink = RegInit(0.U(log2Ceil(clockHz / 4 + 1).W))
  val on    = RegInit(false.B)
  when(blink === (clockHz / 4 - 1).U) { blink := 0.U; on := !on }.otherwise { blink := blink + 1.U }
  io.led := MuxCase(0.U, Seq(
    (mode === Mode.step)    -> Mux(on, 2.U, 0.U),
    (mode === Mode.hold)    -> 4.U,
    (mode === Mode.allLow)  -> 1.U,
    (mode === Mode.allHigh) -> 7.U))
}

/** Board top level: clock, RGB LED and UART as in IceSugarProTop, and every header pin as `io_<ball>`
  * (fpga/allpintest.lpf). */
class AllPinTestTop(clockHz: Int = 25000000, baud: Int = 115200) extends RawModule {
  val clk_i   = IO(Input(Clock()))
  val led_r   = IO(Output(Bool()))
  val led_g   = IO(Output(Bool()))
  val led_b   = IO(Output(Bool()))
  val uart_tx = IO(Output(Bool()))
  val uart_rx = IO(Input(Bool()))
  val pins = PinTest.pins.map { case (b, _) => IO(Output(Bool())).suggestName(s"io_$b") }

  val porCount = withClockAndReset(clk_i, false.B) { RegInit(0.U(4.W)) }
  val porDone  = porCount.andR
  withClockAndReset(clk_i, false.B) { when(!porDone) { porCount := porCount + 1.U } }
  val t = withClockAndReset(clk_i, !porDone) {
    Module(new PinTest(clockHz, (clockHz + baud / 2) / baud, stepCycles = clockHz))
  }
  t.io.uartRx := uart_rx
  uart_tx := t.io.uartTx
  led_r := t.io.led(0); led_g := t.io.led(1); led_b := t.io.led(2)
  for (k <- pins.indices) pins(k) := t.io.pins(k)
}

/** Writes fpga/build/AllPinTestTop.v; build it with fpga/allpintest.lpf (see PINTEST.md). */
object EmitPinTest extends App {
  (new chisel3.stage.ChiselStage).emitVerilog(new AllPinTestTop, Array("--target-dir", "fpga/build"))
  println("wrote fpga/build/AllPinTestTop.v")
}
