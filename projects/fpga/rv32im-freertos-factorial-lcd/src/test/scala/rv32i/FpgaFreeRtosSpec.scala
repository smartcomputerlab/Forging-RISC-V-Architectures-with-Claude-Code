package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

import scala.collection.mutable

/** The real FreeRTOS firmware (firmware/freertos.hex: factorial on the TFT LCD) on the whole FPGA system, cycle by
  * cycle: the RV32IM core with its timer interrupt, the 32 KiB RAM preloaded with the image, the CLINT, the UART and
  * the LCD's SPI port. The test decodes `uartTx`, and plays the LCD controller at each of the 17 placements
  * by decoding the 53 LCD pins.
  *
  * Treadle simulates this system at about 100 cycles per second, so only the start-up is run: one full LCD screen
  * is 153,600 bytes, 5 million cycles per placement. A FreeRTOS tick is 10,000 cycles here (mtime counts one per
  * cycle; the board: 250,000). Checked: the banner; at each of the 17 placements, in turn, the software reset, then
  * (after the 150 ms wait) sleep out, then the whole set-up sequence and the orientation; then placement 1 receives
  * the start of the welcome screen (the title bar's window and its first pixels). No placement receives anything
  * else, and no byte is cut short. About 90 minutes.
  */
class FpgaFreeRtosSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {
  private val Div = 8                   // UART: clock cycles per bit

  /** The ILI9341 start-up as the LCD must receive it: (byte, rs). Written here from the controller's set-up
    * sequence for these modules, not read from the firmware. */
  private def cmd(c: Int, d: Int*): Seq[(Int, Boolean)] = (c, false) +: d.map(x => (x, true))
  private val Reset = cmd(0x01)
  private val Wake  = cmd(0x11)
  private val Setup =
    cmd(0xef, 0x03, 0x80, 0x02) ++ cmd(0xcf, 0x00, 0xc1, 0x30) ++ cmd(0xed, 0x64, 0x03, 0x12, 0x81) ++
    cmd(0xe8, 0x85, 0x00, 0x78) ++ cmd(0xcb, 0x39, 0x2c, 0x00, 0x34, 0x02) ++ cmd(0xf7, 0x20) ++
    cmd(0xea, 0x00, 0x00) ++ cmd(0xc0, 0x23) ++ cmd(0xc1, 0x10) ++ cmd(0xc5, 0x3e, 0x28) ++ cmd(0xc7, 0x86) ++
    cmd(0x37, 0x00) ++ cmd(0x3a, 0x55) ++ cmd(0xb1, 0x00, 0x18) ++ cmd(0xb6, 0x08, 0x82, 0x27) ++ cmd(0xf2, 0x00) ++
    cmd(0x26, 0x01) ++
    cmd(0xe0, 0x0f, 0x31, 0x2b, 0x0c, 0x0e, 0x08, 0x4e, 0xf1, 0x37, 0x07, 0x10, 0x03, 0x0e, 0x09, 0x00) ++
    cmd(0xe1, 0x00, 0x0e, 0x14, 0x03, 0x11, 0x07, 0x31, 0xc1, 0x48, 0x08, 0x0f, 0x0c, 0x31, 0x36, 0x0f) ++
    cmd(0x13) ++ cmd(0x29) ++ cmd(0x36, 0x28)                        // normal mode, display on, landscape
  // welcome screen: title bar 320 x 36 in navy (0x0010): window (0, 0)-(319, 35), memory write, pixels
  private val TitleStart = cmd(0x2a, 0x00, 0x00, 0x01, 0x3f) ++ cmd(0x2b, 0x00, 0x00, 0x00, 0x23) ++ cmd(0x2c) ++
    Seq.fill(8)(Seq((0x00, true), (0x10, true))).flatten

  /** SPI receiver, mode 0 (see LcdSpec). Records (cycle, byte, rs). */
  class SpiRx {
    val got = mutable.ArrayBuffer.empty[(Long, Int, Boolean)]
    private var lastSck = false
    private var bits = 0
    private var v = 0
    var cut = 0
    def sample(cycle: Long, cs: Boolean, sck: Boolean, mosi: Boolean, rs: Boolean): Unit = {
      if (cs) { if (bits != 0) cut += 1; bits = 0; v = 0 }
      else if (sck && !lastSck) {
        v = (v << 1) | (if (mosi) 1 else 0); bits += 1
        if (bits == 8) { got += ((cycle, v, rs)); bits = 0; v = 0 }
      }
      lastSck = sck
    }
  }

  "FreeRTOS" should "print the banner and start the LCD at each of the 17 placements in turn" in {
    val firmware = FpgaMap.readHex("firmware/freertos.hex")
    test(new IceSugarSoC(firmware, Div, mtimeDiv = 1, mtimeInc = 1)).withAnnotations(TestUtil.waves) { c =>
      c.clock.setTimeout(0)
      c.io.uartRx.poke(true.B)
      val uart = new StringBuilder
      var rxBusy = false; var cnt = 0; var bit = 0; var shift = 0
      val places = Headers.placements
      val rx = Seq.fill(places.length)(new SpiRx)
      var cycle = 0L
      val wantFirst = Reset ++ Wake ++ Setup
      val t0 = System.nanoTime()

      def step(): Unit = {
        val tx = c.io.uartTx.peek().litToBoolean
        if (!rxBusy) { if (!tx) { rxBusy = true; cnt = Div + Div / 2 - 1; bit = 0; shift = 0 } }
        else if (cnt == 0) {
          if (bit < 8) { shift |= (if (tx) 1 << bit else 0); bit += 1; cnt = Div - 1 }
          else { tx shouldBe true; uart += shift.toChar; rxBusy = false }
        } else cnt -= 1
        val pins = Headers.spots.indices.map(g => (0 until 6).map(k => c.io.lcd(g)(k).peek().litToBoolean))
        for ((pl, p) <- places.zipWithIndex) {
          val g = pins(pl._1)
          if (pl._2 == 0) rx(p).sample(cycle, g(0), g(2), g(1), g(4))
          else rx(p).sample(cycle, g(3), g(5), g(4), g(1))
        }
        c.clock.step()
        cycle += 1
        if (cycle % 20000 == 0)
          println(f"  cycle $cycle%7d: UART ${uart.length}%3d bytes, LCD bytes ${rx.map(_.got.length).mkString(" ")}")
      }

      // run until placement 1 (index 0) has its start-up and the start of the welcome screen
      val need = wantFirst.length + TitleStart.length
      while (rx(0).got.length < need) {
        step()
        if (cycle > 600000) fail(s"time limit; UART: $uart; LCD bytes ${rx.map(_.got.length)}")
      }
      for (_ <- 0 until 2000) step()
      val secs = (System.nanoTime() - t0) / 1e9
      info(f"$cycle cycles in $secs%.0f s")

      val text = uart.toString
      info("UART: " + text.replace("\r\n", " | "))
      text should include("factorial on the TFT LCD")

      // placement 1: reset, wake, set-up, start of the title bar
      rx(0).got.map(g => (g._2, g._3)).take(need).toSeq shouldBe (wantFirst ++ TitleStart)
      // placements 2 to 17: reset, wake, set-up, nothing else yet (placement 1 is still drawing)
      for (p <- 1 until places.length) withClue(s"placement ${p + 1} (${places(p)._3}): ") {
        rx(p).got.map(g => (g._2, g._3)).toSeq shouldBe wantFirst
      }
      for (p <- places.indices) rx(p).cut shouldBe 0

      // order and timing: each step goes to the four placements in turn; sleep out comes >= 150 ms (15 ticks =
      // 150,000 cycles here) after the reset, the set-up >= 150 ms after sleep out
      val tReset = rx.map(_.got(0)._1)
      val tWake  = rx.map(_.got(1)._1)
      val tSetup = rx.map(_.got(2)._1)
      tReset shouldBe tReset.sorted
      tWake shouldBe tWake.sorted
      tSetup shouldBe tSetup.sorted
      tReset.max should be < tWake.min
      tWake.max should be < tSetup.min
      (tWake.min - tReset.max) should be >= 140000L
      (tSetup.min - tWake.max) should be >= 140000L
      info(s"reset at ${tReset.mkString(", ")}; sleep out at ${tWake.mkString(", ")}; set-up from ${tSetup.mkString(", ")}")
      val tTitle = rx(0).got(wantFirst.length)._1
      info(s"welcome screen starts at cycle $tTitle; ${Setup.length} set-up bytes per placement")
    }
  }
}
