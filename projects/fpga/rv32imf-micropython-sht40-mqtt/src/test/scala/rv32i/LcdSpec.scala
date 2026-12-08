package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

import scala.collection.mutable

/** The SPI port of the TFT LCD: the transmitter (`SpiTx`), the placement multiplexer (`LcdPins`), and both inside the
  * whole system, driven by a program on the core. The pins are decoded by an SPI receiver written here, which plays
  * the LCD controller at each of the four placements on P3. */
class LcdSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {

  /** A write-only SPI receiver, mode 0: shifts MOSI in on each rising SCK edge while CS is low, MSB first; RS is
    * taken with the 8th bit. Records (byte, rs). Fails on a byte cut short by CS going high. */
  class SpiRx {
    val got = mutable.ArrayBuffer.empty[(Int, Boolean)]
    private var lastSck = false
    private var bits = 0
    private var v = 0
    var errors = 0
    def sample(cs: Boolean, sck: Boolean, mosi: Boolean, rs: Boolean): Unit = {
      if (cs) {                                    // not selected
        if (bits != 0) errors += 1
        bits = 0; v = 0
      } else if (sck && !lastSck) {
        v = (v << 1) | (if (mosi) 1 else 0)
        bits += 1
        if (bits == 8) { got += ((v, rs)); bits = 0; v = 0 }
      }
      lastSck = sck
    }
  }

  val places = Headers.placements
  val nPlace = places.length
  val nSpot  = Headers.lcdSpots.length

  /** The module's signals at placement `place` read from the pins: (cs, sck, mosi, dc, reset). Pins per spot: row A
    * q1..q4, row B q1..q4. Signal row (A for swap 0, B for swap 1): q1 CS, q2 MOSI, q3 DC, q4 SCK; the other row's
    * q4 is RESET. */
  def signals(pins: Seq[Seq[Boolean]], place: Int): (Boolean, Boolean, Boolean, Boolean, Boolean) = {
    val (spot, swap, _) = places(place)
    val g = pins(spot)
    val sig = 4 * swap
    val oth = 4 * (1 - swap)
    (g(sig), g(sig + 3), g(sig + 1), g(sig + 2), g(oth + 3))
  }

  "SpiTx" should "send bytes MSB first in SPI mode 0, back to back, never faster than 4 cycles per bit" in {
    test(new SpiTx(2)) { c =>
      val rnd = new scala.util.Random(7)
      val data = Seq.fill(60)((rnd.nextInt(256), rnd.nextBoolean()))
      val rx = new SpiRx
      var queue = data.toList
      var cycle = 0
      var lastSck = false
      var lastEdge = -100
      var minPeriod = Int.MaxValue
      var highRun, lowRun = 0
      var minHigh, minLow = Int.MaxValue
      var firstEdge, lastEdgeAt = -1
      while (rx.got.length < data.length && cycle < 10000) {
        queue match {
          case (b, rs) :: rest if c.io.ready.peek().litToBoolean =>
            c.io.wvalid.poke(true.B); c.io.wdata.poke(((if (rs) 0x100 else 0) | b).U); queue = rest
          case _ => c.io.wvalid.poke(false.B)
        }
        val sck = c.io.sck.peek().litToBoolean
        rx.sample(cs = false, sck, c.io.mosi.peek().litToBoolean, c.io.dc.peek().litToBoolean)
        if (sck && !lastSck) {
          if (lastEdge >= 0) minPeriod = math.min(minPeriod, cycle - lastEdge)
          if (firstEdge < 0) firstEdge = cycle
          lastEdge = cycle; lastEdgeAt = cycle
        }
        if (sck) { highRun += 1; if (lowRun > 0 && firstEdge >= 0) minLow = math.min(minLow, lowRun); lowRun = 0 }
        else { lowRun += 1; if (highRun > 0) minHigh = math.min(minHigh, highRun); highRun = 0 }
        lastSck = sck
        c.clock.step(); cycle += 1
      }
      rx.got.toSeq shouldBe data
      minPeriod should be >= 4
      minHigh should be >= 2
      minLow should be >= 2
      val bitsSent = 8 * data.length
      val perByte = (lastEdgeAt - firstEdge).toDouble / (bitsSent - 1) * 8
      perByte should be <= 33.0                            // back to back: 32 cycles per byte (+1 between bytes)
      info(f"${data.length} bytes, ${perByte}%.2f cycles per byte, shortest SCK period $minPeriod cycles")
      c.io.wvalid.poke(false.B)
      c.clock.step(40)
      c.io.idle.peek().litToBoolean shouldBe true
      c.io.sck.peek().litToBoolean shouldBe false
    }
  }

  "LcdPins" should "route the signals and RESET to the selected placement and keep the other spot inactive" in {
    test(new LcdPins) { c =>
      for (place <- 0 until nPlace; csOn <- Seq(false, true); rstOn <- Seq(false, true); sck <- Seq(false, true);
           mosi <- Seq(false, true); dc <- Seq(false, true)) {
        c.io.place.poke(place.U); c.io.csOn.poke(csOn.B); c.io.rstOn.poke(rstOn.B)
        c.io.sck.poke(sck.B); c.io.mosi.poke(mosi.B); c.io.dc.poke(dc.B)
        c.clock.step()                                     // outputs are registered
        val pins = (0 until nSpot).map(g => (0 until 8).map(k => c.io.grp(g)(k).peek().litToBoolean))
        val (cs, s, m, d, rst) = signals(pins, place)
        withClue(s"placement ${place + 1}, csOn $csOn, rstOn $rstOn: ") {
          cs shouldBe !csOn; s shouldBe sck; m shouldBe mosi; d shouldBe dc; rst shouldBe !rstOn
        }
        // the twin placement (same spot, other row): its CS is HIGH (inactive); its RESET is our SCK (unavoidable)
        val twin = places.indexWhere(p => p._1 == places(place)._1 && p._2 != places(place)._2)
        signals(pins, twin)._1 shouldBe true
        // the other spot: CS and RESET HIGH on both rows, the rest LOW
        for (g <- 0 until nSpot if g != places(place)._1) {
          pins(g) shouldBe Seq(true, false, false, true, true, false, false, true)
        }
      }
    }
  }

  "The system" should "send a program's LCD bytes to exactly the placement it selects" in {
    val io = 1                                            // x1 = 0x10000000
    val a = new Asm()
    a.lui(io, 0x10000)
    val bytes = (0 until nPlace).map(p => Seq(0x02a, 0x100 | (0x12 + p), 0x134, 0x055 + p))
    for (p <- 0 until nPlace) {
      a.addi(2, 0, (p << 2) | 1); a.sw(2, 0x14, io)      // select placement p
      for ((b, k) <- bytes(p).zipWithIndex) {
        a.label(s"w$p$k"); a.lw(3, 0x18, io); a.andi(3, 3, 1); a.beq(3, 0, s"w$p$k")
        a.addi(4, 0, b); a.sw(4, 0x10, io)
      }
      a.label(s"i$p"); a.lw(3, 0x18, io); a.andi(3, 3, 2); a.beq(3, 0, s"i$p")
      a.addi(2, 0, p << 2); a.sw(2, 0x14, io)            // release CS
    }
    a.label("end"); a.jal(0, "end")

    test(new IceSugarSoC(a.words, uartDivisor = 8, mtimeDiv = 1, mtimeInc = 1)) { c =>
      c.clock.setTimeout(0)
      c.io.uartRx.poke(true.B)
      val rx = Seq.fill(nPlace)(new SpiRx)
      for (_ <- 0 until 400 * nPlace) {
        val pins = (0 until nSpot).map(g => (0 until 8).map(k => c.io.lcd(g)(k).peek().litToBoolean))
        for (p <- 0 until nPlace) { val (cs, s, m, d, _) = signals(pins, p); rx(p).sample(cs, s, m, d) }
        c.clock.step()
      }
      for (p <- 0 until nPlace) {
        withClue(s"placement ${p + 1} (${places(p)._3}): ") {
          rx(p).got.toSeq shouldBe bytes(p).map(b => (b & 0xff, (b & 0x100) != 0))
          rx(p).errors shouldBe 0
        }
      }
      info("each placement received its own 4 bytes and nothing else")
    }
  }
}
