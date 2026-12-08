package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

import scala.collection.mutable

/** The real FreeRTOS firmware (firmware/freertos.hex: the SHT40 station, on the terminal and the PMOD-LCD 0.96 inch)
  * on the whole FPGA system, cycle by cycle: the RV32IMF core with its FPU and its timer interrupt, the 32 KiB RAM
  * preloaded with the image, the CLINT, the UART, the LCD port and the I2C port. The test decodes `uartTx`, and plays the LCD at each of the four placements on P3 by
  * decoding the 16 LCD pins (CS, SCK, MOSI, DC and RESET of each placement).
  *
  * Treadle simulates this system at about 100 cycles per second, so only the start-up is run. A FreeRTOS tick is
  * 10,000 cycles here (mtime counts one per cycle; the board: 250,000). Checked: the banner; at placement 4 (the
  * default, where the module was found on the board), a hardware reset (RESET low for at least 20 ms = 20,000 cycles
  * here, then high), sleep out at least 120 ms later, then, at least 120 ms after that, the whole set-up sequence of
  * Muse Lab's demo for this panel, the landscape orientation, inversion on and display on, then the start of the
  * first screen (the title bar's window, with the panel's offsets, and its first pixels). Placements 1 to 3 receive
  * nothing, and no byte is cut short. About 70 minutes. (The I2C lines are left to their pull-ups: no sensor.)
  *
  * The second test runs the firmware built without LCD drawing (freertos_nolcd.hex, also with a shorter I2C bit
  * time: 25 cycles per half period) with a model of the SHT40 on the I2C pins (Sht40Model): reading #1 at start-up
  * (about 61,000 instructions). The temperatures and humidities expected
  * are computed in Scala Float (binary32) in the firmware's order of operations.
  */
class FpgaFreeRtosSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {
  private val Div = 8                   // UART: clock cycles per bit

  /** The ST7735S start-up as the LCD must receive it: (byte, dc). Written here from Muse Lab's demo program for this
    * panel (lcd_init.c), not read from the firmware. */
  private def cmd(c: Int, d: Int*): Seq[(Int, Boolean)] = (c, false) +: d.map(x => (x, true))
  private val Wake = cmd(0x11)
  private val Setup =
    cmd(0xb1, 0x05, 0x3c, 0x3c) ++ cmd(0xb2, 0x05, 0x3c, 0x3c) ++ cmd(0xb3, 0x05, 0x3c, 0x3c, 0x05, 0x3c, 0x3c) ++
    cmd(0xb4, 0x03) ++ cmd(0xc0, 0xab, 0x0b, 0x04) ++ cmd(0xc1, 0xc5) ++ cmd(0xc2, 0x0d, 0x00) ++
    cmd(0xc3, 0x8d, 0x6a) ++ cmd(0xc4, 0x8d, 0xee) ++ cmd(0xc5, 0x0f) ++
    cmd(0xe0, 0x07, 0x0e, 0x08, 0x07, 0x10, 0x07, 0x02, 0x07, 0x09, 0x0f, 0x25, 0x36, 0x00, 0x08, 0x04, 0x10) ++
    cmd(0xe1, 0x0a, 0x0d, 0x08, 0x07, 0x0f, 0x07, 0x02, 0x07, 0x09, 0x0f, 0x25, 0x35, 0x00, 0x09, 0x04, 0x10) ++
    cmd(0xfc, 0x80) ++ cmd(0x3a, 0x05) ++ cmd(0x36, 0x78) ++ cmd(0x21) ++ cmd(0x29)
  // first screen (the start screen): title bar 160 x 16 in navy (0x0010): window columns 1..160, rows 26..41 (the panel's offsets)
  private val TitleStart = cmd(0x2a, 0x00, 0x01, 0x00, 0xa0) ++ cmd(0x2b, 0x00, 0x1a, 0x00, 0x29) ++ cmd(0x2c) ++
    Seq.fill(8)(Seq((0x00, true), (0x10, true))).flatten

  /** SPI receiver, mode 0 (see LcdSpec). Records (cycle, byte, dc). */
  class SpiRx {
    val got = mutable.ArrayBuffer.empty[(Long, Int, Boolean)]
    private var lastSck = false
    private var bits = 0
    private var v = 0
    var cut = 0
    def sample(cycle: Long, cs: Boolean, sck: Boolean, mosi: Boolean, dc: Boolean): Unit = {
      if (cs) { if (bits != 0) cut += 1; bits = 0; v = 0 }
      else if (sck && !lastSck) {
        v = (v << 1) | (if (mosi) 1 else 0); bits += 1
        if (bits == 8) { got += ((cycle, v, dc)); bits = 0; v = 0 }
      }
      lastSck = sck
    }
  }

  "FreeRTOS" should "print the banner and start the LCD at placement 4" in {
    val firmware = FpgaMap.readHex("firmware/freertos.hex")
    test(new IceSugarSoC(firmware, Div, mtimeDiv = 1, mtimeInc = 1)).withAnnotations(TestUtil.waves) { c =>
      c.clock.setTimeout(0)
      c.io.uartRx.poke(true.B)
      c.io.i2c.scl.poke(true.B); c.io.i2c.sda.poke(true.B)              // the pull-ups, no sensor
      val uart = new StringBuilder
      var rxBusy = false; var cnt = 0; var bit = 0; var shift = 0
      val places = Headers.placements
      val rx = Seq.fill(places.length)(new SpiRx)
      val Default = 3                                              // placement 4: index 3
      val resetLow = mutable.ArrayBuffer.empty[(Long, Boolean)]   // its RESET pin: (cycle, level) changes
      var lastRst = true
      var cycle = 0L
      val want = Wake ++ Setup ++ TitleStart
      val t0 = System.nanoTime()

      def step(): Unit = {
        val tx = c.io.uartTx.peek().litToBoolean
        if (!rxBusy) { if (!tx) { rxBusy = true; cnt = Div + Div / 2 - 1; bit = 0; shift = 0 } }
        else if (cnt == 0) {
          if (bit < 8) { shift |= (if (tx) 1 << bit else 0); bit += 1; cnt = Div - 1 }
          else { tx shouldBe true; uart += shift.toChar; rxBusy = false }
        } else cnt -= 1
        val pins = Headers.lcdSpots.indices.map(g => (0 until 8).map(k => c.io.lcd(g)(k).peek().litToBoolean))
        for ((pl, p) <- places.zipWithIndex) {
          val g = pins(pl._1)
          val sig = 4 * pl._2
          rx(p).sample(cycle, g(sig), g(sig + 3), g(sig + 1), g(sig + 2))
          if (p == Default) {
            val rst = g(4 * (1 - pl._2) + 3)
            if (rst != lastRst) { resetLow += ((cycle, rst)); lastRst = rst }
          }
        }
        c.clock.step()
        cycle += 1
        if (cycle % 20000 == 0)
          println(f"  cycle $cycle%7d: UART ${uart.length}%3d bytes, LCD bytes ${rx.map(_.got.length).mkString(" ")}")
      }

      while (rx(Default).got.length < want.length) {
        step()
        if (cycle > 600000) fail(s"time limit; UART: $uart; LCD bytes ${rx.map(_.got.length)}")
      }
      for (_ <- 0 until 2000) step()
      val secs = (System.nanoTime() - t0) / 1e9
      info(f"$cycle cycles in $secs%.0f s")

      val text = uart.toString
      info("UART: " + text.replace("\r\n", " | "))
      text should include("SHT40 temperature and humidity")

      rx(Default).got.map(g => (g._2, g._3)).take(want.length).toSeq shouldBe want
      for (p <- places.indices if p != Default) withClue(s"placement ${p + 1} (${places(p)._3}): ") { rx(p).got shouldBe empty }
      for (p <- places.indices) rx(p).cut shouldBe 0

      // RESET: low once, for >= 20 ms (20,000 cycles here), then high; sleep out >= 120 ms after, set-up >= 120 ms later
      resetLow.map(_._2).toSeq shouldBe Seq(false, true)
      val (tLow, tHigh) = (resetLow(0)._1, resetLow(1)._1)
      (tHigh - tLow) should be >= 19000L
      val tWake  = rx(Default).got(0)._1
      val tSetup = rx(Default).got(1)._1
      (tWake - tHigh) should be >= 110000L
      (tSetup - tWake) should be >= 110000L
      info(s"RESET low at $tLow, high at $tHigh; sleep out at $tWake; set-up from $tSetup; " +
        s"first screen from ${rx(Default).got(Wake.length + Setup.length)._1}")
    }
  }

  it should "read the SHT40 over the I2C pins and print T and RH (firmware built without LCD drawing)" in {
    val firmware = FpgaMap.readHex("firmware/freertos_nolcd.hex")
    val MtimeInc = 10                                             // 10 microseconds per clock cycle: a tick = 1,000 cycles
    test(new IceSugarSoC(firmware, Div, mtimeDiv = 1, mtimeInc = MtimeInc)).withAnnotations(TestUtil.waves) { c =>
      c.clock.setTimeout(0)
      c.io.uartRx.poke(true.B)
      var cycle = 0L
      val sensor = new Sht40Model(() => cycle * MtimeInc)
      val uart = new StringBuilder
      var rxBusy = false; var cnt = 0; var bit = 0; var shift = 0
      var txBits: List[Boolean] = Nil
      var rxPin = true
      var pins = (true, true)
      c.io.i2c.scl.poke(true.B); c.io.i2c.sda.poke(true.B)
      var minHigh, minLow = Long.MaxValue
      var lastEdge = -1L; var lastScl = true
      val t0 = System.nanoTime()
      def step(): Unit = {
        val tx = c.io.uartTx.peek().litToBoolean
        if (!rxBusy) { if (!tx) { rxBusy = true; cnt = Div + Div / 2 - 1; bit = 0; shift = 0 } }
        else if (cnt == 0) {
          if (bit < 8) { shift |= (if (tx) 1 << bit else 0); bit += 1; cnt = Div - 1 }
          else { tx shouldBe true; uart += shift.toChar; rxBusy = false }
        } else cnt -= 1
        val pin = txBits match { case b :: rest => txBits = rest; b; case Nil => true }
        if (pin != rxPin) { c.io.uartRx.poke(pin.B); rxPin = pin }
        // the I2C bus: what the FPGA drives, the sensor, the levels back into the FPGA's pins
        val mScl = !c.io.i2c.sclLow.peek().litToBoolean
        val mSda = !c.io.i2c.sdaLow.peek().litToBoolean
        sensor.update(mScl, mSda)
        val lv = sensor.level(mScl, mSda)
        if (lv != pins) { c.io.i2c.scl.poke(lv._1.B); c.io.i2c.sda.poke(lv._2.B); pins = lv }
        if (lv._1 != lastScl) {
          if (lastEdge >= 0) { if (lv._1) minLow = minLow min (cycle - lastEdge) else minHigh = minHigh min (cycle - lastEdge) }
          lastEdge = cycle; lastScl = lv._1
        }
        c.clock.step()
        cycle += 1
        if (cycle % 20000 == 0) println(f"  cycle $cycle%7d: UART ${uart.length}%3d bytes, sensor: ${sensor.log.mkString("; ")}")
      }
      def frame(ch: Char): List[Boolean] =
        (false :: (0 until 8).map(k => ((ch >> k) & 1) == 1).toList ::: List(true)).flatMap(b => List.fill(Div)(b))
      def until(limit: Long)(cond: => Boolean): Unit =
        while (!cond) { step(); if (cycle > limit) fail(s"time limit at cycle $cycle; UART so far:\n$uart; sensor: ${sensor.log}") }

      // reading #1 comes by itself at start-up (the "read" command is checked by tools/sht_check.py: with it this
      // test would take about 3 hours)
      until(400000)(uart.toString.contains("#1  ") && uart.toString.endsWith("\r\n> "))
      val secs = (System.nanoTime() - t0) / 1e9
      info(f"$cycle cycles in $secs%.0f s; SCL high >= $minHigh, low >= $minLow cycles; sensor: ${sensor.log.mkString("; ")}")
      val text = uart.toString
      info("UART: " + text.replace("\r\n", " | ").replace("\u001b", "ESC"))
      text should include("SHT40 temperature and humidity")
      text should include("#1  0:00:00  " + Sht40Model.report(23.45, 41.27) + "\r\n")
      Sht40Model.report(23.45, 41.27) shouldBe "T = 23.45 C  RH = 41.27 %"
      Sht40Model.report(-5.5, 101.0) shouldBe "T = -5.50 C  RH = 100.00 %"   // the model's negative / clipped case
      sensor.readings shouldBe 2                                      // the serial number, then T and RH
      sensor.refused shouldBe 0                                       // never asked before the measurement time
      sensor.log.filter(l => l.startsWith("unsupported") || l.startsWith("read without")) shouldBe empty
      sensor.log.filterNot(_.startsWith("sent")).map(_.split(" ").head).take(3) shouldBe Seq("soft", "serial", "measure")
      sensor.log.head should startWith("soft reset")
      // each SCL phase (high, low) lasts one I2C_HALF wait plus the code around it: this build has I2C_HALF = 25
      // (the board build 125 cycles = 5 us). Measured in the run: high >= 41, low >= 37 cycles.
      minHigh should be >= 25L
      minLow should be >= 25L
    }
  }
}
