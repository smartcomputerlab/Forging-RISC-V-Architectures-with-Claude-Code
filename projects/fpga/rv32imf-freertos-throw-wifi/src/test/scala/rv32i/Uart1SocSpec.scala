package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

/** UART1 (the ESP32 link) inside the whole system, with a program on the core. The program sends "HELLO\n" on UART1
  * as fast as the transmitter takes it, without reading anything; the test connects UART1's TX pin to its RX pin (a
  * loopback, as if the ESP32 echoed), so the bytes pile up in UART1's receive FIFO. Then the program reads them back
  * through UART1_STATUS / UART1_RX and sends each one on the USB UART (UART0), which the test decodes; finally it
  * writes UART1_STATUS to the LED register: transmitter ready, no byte waiting, no overflow (= 1).
  */
class Uart1SocSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {
  val Div = 8

  "The system" should "send on UART1 and receive the bytes back through its FIFO and registers" in {
    val text = "HELLO\n"
    val io = 1
    val a = new Asm()
    a.lui(io, 0x10000)
    for ((ch, k) <- text.zipWithIndex) {                          // UART1: send, waiting only for the transmitter
      a.label(s"t$k"); a.lw(3, 0x24, io); a.andi(3, 3, 1); a.beq(3, 0, s"t$k")
      a.addi(4, 0, ch.toLong); a.sw(4, 0x20, io)
    }
    for (k <- text.indices) {                                     // UART1 -> UART0, byte by byte
      a.label(s"r$k"); a.lw(3, 0x24, io); a.andi(3, 3, 2); a.beq(3, 0, s"r$k")
      a.lw(5, 0x28, io)
      a.label(s"u$k"); a.lw(3, 0x08, io); a.andi(3, 3, 1); a.beq(3, 0, s"u$k")
      a.sw(5, 0x04, io)
    }
    a.lw(6, 0x24, io); a.sw(6, 0x00, io)                          // LED = UART1_STATUS
    a.label("end"); a.jal(0, "end")

    test(new IceSugarSoC(a.words, uartDivisor = Div, mtimeDiv = 1, mtimeInc = 1)) { c =>
      c.clock.setTimeout(0)
      c.io.uartRx.poke(true.B)
      val uart = new StringBuilder
      var busy = false; var cnt = 0; var bit = 0; var sh = 0
      for (_ <- 0 until 4000) {
        c.io.uart1Rx.poke(c.io.uart1Tx.peek())                    // loopback
        val t = c.io.uartTx.peek().litToBoolean                   // decode UART0
        if (!busy) { if (!t) { busy = true; cnt = Div + Div / 2 - 1; bit = 0; sh = 0 } }
        else if (cnt == 0) {
          if (bit < 8) { sh |= (if (t) 1 << bit else 0); bit += 1; cnt = Div - 1 } else { uart += sh.toChar; busy = false }
        } else cnt -= 1
        c.clock.step()
      }
      uart.toString shouldBe text
      c.io.led.peek().litValue shouldBe 1                         // UART1: TX ready, nothing waiting, no overflow
      info("UART1 -> loopback -> UART1 FIFO -> UART0: " + uart.toString.replace("\n", "\\n"))
    }
  }
}
