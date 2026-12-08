package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

/** The TMDS encoder against a reference written from the DVI 1.0 specification (figure 3-5), on random pixels and
  * blanking; every 10-bit word is decoded back (as a monitor does) and the running disparity must stay bounded. */
class HdmiSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {

  /** The specification's encoder, step by step. */
  class RefEncoder {
    var cnt = 0
    def encode(d: Int, de: Boolean, c: Int): Int = {
      if (!de) {
        cnt = 0
        return Seq(0x354, 0x0ab, 0x154, 0x2ab)(c)
      }
      val n1d = Integer.bitCount(d)
      val xnor = n1d > 4 || (n1d == 4 && (d & 1) == 0)
      var qm = d & 1
      for (i <- 1 until 8) {
        val prev = (qm >> (i - 1)) & 1
        val b = (d >> i) & 1
        val bit = if (xnor) 1 - (prev ^ b) else prev ^ b
        qm |= bit << i
      }
      if (!xnor) qm |= 0x100
      val q8 = (qm >> 8) & 1
      val n1 = Integer.bitCount(qm & 0xff)
      val n0 = 8 - n1
      val q = qm & 0xff
      if (cnt == 0 || n1 == n0) {
        val out = ((1 - q8) << 9) | (q8 << 8) | (if (q8 == 1) q else (~q & 0xff))
        cnt += (if (q8 == 0) n0 - n1 else n1 - n0)
        out
      } else if ((cnt > 0 && n1 > n0) || (cnt < 0 && n0 > n1)) {
        cnt += 2 * q8 + (n0 - n1)
        (1 << 9) | (q8 << 8) | (~q & 0xff)
      } else {
        cnt += -2 * (1 - q8) + (n1 - n0)
        (q8 << 8) | q
      }
    }
  }

  /** What a monitor does with a 10-bit word: (de, data or control). */
  def decode(w: Int): (Boolean, Int) = w match {
    case 0x354 => (false, 0)
    case 0x0ab => (false, 1)
    case 0x154 => (false, 2)
    case 0x2ab => (false, 3)
    case _ =>
      val inv = ((w >> 9) & 1) == 1
      val d0 = if (inv) ~w & 0xff else w & 0xff
      val xor = ((w >> 8) & 1) == 1
      var d = d0 & 1
      for (i <- 1 until 8) {
        val b = ((d0 >> i) ^ (d0 >> (i - 1))) & 1
        d |= (if (xor) b else 1 - b) << i
      }
      (true, d)
  }

  "TmdsEncoder" should "match the DVI specification and decode back" in {
    test(new TmdsEncoder) { dut =>
      val rnd = new scala.util.Random(5)
      val ref = new RefEncoder
      val sent = scala.collection.mutable.Queue.empty[(Int, Boolean, Int)]
      var maxDisp = 0
      var checked = 0
      var disparity = 0
      for (cycle <- 0 until 20000) {
        // lines of pixels with blanking between them; pixels: random, runs, extremes
        val de = (cycle % 200) < 160
        val d = rnd.nextInt(6) match {
          case 0 => 0; case 1 => 255; case 2 => 0x55; case 3 => cycle & 0xff; case _ => rnd.nextInt(256)
        }
        val c = rnd.nextInt(4)
        dut.io.data.poke(d.U); dut.io.de.poke(de.B); dut.io.c.poke(c.U)
        sent.enqueue((d, de, c))
        if (sent.length > TmdsEncoder.Latency) {
          val (d2, de2, c2) = sent.dequeue()
          val want = ref.encode(d2, de2, c2)
          val got = dut.io.out.peek().litValue.toInt
          withClue(f"cycle $cycle: data $d2%02x de $de2 c $c2: ") { got shouldBe want }
          decode(got) shouldBe (if (de2) (true, d2) else (false, c2))
          if (de2) {
            disparity += 2 * Integer.bitCount(got) - 10
            maxDisp = maxDisp max disparity.abs
          } else disparity = 0
          checked += 1
        }
        dut.clock.step()
      }
      println(s"TMDS: $checked words as the specification, all decoded back; largest running disparity $maxDisp")
      maxDisp should be <= 20
    }
  }

  /** The serializer in the bit clock domain, the pixel clock being every 5th cycle (the words and the toggle change
    * just after it, as from the pixel clock's registers): the bit stream of each lane, cut every 10 bits at the
    * place where the clock lane rises (as a receiver's clock recovery does), must give the words in order, the
    * same for every lane. Started at different phases of the pixel clock against the serializer's reset. */
  "TmdsSerializer" should "send each pixel's words, 10 bits a pixel, aligned with the clock lane" in {
    for (start <- 0 until 5) {
      test(new TmdsSerializer(withOddr = false)) { dut =>
        val rnd = new scala.util.Random(start)
        val sent = scala.collection.mutable.ArrayBuffer.empty[Seq[Int]]
        val streams = Array.fill(4)(scala.collection.mutable.ArrayBuffer.empty[Int])
        var toggle = false
        var words = Seq(0, 0, 0)
        for (cycle <- 0 until 5 * 400) {
          if ((cycle + start) % 5 == 0) {           // a pixel clock edge: new words, the toggle inverted
            words = Seq.fill(3)(rnd.nextInt(1024))
            sent += words
            toggle = !toggle
          }
          for (k <- 0 until 3) dut.io.words(k).poke(words(k).U)
          dut.io.pixToggle.poke(toggle.B)
          dut.clock.step()
          val b = dut.io.bits.get
          for (k <- 0 until 4) { val v = b(k).peek().litValue.toInt; streams(k) += (v & 1); streams(k) += (v >> 1) }
        }
        // the clock lane: 5 ones, then 5 zeros: a word starts where it goes from 0 to 1
        val clk = streams(3)
        val first = (200 until clk.length).find(i => clk(i) == 1 && clk(i - 1) == 0).get
        def word(k: Int, at: Int) = (0 until 10).map(j => streams(k)(at + j) << j).sum
        val got = (first until clk.length - 10 by 10).map(at => (0 until 3).map(word(_, at)))
        for (p <- got.indices) (0 until 10).map(j => clk(first + 10 * p + j)) shouldBe Seq(1, 1, 1, 1, 1, 0, 0, 0, 0, 0)
        val at = sent.indexOfSlice(got.take(20))
        withClue(s"start $start: the received words are not the sent ones in order: ") { at should be >= 0 }
        sent.slice(at, at + got.length) shouldBe got
        println(s"serializer, pixel clock at phase $start: ${got.length} pixels received in order, " +
          s"${sent.length - at - got.length} still in the pipeline at the end")
      }
    }
  }
}
