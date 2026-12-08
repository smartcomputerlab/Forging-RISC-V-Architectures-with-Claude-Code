package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

/** The UART receiver with its FIFO (`UartRxFifo`, used for the USB terminal and for the ESP32): bytes arriving back
  * to back are all kept, in order, up to the FIFO's size, while nobody reads; more are dropped and flagged. */
class UartFifoSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {
  val Div = 8

  "UartRxFifo" should "keep 256 bytes received back to back without reading, in order, then flag the overflow" in {
    test(new UartRxFifo(Div, 256)) { c =>
      c.clock.setTimeout(0)
      c.io.rx.poke(true.B); c.io.take.poke(false.B)
      val rnd = new scala.util.Random(5)
      val sent = Seq.fill(300)(rnd.nextInt(256))
      def frame(b: Int): Seq[Boolean] =
        (false +: (0 until 8).map(k => ((b >> k) & 1) == 1) :+ true).flatMap(x => Seq.fill(Div)(x))
      for (b <- sent; bit <- frame(b)) { c.io.rx.poke(bit.B); c.clock.step() }
      c.io.rx.poke(true.B); c.clock.step(3 * Div)
      c.io.overflow.peek().litToBoolean shouldBe true
      val got = scala.collection.mutable.ArrayBuffer.empty[Int]
      while (c.io.valid.peek().litToBoolean) {
        got += c.io.data.peek().litValue.toInt
        c.io.take.poke(true.B); c.clock.step(); c.io.take.poke(false.B)
      }
      got.toSeq shouldBe sent.take(256)
      // empty again: more bytes are received normally
      for (b <- Seq(0x41, 0x0a); bit <- frame(b)) { c.io.rx.poke(bit.B); c.clock.step() }
      c.io.rx.poke(true.B); c.clock.step(3 * Div)
      c.io.data.peek().litValue shouldBe 0x41
      c.io.take.poke(true.B); c.clock.step(); c.io.take.poke(false.B)
      c.io.data.peek().litValue shouldBe 0x0a
      c.io.take.poke(true.B); c.clock.step(); c.io.take.poke(false.B)
      c.io.valid.peek().litToBoolean shouldBe false
    }
  }
}
