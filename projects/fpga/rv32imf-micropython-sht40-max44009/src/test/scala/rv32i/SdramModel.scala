package rv32i

import scala.collection.mutable

/** A model of the IS42S16160B SDR SDRAM (4 banks x 8192 rows x 512 columns x 16 bits) at the pins, cycle by cycle,
  * for the tests. `cycle(...)` is called once per system clock cycle with the controller's (registered) outputs of
  * that cycle; the SDRAM samples them in the middle of the cycle (its clock is the system clock inverted). It returns
  * what the SDRAM drives on DQ in that cycle (None: high impedance), which the test pokes into dqIn: the controller's
  * input register takes it at the end of the cycle.
  *
  * Read timing (CAS latency 2, datasheet: the data is driven after the first clock edge following the READ and
  * sampled at the second): a READ sampled in the middle of cycle k puts halfword i on DQ from the SDRAM edge in the
  * middle of cycle k + 1 + i (plus tAC) to the next one (plus tOH), i.e. the value the input register captures at
  * the end of cycle k + 1 + i. (A first version of this model said k + 2 + i, one cycle late: the controller
  * built on that read every halfword one place late on the board.)
  *
  * Checked (datasheet, -7 grade, at 40 ns per cycle): only NOP (or nothing selected) during the first `initCycles`;
  * PRECHARGE ALL and at least 2 AUTO REFRESH before LOAD MODE REGISTER; mode register = `expectMode`; a refresh at
  * least every 7.8 us (195 cycles) after initialisation; ACTIVE only on an idle bank, at least tRP (1 cycle) after its
  * precharge finished; READ / WRITE only on an open bank, at least tRCD (1 cycle) after ACTIVE; tRAS (2 cycles)
  * before a precharge; write recovery tWR (2 cycles) before an auto-precharge; tRFC (2 cycles) after REFRESH before
  * another command; REFRESH only with every bank idle; no command other than NOP while a refresh runs; the
  * controller never drives DQ while the SDRAM does.
  */
class SdramModel(initCycles: Int, expectMode: Int = 0x223) {
  val errors = mutable.ArrayBuffer.empty[String]
  private def err(k: Long, s: String): Unit = if (errors.length < 20) errors += s"cycle $k: $s"
  val mem = mutable.HashMap.empty[Long, Int]        // halfword address (bank, row, col) -> value
  private def key(bank: Int, row: Int, col: Int): Long = (bank.toLong << 22) | (row.toLong << 9) | col

  private var k = -1L
  private var mode = -1
  private var prechargedAll = false
  private var initRefreshes = 0
  private var lastRefresh = -1L
  private var refreshBusyUntil = -1L
  val openRow   = Array.fill(4)(-1)
  val activeAt  = Array.fill(4)(-1000L)
  val idleAt    = Array.fill(4)(-1000L)              // cycle from which the bank is idle (precharge done)
  private val apAt = Array.fill(4)(-1L)               // auto-precharge pending: the cycle it completes
  private val drive = mutable.HashMap.empty[Long, Int] // cycle -> halfword the SDRAM drives then
  var reads = 0; var writes = 0; var refreshes = 0; var maxRefreshGap = 0L

  def cycle(csN: Boolean, rasN: Boolean, casN: Boolean, weN: Boolean, a: Int, ba: Int, dqm: Int,
            dqOut: Int, dqOe: Boolean): Option[Int] = {
    k += 1
    for (b <- 0 until 4 if apAt(b) >= 0 && k >= apAt(b)) { openRow(b) = -1; idleAt(b) = apAt(b) + 1; apAt(b) = -1 }
    val out = drive.remove(k)
    if (out.isDefined && dqOe) err(k, "bus conflict: the controller drives DQ while the SDRAM does")
    val cmd = if (csN) "NOP" else (rasN, casN, weN) match {
      case (true, true, true)    => "NOP"
      case (false, true, true)   => "ACTIVE"
      case (true, false, true)   => "READ"
      case (true, false, false)  => "WRITE"
      case (false, true, false)  => "PRECHARGE"
      case (false, false, true)  => "REFRESH"
      case (false, false, false) => "MODE"
      case _                     => "BURST_TERMINATE"
    }
    if (k < initCycles && cmd != "NOP") err(k, s"$cmd during the power-up wait")
    if (cmd != "NOP" && k <= refreshBusyUntil) err(k, s"$cmd during tRFC")
    if (mode >= 0 && lastRefresh >= 0) {
      val gap = k - lastRefresh
      maxRefreshGap = maxRefreshGap max gap
      if (gap > 195) { err(k, s"no refresh for $gap cycles"); lastRefresh = k }
    }
    val col = a & 0x1ff
    val ap  = (a & 0x400) != 0
    cmd match {
      case "NOP" =>
      case "PRECHARGE" =>
        val banks = if (ap) 0 until 4 else Seq(ba)
        for (b <- banks) {
          if (openRow(b) >= 0 && k - activeAt(b) < 2) err(k, s"tRAS: precharge of bank $b too early")
          openRow(b) = -1; idleAt(b) = k + 1
        }
        if (ap && mode < 0) prechargedAll = true
      case "REFRESH" =>
        if (openRow.exists(_ >= 0) || idleAt.exists(_ > k)) err(k, "REFRESH with a bank not idle")
        refreshBusyUntil = k + 1                         // tRFC 70 ns: 2 cycles
        if (mode < 0) { if (!prechargedAll) err(k, "REFRESH before PRECHARGE ALL"); initRefreshes += 1 }
        else refreshes += 1
        lastRefresh = k
      case "MODE" =>
        if (!prechargedAll || initRefreshes < 2) err(k, "LOAD MODE before PRECHARGE ALL and 2 refreshes")
        if (a != expectMode || ba != 0) err(k, f"mode register 0x$a%03x (bank $ba), expected 0x$expectMode%03x")
        mode = a
        lastRefresh = k
      case "ACTIVE" =>
        if (mode < 0) err(k, "ACTIVE before the mode register is set")
        if (openRow(ba) >= 0) err(k, s"ACTIVE on bank $ba with row ${openRow(ba)} open")
        if (k < idleAt(ba)) err(k, s"tRP: ACTIVE on bank $ba too soon after its precharge")
        openRow(ba) = a; activeAt(ba) = k
      case "READ" =>
        if (openRow(ba) < 0) err(k, s"READ on closed bank $ba")
        else if (k - activeAt(ba) < 1) err(k, "tRCD")
        else {
          reads += 1
          val row = openRow(ba)
          val start = col & ~7
          for (i <- 0 until 8) drive(k + 1 + i) = mem.getOrElse(key(ba, row, start + ((col + i) & 7)), 0)
          if (ap) apAt(ba) = k + 8                       // precharge after the burst (tRP before the next ACTIVE)
        }
      case "WRITE" =>
        if (!dqOe) err(k, "WRITE without data on DQ")
        if (openRow(ba) < 0) err(k, s"WRITE on closed bank $ba")
        else if (k - activeAt(ba) < 1) err(k, "tRCD")
        else {
          writes += 1
          val kk = key(ba, openRow(ba), col)
          val old = mem.getOrElse(kk, 0)
          val lo = if ((dqm & 1) != 0) old & 0xff else dqOut & 0xff
          val hi = if ((dqm & 2) != 0) old & 0xff00 else dqOut & 0xff00
          mem(kk) = hi | lo
          if (ap) apAt(ba) = k + 2                       // tWR 2 clocks, then the precharge
        }
      case other => err(k, s"unexpected command $other")
    }
    out
  }

  /** the 32-bit word at a byte address (as the controller maps it) */
  def word(addr: Long): Long = {
    def hw(a: Long): Long = mem.getOrElse(key(((a >> 10) & 3).toInt, ((a >> 12) & 0x1fff).toInt, ((a >> 1) & 0x1ff).toInt), 0).toLong
    hw(addr) | (hw(addr + 2) << 16)
  }
}
