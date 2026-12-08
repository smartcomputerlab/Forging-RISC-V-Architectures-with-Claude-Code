package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

/** The header test. The 97 messages are checked against the pin table directly. The behaviour is simulated with the
  * same design on the first 6 pins (with all 97, the message table makes the simulator too slow: over 2 hours), a
  * fast UART (8 cycles per bit) and short steps: the terminal text, that exactly one pin is HIGH and which, the
  * stepping order with the wrap-around from the last pin to the first, and the keys. */
class PinTestSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {
  val Div = 8
  val Step = 5000                       // longer than one pin line takes to print (about 4,500 cycles here)
  val n = 6
  val few = PinTest.pins.take(n)

  "PinTest" should "have one message per header pin, naming its ball and place" in {
    PinTest.n shouldBe 97
    PinTest.pins.map(_._1).distinct.length shouldBe 97
    PinTest.pins.map(_._1) should not contain "R8"
    for (k <- 0 until 97) {
      val m = PinTest.pinMsg(k)
      m should startWith(f"pin ${k + 1}%2d of 97: ${PinTest.pins(k)._1}")
      m should endWith(PinTest.pins(k)._2 + "\r\n")
    }
  }

  it should "drive one pin at a time, say which, and obey the keys" in {
    test(new PinTest(clockHz = 1000, uartDivisor = Div, stepCycles = Step, pins = few)) { c =>
      c.clock.setTimeout(0)
      c.io.uartRx.poke(true.B)
      val uart = new StringBuilder
      var busy = false; var cnt = 0; var bit = 0; var sh = 0
      var txBits: List[Boolean] = Nil
      def step(): Unit = {
        val t = c.io.uartTx.peek().litToBoolean
        if (!busy) { if (!t) { busy = true; cnt = Div + Div / 2 - 1; bit = 0; sh = 0 } }
        else if (cnt == 0) {
          if (bit < 8) { sh |= (if (t) 1 << bit else 0); bit += 1; cnt = Div - 1 } else { uart += sh.toChar; busy = false }
        } else cnt -= 1
        val pin = txBits match { case b :: r => txBits = r; b; case Nil => true }
        c.io.uartRx.poke(pin.B)
        c.clock.step()
      }
      def pins: Seq[Boolean] = (0 until n).map(k => c.io.pins(k).peek().litToBoolean)
      def high: Seq[Int] = pins.zipWithIndex.collect { case (true, k) => k }
      def key(ch: Char): Unit = {
        txBits = (false :: (0 until 8).map(k => ((ch >> k) & 1) == 1).toList ::: List(true)).flatMap(b => List.fill(Div)(b))
        while (txBits.nonEmpty) step()
        // the reply: a line already being printed may finish first, so wait for the end of the reply itself
        var w = 0
        while (w < 12000) { step(); w += 1 }
      }

      // start-up: help, "stepping", then pins 1 ... 6 and 1 again, each alone for Step cycles
      while (!uart.toString.contains("stepping")) { step(); high shouldBe empty }
      val seen = scala.collection.mutable.ArrayBuffer.empty[Seq[Int]]
      for (_ <- 0 until 7 * Step + 1000) {
        step()
        val h = high
        h.length should be <= 1
        if (seen.isEmpty || seen.last != h) seen += h
      }
      seen.filter(_.nonEmpty).map(_.head).take(7) shouldBe Seq(0, 1, 2, 3, 4, 5, 0)
      val text = uart.toString
      text should include("header test")
      for (k <- 0 until n) text should include(PinTest.pinMsg(k, few))
      info(text.split("\r\n").filter(_.startsWith("pin")).take(4).mkString(" | "))

      uart.clear(); key('n'); val held = high; held.length shouldBe 1
      uart.toString should endWith(PinTest.pinMsg(held.head, few))
      for (_ <- 0 until 2 * Step) step(); high shouldBe held                    // held, not stepping
      uart.clear(); key('p'); high shouldBe Seq(held.head - 1); uart.toString should endWith(PinTest.pinMsg(held.head - 1, few))
      uart.clear(); key('h'); pins.forall(identity) shouldBe true; uart.toString should endWith("all 6 pins HIGH\r\n")
      uart.clear(); key('0'); pins.exists(identity) shouldBe false; uart.toString should endWith("all 6 pins LOW\r\n")
      // space: stepping again from pin 1. key() waits 12,000 cycles, during which it may already have stepped on: the
      // pin HIGH now is the last one announced since "stepping"
      uart.clear(); key(' ')
      val since = uart.toString.split("stepping", 2)
      since.length shouldBe 2
      val announced = since(1).split("\r\n").filter(_.startsWith("pin"))
      announced.head shouldBe PinTest.pinMsg(0, few).stripSuffix("\r\n")
      high shouldBe Seq(announced.length - 1)
    }
  }
}
