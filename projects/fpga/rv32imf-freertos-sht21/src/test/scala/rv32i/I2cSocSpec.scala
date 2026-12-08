package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

/** The I2C register inside the whole system, with a small program on the core. The program releases SCL and pulls
  * SDA low (I2C = 0b01), then copies the pin levels (I2C bits 3:2) to the LED register over and over. The test
  * checks the open-drain outputs, then drives the pins (as the bus would) and reads them back through the LED: two
  * synchronising flip-flops, then the program's loop. After reset both lines are released (a free bus).
  */
class I2cSocSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {
  "The I2C port" should "drive open-drain lines and read the pin levels back" in {
    val io = 1
    val a = new Asm()
    a.lui(io, 0x10000)
    a.label("wait"); a.addi(2, 2, 1); a.addi(3, 0, 40); a.blt(2, 3, "wait")   // a little time: the test looks at reset
    a.addi(4, 0, 1); a.sw(4, 0x1c, io)                                       // SCL released, SDA low
    a.label("loop"); a.lw(5, 0x1c, io); a.srli(5, 5, 2); a.sw(5, 0x00, io); a.jal(0, "loop")

    test(new IceSugarSoC(a.words, uartDivisor = 8)) { c =>
      c.io.uartRx.poke(true.B)
      c.io.i2c.scl.poke(true.B); c.io.i2c.sda.poke(true.B)
      c.clock.step(5)
      c.io.i2c.sclLow.peek().litToBoolean shouldBe false            // after reset: both released
      c.io.i2c.sdaLow.peek().litToBoolean shouldBe false
      c.clock.step(200)
      c.io.i2c.sclLow.peek().litToBoolean shouldBe false            // the program wrote 0b01
      c.io.i2c.sdaLow.peek().litToBoolean shouldBe true
      for ((scl, sda) <- Seq((true, false), (false, false), (false, true), (true, true))) {
        c.io.i2c.scl.poke(scl.B); c.io.i2c.sda.poke(sda.B)
        c.clock.step(40)
        val want = (if (scl) 1 else 0) | (if (sda) 2 else 0)
        withClue(s"pins SCL=$scl SDA=$sda: ") { c.io.led.peek().litValue shouldBe want }
      }
    }
  }
}
