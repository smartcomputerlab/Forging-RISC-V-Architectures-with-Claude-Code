package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

import scala.collection.mutable

/** The whole MicroPython system (MpySoC), cycle by cycle: the core with its memory waits, the boot ROM (boot_sim.hex:
  * the real boot ROM with a 1 KiB data test instead of 64 KiB), the SDRAM controller and both caches against the
  * SDRAM model, the SPI flash port against a flash model holding an image (header + a small test program), the UART.
  *
  * The ROM must test the SDRAM, wake the flash (0xAB), read the image with 0x03 at 1 MiB, copy it into the SDRAM,
  * check the checksum and jump to it. The program then runs from the SDRAM (instruction cache): it writes 64 words
  * into the SDRAM, reads them back, compares the sums, prints "OK" (or "BAD") on the UART and sets the LED to 5.
  * MicroPython itself is checked on the instruction-level simulator (tools/mpy_check.py): this simulator runs at a
  * few hundred cycles per second.
  */
class MpySocSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {
  val Div = 8
  val SdramInit = 50

  /** SPI flash, mode 0: MOSI sampled on rising SCK; MISO changes only after a falling SCK edge. The byte that
    * follows is prepared at the 8th rising edge but goes out only from the falling edge after it (until then the
    * last bit of the current byte stays on MISO, where the master samples it). */
  class FlashModel(data: Array[Byte]) {
    val cmds = mutable.ArrayBuffer.empty[Int]
    private var sel = false; private var lastSck = false
    private var bits = 0; private var rx = 0; private var tx = 0xff; private var txBit = 7
    private var pending = -1                        // the next byte, waiting for the falling edge
    private var cmd = -1; private var n = 0; private var addr = 0
    var bytesRead = 0
    def byteOut(): Int = {
      if (cmd == 0x03 && n >= 3) {
        val v = if (addr < data.length) data(addr) & 0xff else 0xff
        addr += 1; bytesRead += 1; v
      } else 0xff
    }
    def step(csN: Boolean, sck: Boolean, mosi: Boolean): Boolean = {
      if (csN) { sel = false; lastSck = sck; return true }
      if (!sel) { sel = true; bits = 0; rx = 0; cmd = -1; n = 0; addr = 0; tx = 0xff; txBit = 7; pending = -1 }
      if (sck && !lastSck) {
        rx = (rx << 1) | (if (mosi) 1 else 0); bits += 1
        if (bits == 8) {
          if (cmd < 0) { cmd = rx; cmds += rx }
          else if (cmd == 0x03 && n < 3) { addr = (addr << 8) | rx; n += 1 }
          bits = 0; rx = 0
          pending = byteOut()
        }
      }
      if (!sck && lastSck) {
        if (pending >= 0) { tx = pending; txBit = 7; pending = -1 } else txBit = (txBit + 7) % 8
      }
      lastSck = sck
      ((tx >> txBit) & 1) == 1
    }
  }

  /** The test program, linked at 0x80000000. */
  def payload(): Seq[Long] = {
    val a = new Asm()
    a.li(1, 0x10000000L); a.li(2, 0x80001000L); a.li(3, 0); a.li(4, 64); a.li(7, 0)
    a.label("w"); a.slli(5, 3, 2); a.add(5, 5, 2); a.add(6, 3, 3); a.add(6, 6, 3); a.addi(6, 6, 1)
    a.sw(6, 0, 5); a.add(7, 7, 6); a.addi(3, 3, 1); a.blt(3, 4, "w")
    a.li(3, 0); a.li(8, 0)
    a.label("r"); a.slli(5, 3, 2); a.add(5, 5, 2); a.lw(6, 0, 5); a.add(8, 8, 6); a.addi(3, 3, 1); a.blt(3, 4, "r")
    a.bne(7, 8, "bad")
    def say(s: String, tag: String): Unit = for ((ch, k) <- s.zipWithIndex) {
      a.label(s"$tag$k"); a.lw(9, 8, 1); a.andi(9, 9, 1); a.beq(9, 0, s"$tag$k"); a.li(10, ch.toLong); a.sw(10, 4, 1)
    }
    say("OK\n", "ok"); a.li(10, 5); a.sw(10, 0, 1)
    a.label("end"); a.jal(0, "end")
    a.label("bad"); say("BAD\n", "bd"); a.li(10, 1); a.sw(10, 0, 1)
    a.label("end2"); a.jal(0, "end2")
    a.words
  }

  "The MicroPython system" should "boot: test the SDRAM, copy the image from the flash, run it from the SDRAM" in {
    val rom = FpgaMap.readHex("boot/boot_sim.hex")
    val prog = payload()
    var c = 0L
    for (w <- prog) c = (((c << 1) | (c >>> 31)) & 0xffffffffL) ^ w
    val img = Seq(0x3159504dL, 4L * prog.length, c, 0x80000000L) ++ prog
    val flash = Array.fill[Byte](0x100000 + 4 * img.length)(0xff.toByte)
    for ((w, k) <- img.zipWithIndex; b <- 0 until 4) flash(0x100000 + 4 * k + b) = ((w >> (8 * b)) & 0xff).toByte
    test(new MpySoC(rom, Div, mtimeDiv = 1, sdramInit = SdramInit, video = false)) { d =>
      d.clock.setTimeout(0)
      d.io.uartRx.poke(true.B)
      d.io.i2c.scl.poke(true.B); d.io.i2c.sda.poke(true.B)
      val sdram = new SdramModel(SdramInit)
      val fl = new FlashModel(flash)
      val rnd = new scala.util.Random(3)
      val uart = new StringBuilder
      var busy = false; var cnt = 0; var bit = 0; var sh = 0
      var cyc = 0L
      val t0 = System.nanoTime()
      def stop = { val u = uart.toString; u.contains("BAD") || (u.contains("boot: ") && u.endsWith("\r\n")) }
      while (d.io.led.peek().litValue != 5 && !stop && cyc < 400000) {
        val p = d.io.sdram
        val drv = sdram.cycle(p.csN.peek().litToBoolean, p.rasN.peek().litToBoolean, p.casN.peek().litToBoolean,
          p.weN.peek().litToBoolean, p.a.peek().litValue.toInt, p.ba.peek().litValue.toInt, p.dqm.peek().litValue.toInt,
          p.dqOut.peek().litValue.toInt, p.dqOe.peek().litToBoolean)
        p.dqIn.poke(drv.getOrElse(rnd.nextInt(65536)).U)
        val miso = fl.step(d.io.flash.csN.peek().litToBoolean, d.io.flash.sck.peek().litToBoolean,
          d.io.flash.mosi.peek().litToBoolean)
        d.io.flash.miso.poke(miso.B)
        val t = d.io.uartTx.peek().litToBoolean
        if (!busy) { if (!t) { busy = true; cnt = Div + Div / 2 - 1; bit = 0; sh = 0 } }
        else if (cnt == 0) {
          if (bit < 8) { sh |= (if (t) 1 << bit else 0); bit += 1; cnt = Div - 1 } else { uart += sh.toChar; busy = false }
        } else cnt -= 1
        d.clock.step(); cyc += 1
        if (cyc % 20000 == 0) println(f"  cycle $cyc%7d: UART ${uart.length}%3d bytes, flash bytes read ${fl.bytesRead}, " +
          s"SDRAM reads ${sdram.reads} writes ${sdram.writes} errors ${sdram.errors.length}")
      }
      for (_ <- 0 until 400) d.clock.step()
      val secs = (System.nanoTime() - t0) / 1e9
      val text = uart.toString
      info(f"$cyc cycles in $secs%.0f s; UART: " + text.replace("\r\n", " | ").replace("\n", " | "))
      info(s"SDRAM: ${sdram.reads} line reads, ${sdram.writes} halfword writes, ${sdram.refreshes} refreshes, " +
        s"longest refresh gap ${sdram.maxRefreshGap}; flash commands ${fl.cmds.map(x => f"0x$x%02x").mkString(" ")}, " +
        s"${fl.bytesRead} bytes read")
      sdram.errors shouldBe empty
      text should include("SDRAM ok (32 MiB address lines, 1 KiB data)")
      text should include(s"flash ${4 * prog.length} bytes, checksum ok; starting MicroPython")
      text should include("MicroPython\r\nOK")             // (the program's final "\n" is still on the line when it sets the LED)
      text should not include ("BAD")
      d.io.led.peek().litValue shouldBe 5
      fl.cmds.toSeq.take(2) shouldBe Seq(0xab, 0x03)
    }
  }
}
