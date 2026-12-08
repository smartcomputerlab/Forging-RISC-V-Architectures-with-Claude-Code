package rv32i

import scala.collection.mutable

/** The SHT40 sensor on the I2C bus, bit by bit, for the system tests (the same behaviour as tools/sht40model.py):
  * START / STOP, address (0x44) and command bytes with their acknowledges. Command 0xFD measures T and RH: the read
  * address is refused until the measurement time (8.3 ms; `now` gives the time in microseconds) has passed, then
  * T MSB, LSB, CRC, RH MSB, LSB, CRC are sent (CRC-8, polynomial 0x31, initial value 0xFF). 0x89 sends the serial
  * number the same way (two words), 0x94 is the soft reset.
  *
  * Each clock cycle the test calls `update` with what the FPGA drives (released = true) and pokes the levels
  * `level` returns into the FPGA's input pins.
  */
class Sht40Model(now: () => Long, var temp: Double = 23.45, var rh: Double = 41.27, addr: Int = 0x44) {
  import Sht40Model._
  private var scl = true
  private var sda = true
  private var sdaLow = false
  private var state = "idle"
  private var bits = 0
  private var byte = 0
  private var rw = 0
  private var masterAck = false
  private var tx = List.empty[Int]
  private var meas: Option[(Boolean, Long)] = None       // (measurement? else serial number, ready at)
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
      if ((b >> 1) != addr) { state = "done"; return }
      rw = b & 1
      if (rw == 1) {
        if (meas.isEmpty && result.isEmpty) { state = "done"; log += "read without command"; return }
        meas match {
          case Some((_, at)) if now() < at => state = "done"; refused += 1; return
          case Some((isMeas, _)) =>
            val words = if (isMeas) Seq(rawTemp(temp), rawRh(rh)) else Seq(Serial >> 16, Serial & 0xffff)
            result = Some(words.flatMap(w => Seq(w >> 8, w & 0xff, crc8(Seq(w >> 8, w & 0xff))))); meas = None
          case None =>
        }
        tx = result.get.toList
      }
      ack()
    } else b match {
      case 0xfd => meas = Some((true, now() + 8300L)); result = None; log += s"measure at ${now()}"; ack()
      case 0x89 => meas = Some((false, now() + 1000L)); result = None; log += s"serial at ${now()}"; ack()
      case 0x94 => log += s"soft reset at ${now()}"; meas = None; result = None; ack()
      case _    => log += f"unsupported command 0x$b%02x"; state = "done"
    }
  }
}

object Sht40Model {
  val Serial = 0x1234abcd
  def crc8(d: Seq[Int]): Int = d.foldLeft(0xff) { (c0, b) =>
    (0 until 8).foldLeft(c0 ^ b)((c, _) => if ((c & 0x80) != 0) ((c << 1) ^ 0x31) & 0xff else (c << 1) & 0xff)
  }
  require(crc8(Seq(0xbe, 0xef)) == 0x92, "the datasheet's CRC example")
  def rawTemp(t: Double): Int = math.round((t + 45.0) / 175.0 * 65535).toInt max 0 min 0xffff
  def rawRh(h: Double): Int = math.round((h + 6.0) / 125.0 * 65535).toInt max 0 min 0xffff

  /** The firmware's conversion (binary32, in its order of operations) and printing ("-3.07"). */
  def tempOf(raw: Int): Float = -45.0f + 175.0f * raw.toFloat / 65535.0f
  def rhOf(raw: Int): Float = { val h = -6.0f + 125.0f * raw.toFloat / 65535.0f; h max 0.0f min 100.0f }
  def fix2(f: Float): String = {
    val h = (math.abs(f) * 100.0f + 0.5f).toInt
    (if (f < 0) "-" else "") + f"${h / 100}.${h % 100}%02d"
  }
  def report(t: Double, h: Double): String = s"T = ${fix2(tempOf(rawTemp(t)))} C  RH = ${fix2(rhOf(rawRh(h)))} %"
}
