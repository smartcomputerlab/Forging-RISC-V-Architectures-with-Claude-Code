package rv32i

import chisel3._
import chiseltest._
import org.scalatest.flatspec.AnyFlatSpec
import org.scalatest.matchers.should.Matchers

/** The SDRAM controller with an instruction cache and a write-through data cache (16 lines each here, so that misses
  * and conflicts are frequent) behind the arbiter. */
class CacheTestTop(lines: Int, initCycles: Int) extends Module {
  val io = IO(new Bundle {
    val i    = new CachePort
    val d    = new CachePort
    val pins = new SdramPins
    val init = Output(Bool())
  })
  val ctrl = Module(new SdramCtrl(initCycles))
  val arb  = Module(new SdramArbiter)
  val ic   = Module(new LineCache(lines, writable = false))
  val dc   = Module(new LineCache(lines, writable = true))
  arb.io.out <> ctrl.io.req
  ic.io.mem <> arb.io.i
  dc.io.mem <> arb.io.d
  for ((p, c) <- Seq((io.i, ic), (io.d, dc))) {
    c.io.en := p.en; c.io.addr := p.addr; c.io.nextAddr := p.nextAddr
    c.io.write := p.write; c.io.wdata := p.wdata; c.io.wstrb := p.wstrb
    p.ready := c.io.ready; p.rdata := c.io.rdata
  }
  io.pins <> ctrl.io.pins
  io.init := ctrl.io.ready
}

class CachePort extends Bundle {
  val en = Input(Bool()); val addr = Input(UInt(25.W)); val nextAddr = Input(UInt(25.W))
  val write = Input(Bool()); val wdata = Input(UInt(32.W)); val wstrb = Input(UInt(4.W))
  val ready = Output(Bool()); val rdata = Output(UInt(32.W))
}

/** Random loads and stores (all byte-enable patterns) on the data cache and random fetches on the instruction cache,
  * both at once, against the SDRAM model (which checks the command timing) and a reference memory. Addresses come
  * from a few small areas in different rows and banks, so lines are evicted and refilled all the time. */
class SdramSpec extends AnyFlatSpec with ChiselScalatestTester with Matchers {
  "The SDRAM controller and the caches" should "keep every word right and respect the SDRAM timing" in {
    val Init = 20
    test(new CacheTestTop(16, Init)) { c =>
      c.clock.setTimeout(0)
      val model = new SdramModel(Init)
      val rnd = new scala.util.Random(11)
      val ref = scala.collection.mutable.HashMap.empty[Long, Long]     // word address -> value
      // preload: the instruction area (never written) and the data areas, through the model's memory
      def preload(addr: Long, w: Long): Unit = {
        ref(addr) = w
        for ((h, off) <- Seq((w & 0xffff, 0), (w >> 16, 2))) {
          val a = addr + off
          model.mem(((a >> 10) & 3) << 22 | ((a >> 12) & 0x1fff) << 9 | ((a >> 1) & 0x1ff)) = h.toInt
        }
      }
      val dAreas = Seq(0x000000L, 0x001400L, 0x0a3800L, 0x1ffe000L)     // different rows / banks; same cache index
      val iArea  = 0x0400000L
      for (b <- dAreas; o <- 0 until 512 by 4) preload(b + o, rnd.nextLong() & 0xffffffffL)
      for (o <- 0 until 1024 by 4) preload(iArea + o, rnd.nextLong() & 0xffffffffL)
      def dAddr(): Long = dAreas(rnd.nextInt(dAreas.length)) + 4 * rnd.nextInt(128)
      def iAddr(): Long = iArea + 4 * rnd.nextInt(256)

      case class Op(addr: Long, store: Boolean, data: Long, strb: Int)
      def newD(): Op = if (rnd.nextInt(3) == 0) Op(dAddr(), true, rnd.nextLong() & 0xffffffffL, 1 + rnd.nextInt(15))
                       else Op(dAddr(), false, 0, 0)
      var dOp = newD(); var iOp = iAddr()
      var dIdle = 0; var iIdle = 0
      var dDone = 0; var iDone = 0; var dHitsInARow = 0; var iJumps = 0
      var cyc = 0L
      var loads = 0; var stores = 0
      while ((dDone < 3000 || iDone < 3000) && cyc < 400000) {
        // the SDRAM
        val p = c.io.pins
        val drv = model.cycle(p.csN.peek().litToBoolean, p.rasN.peek().litToBoolean, p.casN.peek().litToBoolean,
          p.weN.peek().litToBoolean, p.a.peek().litValue.toInt, p.ba.peek().litValue.toInt, p.dqm.peek().litValue.toInt,
          p.dqOut.peek().litValue.toInt, p.dqOe.peek().litToBoolean)
        p.dqIn.poke(drv.getOrElse(rnd.nextInt(65536)).U)              // garbage when nobody drives
        // data side
        val dEn = dIdle == 0
        c.io.d.en.poke(dEn.B); c.io.d.addr.poke(dOp.addr.U); c.io.d.write.poke(dOp.store.B)
        c.io.d.wdata.poke(dOp.data.U); c.io.d.wstrb.poke(dOp.strb.U)
        var dNext = dOp.addr
        if (dEn && c.io.d.ready.peek().litToBoolean) {
          if (dOp.store) {
            val old = ref(dOp.addr)
            var w = old
            for (b <- 0 until 4 if ((dOp.strb >> b) & 1) == 1) w = (w & ~(0xffL << (8 * b))) | (dOp.data & (0xffL << (8 * b)))
            ref(dOp.addr) = w & 0xffffffffL; stores += 1
          } else {
            val got = c.io.d.rdata.peek().litValue.toLong
            withClue(f"cycle $cyc: load 0x${dOp.addr}%07x: ") { got shouldBe ref(dOp.addr) }
            loads += 1
          }
          dDone += 1
          dOp = newD(); dNext = dOp.addr
          dIdle = if (rnd.nextInt(4) == 0) rnd.nextInt(3) else 0
        } else if (!dEn) { dIdle -= 1 }
        c.io.d.nextAddr.poke(dNext.U)
        // instruction side
        val iEn = iIdle == 0
        c.io.i.en.poke(iEn.B); c.io.i.addr.poke(iOp.U); c.io.i.write.poke(false.B)
        c.io.i.wdata.poke(0.U); c.io.i.wstrb.poke(0.U)
        var iNext = iOp
        if (iEn && c.io.i.ready.peek().litToBoolean) {
          withClue(f"cycle $cyc: fetch 0x$iOp%07x: ") { c.io.i.rdata.peek().litValue.toLong shouldBe ref(iOp) }
          iDone += 1
          iOp = if (rnd.nextInt(4) == 0) iAddr() else iArea + ((iOp - iArea + 4) % 1024)   // mostly sequential
          iNext = iOp
          iIdle = if (rnd.nextInt(8) == 0) 1 else 0
        } else if (!iEn) { iIdle -= 1 }
        else if (rnd.nextInt(12) == 0) {
          // a jump while waiting (the core follows a branch during a miss): the fetch moves to another address and
          // the refill in progress must still fill the line it was started for
          iOp = iAddr(); iNext = iOp; iJumps += 1
        }
        c.io.i.nextAddr.poke(iNext.U)
        c.clock.step(); cyc += 1
        if (cyc % 20000 == 0) println(s"  cycle $cyc: $dDone data ops, $iDone fetches, SDRAM errors so far ${model.errors.length}")
      }
      info(s"$cyc cycles: $loads loads, $stores stores, $iDone fetches ($iJumps jumps while waiting); SDRAM: ${model.reads} line reads, " +
        s"${model.writes} halfword writes, ${model.refreshes} refreshes, longest refresh gap ${model.maxRefreshGap} cycles")
      model.errors shouldBe empty
      dDone should be >= 3000
      iDone should be >= 3000
      // and the SDRAM holds every stored word
      for ((a, w) <- ref) withClue(f"SDRAM word 0x$a%07x: ") { model.word(a) shouldBe w }
    }
  }
}
