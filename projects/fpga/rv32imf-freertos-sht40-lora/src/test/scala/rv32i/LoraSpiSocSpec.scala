package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

import scala.collection.mutable

/** The SX1278 port (SPI master, NSS, RESET, DIO0) inside the whole system, with a program on the core. The program:
  * pulses RESET (LORA_CTRL = 2, then 0); selects the chip (LORA_CTRL = 1), sends 0x42 (read RegVersion) and 0x00,
  * deselects; then a write burst: 0x81 0x88 0xa5 (register 0x01 = 0x88, then 0x02 = 0xa5); then sends on UART0 the
  * byte received during the second transfer (the version) and LORA_STATUS (DIO0 in bit 1). The test plays an SPI slave
  * in mode 0 (MOSI sampled on rising SCK, MISO changed after falling SCK, MSB first) that answers 0x12 to a read of
  * register 0x42, and checks: the bytes on MOSI, grouped by NSS; MISO reaching the program; RESET low once; NSS high
  * outside the transfers; SCK low while idle; DIO0 read back.
  */
class LoraSpiSocSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {
  val Div = 8

  "The LoRa SPI port" should "exchange bytes with an SPI slave in mode 0, with NSS, RESET and DIO0" in {
    val io = 1
    val a = new Asm()
    a.lui(io, 0x10000)
    def ctrl(v: Int): Unit = { a.addi(7, 0, v); a.sw(7, 0x28, io) }
    var lbl = 0
    def xfer(b: Int): Unit = {                                    // LORA_DATA = b, wait for done
      a.addi(4, 0, b.toLong); a.sw(4, 0x20, io)
      lbl += 1; a.label(s"x$lbl"); a.lw(3, 0x24, io); a.andi(3, 3, 1); a.beq(3, 0, s"x$lbl")
    }
    def uart(reg: Int): Unit = {                                  // UART0 <- x(reg)
      lbl += 1; a.label(s"u$lbl"); a.lw(3, 0x08, io); a.andi(3, 3, 1); a.beq(3, 0, s"u$lbl")
      a.sw(reg, 0x04, io)
    }
    ctrl(2); a.addi(2, 0, 0); a.label("rw"); a.addi(2, 2, 1); a.addi(3, 0, 20); a.blt(2, 3, "rw"); ctrl(0)
    ctrl(1); xfer(0x42); xfer(0x00); ctrl(0)
    a.lw(5, 0x20, io)                                             // the version
    ctrl(1); xfer(0x81); xfer(0x88); xfer(0xa5); ctrl(0)
    uart(5)
    a.lw(6, 0x24, io); uart(6)
    a.label("end"); a.jal(0, "end")

    test(new IceSugarSoC(a.words, uartDivisor = Div)) { c =>
      c.clock.setTimeout(0)
      c.io.uartRx.poke(true.B)
      c.io.i2c.scl.poke(true.B); c.io.i2c.sda.poke(true.B)
      c.io.lora.dio0.poke(true.B)
      // the slave
      val frames = mutable.ArrayBuffer.empty[mutable.ArrayBuffer[Int]]
      var inFrame = false; var bits = 0; var rx = 0; var tx = 0xff; var txBit = 7
      var lastSck = false; var miso = true
      var loaded = false                                          // a new byte was just loaded: its MSB stays out
      var resetLows = 0; var lastRst = true
      var sckWhileIdle = false
      // UART0
      val uart = mutable.ArrayBuffer.empty[Int]
      var busy = false; var cnt = 0; var bit = 0; var sh = 0
      for (_ <- 0 until 6000) {
        val nss = c.io.lora.nss.peek().litToBoolean
        val sck = c.io.lora.sck.peek().litToBoolean
        val mosi = c.io.lora.mosi.peek().litToBoolean
        val rst = c.io.lora.rst.peek().litToBoolean
        if (!rst && lastRst) resetLows += 1
        lastRst = rst
        if (nss) { inFrame = false; if (sck) sckWhileIdle = true }
        else {
          if (!inFrame) { inFrame = true; frames += mutable.ArrayBuffer.empty[Int]; bits = 0; rx = 0; tx = 0x00; txBit = 7 }
          if (sck && !lastSck) {                                  // rising: sample MOSI
            rx = (rx << 1) | (if (mosi) 1 else 0); bits += 1
            if (bits == 8) {
              frames.last += rx
              tx = if (frames.last.length == 1 && rx == 0x42) 0x12 else 0x00   // the answer to "read 0x42"
              bits = 0; rx = 0; txBit = 7; loaded = true
            }
          }
          if (!sck && lastSck) {                                  // falling: next bit (or the new byte's MSB)
            if (loaded) loaded = false else txBit = (txBit + 7) % 8
          }
          miso = ((tx >> txBit) & 1) == 1
        }
        lastSck = sck
        c.io.lora.miso.poke((if (nss) true else miso).B)
        val t = c.io.uartTx.peek().litToBoolean
        if (!busy) { if (!t) { busy = true; cnt = Div + Div / 2 - 1; bit = 0; sh = 0 } }
        else if (cnt == 0) {
          if (bit < 8) { sh |= (if (t) 1 << bit else 0); bit += 1; cnt = Div - 1 } else { uart += sh; busy = false }
        } else cnt -= 1
        c.clock.step()
      }
      info("SPI frames: " + frames.map(_.map(b => f"0x$b%02x").mkString(" ")).mkString(" | ") +
        "; UART0: " + uart.map(b => f"0x$b%02x").mkString(" "))
      frames.map(_.toSeq).toSeq shouldBe Seq(Seq(0x42, 0x00), Seq(0x81, 0x88, 0xa5))
      uart.toSeq shouldBe Seq(0x12, 0x03)                         // the version; LORA_STATUS: done, DIO0 high
      resetLows shouldBe 1
      sckWhileIdle shouldBe false
      c.io.lora.nss.peek().litToBoolean shouldBe true
      c.io.lora.rst.peek().litToBoolean shouldBe true
    }
  }
}
