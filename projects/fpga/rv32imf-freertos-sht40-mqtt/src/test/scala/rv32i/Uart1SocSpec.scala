package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

/** UART1 (the line to the ESP32-C3) inside the whole system, with a program on the core: it sends "SHT 1 0 23.44\n"
  * on UART1 (polling UART1_STATUS), then "ok\n" on UART0, then writes UART1_STATUS to the LED register. The test
  * decodes both serial pins: each UART gets only its own text, and UART1 reports its transmitter ready at the end.
  * The other I/O registers are still where they were (the I/O area grew from 32 to 64 bytes).
  */
class Uart1SocSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {
  val Div = 8

  class Rx {
    val got = new StringBuilder
    private var busy = false; private var cnt = 0; private var bit = 0; private var sh = 0
    def sample(t: Boolean): Unit =
      if (!busy) { if (!t) { busy = true; cnt = Div + Div / 2 - 1; bit = 0; sh = 0 } }
      else if (cnt == 0) {
        if (bit < 8) { sh |= (if (t) 1 << bit else 0); bit += 1; cnt = Div - 1 } else { got += sh.toChar; busy = false }
      } else cnt -= 1
  }

  "The system" should "send on UART1 and on UART0 separately" in {
    val text1 = "SHT 1 0 23.44\n"
    val text0 = "ok\n"
    val io = 1
    val a = new Asm()
    a.lui(io, 0x10000)
    for ((ch, k) <- text1.zipWithIndex) {
      a.label(s"a$k"); a.lw(3, 0x24, io); a.andi(3, 3, 1); a.beq(3, 0, s"a$k")
      a.addi(4, 0, ch.toLong); a.sw(4, 0x20, io)
    }
    for ((ch, k) <- text0.zipWithIndex) {
      a.label(s"b$k"); a.lw(3, 0x08, io); a.andi(3, 3, 1); a.beq(3, 0, s"b$k")
      a.addi(4, 0, ch.toLong); a.sw(4, 0x04, io)
    }
    a.label("w"); a.lw(3, 0x24, io); a.andi(3, 3, 1); a.beq(3, 0, "w")
    a.lw(6, 0x24, io); a.sw(6, 0x00, io)
    a.label("end"); a.jal(0, "end")

    test(new IceSugarSoC(a.words, uartDivisor = Div)) { c =>
      c.clock.setTimeout(0)
      c.io.uartRx.poke(true.B)
      c.io.i2c.scl.poke(true.B); c.io.i2c.sda.poke(true.B)
      val u0 = new Rx; val u1 = new Rx
      for (_ <- 0 until 2600) {
        u0.sample(c.io.uartTx.peek().litToBoolean)
        u1.sample(c.io.uart1Tx.peek().litToBoolean)
        c.clock.step()
      }
      u1.got.toString shouldBe text1
      u0.got.toString shouldBe text0
      c.io.led.peek().litValue shouldBe 1
      info("UART1: " + u1.got.toString.replace("\n", "\\n") + ", UART0: " + u0.got.toString.replace("\n", "\\n"))
    }
  }
}
