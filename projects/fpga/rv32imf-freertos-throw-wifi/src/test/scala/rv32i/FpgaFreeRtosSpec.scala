package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

import scala.collection.mutable

/** The real FreeRTOS firmware (firmware/freertos.hex: the throw, on the terminal and the PMOD-LCD 0.96 inch) on the
  * whole FPGA system, cycle by cycle: the RV32IMF core with its FPU and its timer interrupt, the 32 KiB RAM preloaded with the image, the CLINT, the
  * UART and the LCD port. The test decodes `uartTx`, and plays the LCD at each of the four placements on P3 by
  * decoding the 16 LCD pins (CS, SCK, MOSI, DC and RESET of each placement).
  *
  * Treadle simulates this system at about 100 cycles per second, so only the start-up is run. A FreeRTOS tick is
  * 10,000 cycles here (mtime counts one per cycle; the board: 250,000). Checked: the banner; at placement 4 (the
  * default, where the module was found on the board), a hardware reset (RESET low for at least 20 ms = 20,000 cycles
  * here, then high), sleep out at least 120 ms later, then, at least 120 ms after that, the whole set-up sequence of
  * Muse Lab's demo for this panel, the landscape orientation, inversion on and display on, then the start of the
  * first screen (the title bar's window, with the panel's offsets, and its first pixels). Placements 1 to 3 receive
  * nothing, and no byte is cut short. About 70 minutes.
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
  // first screen: title bar 160 x 16 in navy (0x0010): window columns 1..160, rows 26..41 (the panel's offsets)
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
      text should include("the throw of an object")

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

  /** The earlier RV32IMF throw program's computation in Scala Float (binary32, round to nearest even), in the same
    * order of operations as firmware/main.c, and its printing (rounded half up to 2 decimals from the exact value). */
  object ThrowModel {
    val G: Float = 9.81f
    val DegH: Float = (math.Pi / 18000.0).toFloat
    val SinC: Seq[Float] = Seq(-1.0 / 6, 1.0 / 120, -1.0 / 5040, 1.0 / 362880).map(_.toFloat)
    val CosC: Seq[Float] = Seq(-1.0 / 2, 1.0 / 24, -1.0 / 720, 1.0 / 40320, -1.0 / 3628800).map(_.toFloat)
    def sinp(x: Float): Float = { val x2 = x * x; var p = SinC(3); for (c <- SinC.reverse.tail) p = p * x2 + c; (p * x2 + 1.0f) * x }
    def cosp(x: Float): Float = { val x2 = x * x; var p = CosC(4); for (c <- CosC.reverse.tail) p = p * x2 + c; p * x2 + 1.0f }
    def compute(v100: Int, a100: Int): (Float, Float, Float) = {
      val v = v100.toFloat / 100.0f
      val (s, c) =
        if (a100 <= 4500) { val x = a100.toFloat * DegH; (sinp(x), cosp(x)) }
        else { val x = (9000 - a100).toFloat * DegH; (cosp(x), sinp(x)) }
      val v2 = v * v; val sc = s * c; val vs = v * s
      (v2 * (sc + sc) / G, (vs + vs) / G, v2 * (s * s) / (G + G))
    }
    def fmt2(f: Float): String = new java.math.BigDecimal(f.toDouble).setScale(2, java.math.RoundingMode.HALF_UP).toPlainString
    def reply(v100: Int, a100: Int): String = {
      val (r, t, h) = compute(v100, a100)
      f"V = ${v100 / 100}.${v100 % 100}%02d m/s, A = ${a100 / 100}.${a100 % 100}%02d deg\r\n" +
        s"distance  R = ${fmt2(r)} m\r\ntime      T = ${fmt2(t)} s\r\nheight    H = ${fmt2(h)} m\r\n"
    }
  }

  it should "compute a throw with the FPU under the timer interrupt (firmware built without LCD drawing)" in {
    val firmware = FpgaMap.readHex("firmware/freertos_nolcd.hex")
    test(new IceSugarSoC(firmware, Div, mtimeDiv = 1, mtimeInc = 1)).withAnnotations(TestUtil.waves) { c =>
      c.clock.setTimeout(0)
      c.io.uartRx.poke(true.B)
      val uart = new StringBuilder
      var rxBusy = false; var cnt = 0; var bit = 0; var shift = 0
      var txBits: List[Boolean] = Nil
      var rxPin = true
      var cycle = 0L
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
        c.clock.step()
        cycle += 1
        if (cycle % 20000 == 0) println(f"  cycle $cycle%7d: UART ${uart.length}%3d bytes")
      }
      def frame(ch: Char): List[Boolean] =
        (false :: (0 until 8).map(k => ((ch >> k) & 1) == 1).toList ::: List(true)).flatMap(b => List.fill(Div)(b))
      def until(limit: Long)(cond: => Boolean): Unit =
        while (!cond) { step(); if (cycle > limit) fail(s"time limit at cycle $cycle; UART so far:\n$uart") }

      until(400000)(uart.toString.contains("\n> "))
      info(s"prompt after $cycle cycles")
      // one byte every 2,170 cycles: the board's byte time at 115200 baud and 25 MHz, the fastest a terminal can send
      // (the console must read each byte before the next one arrives; a task switch, with the 32 f registers saved
      // and restored, keeps it away from the receiver for about a thousand cycles)
      for (ch <- "20 45\r") { val t = cycle; txBits = frame(ch); until(400000)(cycle - t >= 2170) }
      until(600000)(uart.toString.split("\n> ", -1).length >= 3)
      val secs = (System.nanoTime() - t0) / 1e9
      info(f"$cycle cycles in $secs%.0f s")
      val text = uart.toString
      info("UART: " + text.replace("\r\n", " | "))
      val want = ThrowModel.reply(2000, 4500)
      text should include(want)
      want should include("distance  R = 40.77 m")                 // the earlier program's documented example
      text should include regex """\(computed in \d+\.\d{3} ms\)"""
    }
  }
}
