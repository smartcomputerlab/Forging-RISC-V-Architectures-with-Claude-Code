package rv32i

import scala.collection.mutable

/** The SHT21 sensor on the I2C bus, bit by bit, for the system tests (the same behaviour as tools/sht21model.py):
  * START / STOP, address and command bytes with their acknowledges, "no hold master" measurements (commands 0xF3
  * temperature, 0xF5 humidity) that refuse the read address until the measurement time has passed (`now` gives the
  * time in microseconds), then MSB, LSB and CRC-8 (polynomial 0x31, initial value 0). Soft reset 0xFE.
  *
  * Each clock cycle the test calls `update` with what the FPGA drives (released = true) and pokes the levels
  * `level` returns into the FPGA's input pins.
  */
class Sht21Model(now: () => Long, var temp: Double = 23.45, var rh: Double = 41.27) {
  import Sht21Model._
  private var scl = true
  private var sda = true
  private var sdaLow = false
  private var state = "idle"
  private var bits = 0
  private var byte = 0
  private var rw = 0
  private var masterAck = false
  private var tx = List.empty[Int]
  private var meas: Option[(Boolean, Long)] = None       // (temperature?, ready at)
  private var result: Option[Seq[Int]] = None
  val log = mutable.ArrayBuffer.empty[String]
  var readings = 0
  var refused = 0

  def level(mScl: Boolean, mSda: Boolean): (Boolean, Boolean) = (mScl, mSda && !sdaLow)

  def update(mScl: Boolean, mSda: Boolean): Unit = {
    val (nScl, nSda) = level(mScl, mSda)
    if (nSda != sda) {
      val startStop = nScl && scl
      sda = nSda
      if (startStop) { if (!nSda) { state = "addr"; bits = 0; byte = 0; sdaLow = false } else { state = "idle"; sdaLow = false } }
    }
    if (nScl != scl) {
      scl = nScl
      if (nScl) rising() else falling()
      sda = mSda && !sdaLow
    }
  }

  private def rising(): Unit = state match {
    case "addr" | "cmd" => byte = (byte << 1) | (if (sda) 1 else 0); bits += 1
    case "tx_ack"       => masterAck = !sda
    case _              =>
  }

  private def sendBit(): Unit = sdaLow = (tx.head & (0x80 >> bits)) == 0

  private def falling(): Unit = state match {
    case "addr" | "cmd" if bits == 8 => gotByte()
    case "ack" =>
      sdaLow = false
      if (rw == 1) { state = "tx"; bits = 0; sendBit() } else { state = "cmd"; bits = 0; byte = 0 }
    case "tx" =>
      bits += 1
      if (bits == 8) { sdaLow = false; state = "tx_ack"; masterAck = false } else sendBit()
    case "tx_ack" =>
      tx = tx.tail
      if (tx.isEmpty) { readings += 1; log += s"sent ${result.get.map(b => f"$b%02x").mkString(" ")}"; result = None }
      if (masterAck && tx.nonEmpty) { state = "tx"; bits = 0; sendBit() } else { state = "done"; sdaLow = false }
    case _ =>
  }

  private def ack(): Unit = { state = "ack"; sdaLow = true }

  private def gotByte(): Unit = {
    val b = byte
    if (state == "addr") {
      if ((b >> 1) != Addr) { state = "done"; return }
      rw = b & 1
      if (rw == 1) {
        if (meas.isEmpty && result.isEmpty) { state = "done"; log += "read without measurement"; return }
        meas match {
          case Some((_, at)) if now() < at => state = "done"; refused += 1; return
          case Some((isT, _)) =>
            val w = if (isT) rawTemp(temp) else rawRh(rh)
            result = Some(Seq(w >> 8, w & 0xff, crc8(Seq(w >> 8, w & 0xff)))); meas = None
          case None =>
        }
        tx = result.get.toList
      }
      ack()
    } else b match {
      case 0xf3 | 0xf5 =>
        meas = Some((b == 0xf3, now() + (if (b == 0xf3) 85000L else 29000L))); result = None
        log += f"measure ${if (b == 0xf3) "T" else "RH"} at ${now()}"
        ack()
      case 0xfe => log += s"soft reset at ${now()}"; meas = None; result = None; ack()
      case _    => log += f"unsupported command 0x$b%02x"; state = "done"
    }
  }
}

object Sht21Model {
  val Addr = 0x40
  def crc8(d: Seq[Int]): Int = d.foldLeft(0) { (c0, b) =>
    (0 until 8).foldLeft(c0 ^ b)((c, _) => if ((c & 0x80) != 0) ((c << 1) ^ 0x31) & 0xff else (c << 1) & 0xff)
  }
  def rawTemp(t: Double): Int = (math.round((t + 46.85) / 175.72 * 65536).toInt max 0 min 0xfffc) & 0xfffc
  def rawRh(h: Double): Int = ((math.round((h + 6.0) / 125.0 * 65536).toInt max 0 min 0xfffc) & 0xfffc) | 2

  /** The firmware's conversion (binary32, in its order of operations) and printing ("-3.07"). */
  def tempOf(raw: Int): Float = -46.85f + 175.72f * (raw & 0xfffc).toFloat / 65536.0f
  def rhOf(raw: Int): Float = { val h = -6.0f + 125.0f * (raw & 0xfffc).toFloat / 65536.0f; h max 0.0f min 100.0f }
  def fix2(f: Float): String = {
    val h = (math.abs(f) * 100.0f + 0.5f).toInt
    (if (f < 0) "-" else "") + f"${h / 100}.${h % 100}%02d"
  }
  def report(t: Double, h: Double): String = s"T = ${fix2(tempOf(rawTemp(t)))} C  RH = ${fix2(rhOf(rawRh(h)))} %"
}
