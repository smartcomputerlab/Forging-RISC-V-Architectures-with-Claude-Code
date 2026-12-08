package rv32i

import chisel3._
import chisel3.util._

/** The SDRAM chip's lines as the controller drives them (the top level turns dqOut / dqOe / dqIn into 16 tri-state
  * pads, and the clock into an inverted copy of the system clock).
  */
class SdramPins extends Bundle {
  val a     = Output(UInt(13.W))
  val ba    = Output(UInt(2.W))
  val csN   = Output(Bool())
  val rasN  = Output(Bool())
  val casN  = Output(Bool())
  val weN   = Output(Bool())
  val cke   = Output(Bool())
  val dqm   = Output(UInt(2.W))        // 1 = byte masked (bit 0: DQ7..0, bit 1: DQ15..8)
  val dqOut = Output(UInt(16.W))
  val dqOe  = Output(Bool())
  val dqIn  = Input(UInt(16.W))
}

/** One request to the SDRAM controller: a 16-byte line read (burst of 8 halfwords) or a 32-bit word write with byte
  * enables. `addr` is a byte address inside the 32 MB (25 bits). The requester holds `valid` and the fields until
  * `done`.
  */
class SdramReq extends Bundle {
  val valid = Input(Bool())
  val write = Input(Bool())
  val addr  = Input(UInt(25.W))
  val wdata = Input(UInt(32.W))
  val wstrb = Input(UInt(4.W))
  val rword  = Output(Bool())          // read: a word of the line is in rdata, word index rindex (0..3, in order)
  val rindex = Output(UInt(2.W))
  val rdata  = Output(UInt(32.W))
  val done   = Output(Bool())          // the request is finished (one cycle)
}

/** SDR SDRAM controller for the IS42S16160B (32 MB, 16 bits, 4 banks x 8192 rows x 512 columns) at 25 MHz.
  *
  * Address mapping (byte address, 25 bits): bit 0 the byte in a halfword, bits 9:1 the column, 11:10 the bank,
  * 24:12 the row. Every access opens its row (ACTIVE) and closes it with auto-precharge, so no row is left open.
  *
  * Commands and data leave from registers; the SDRAM clock is the system clock inverted, so the SDRAM samples them
  * half a cycle (20 ns) later. Read data, CAS latency 2: the SDRAM drives halfword 0 from tAC (6 ns) after its first
  * clock edge after the READ until tOH (2.7 ns) after its second; that window holds our next-but-one rising edge,
  * where `dqInR` captures it (about 14 ns after the data appear, 23 ns before they go): halfword 0 is in `dqInR` 3
  * cycles after the cycle in which the FSM decided READ (`ReadLatency`). (A first version waited 4 cycles: on the
  * board every read came one halfword late; the boot ROM's SDRAM test reported it.)
  *
  * Timing at 40 ns per cycle (datasheet, -7 grade): tRCD, tRP 20 ns -> 1 cycle; tRC 70 ns, tRFC 70 ns -> 2 cycles
  * (3 used); tWR 2 clocks; tMRD 2 clocks (3 used); refresh 8192 rows / 64 ms = one per 7.8 us (every
  * `RefreshEvery` = 180 cycles here). Power-up: `initCycles` of NOP (200 us = 5000 cycles on the board), PRECHARGE
  * ALL, 8 AUTO REFRESH, LOAD MODE REGISTER 0x223 (burst 8, sequential, CAS latency 2, single-location writes).
  */
class SdramCtrl(initCycles: Int = 5000) extends Module {
  val io = IO(new Bundle {
    val req   = new SdramReq
    val pins  = new SdramPins
    val ready = Output(Bool())         // initialised
  })
  import SdramCtrl._

  // command (csN, rasN, casN, weN) and the other outputs, all registered
  val cmd   = RegInit(CmdNop)
  val aR    = RegInit(0.U(13.W))
  val baR   = RegInit(0.U(2.W))
  val dqmR  = RegInit(3.U(2.W))
  val dqOut = RegInit(0.U(16.W))
  val dqOe  = RegInit(false.B)
  val dqInR = RegNext(io.pins.dqIn, 0.U)
  cmd := CmdNop
  dqOe := false.B
  dqmR := 3.U

  val sInit :: sInitPre :: sInitRef :: sInitMode :: sIdle :: sRefresh :: sRdAct :: sRd :: sRdData :: sWrAct :: sWr1 :: sWr2 :: sWait :: Nil = Enum(13)
  val state = RegInit(sInit)
  val count = RegInit(initCycles.U(16.W))
  val after = RegInit(sIdle)         // the state after sWait
  val refs  = RegInit(0.U(4.W))

  // refresh timer
  val refreshCnt = RegInit(RefreshEvery.U(8.W))
  val refreshDue = RegInit(false.B)
  when(refreshCnt === 0.U) { refreshCnt := RefreshEvery.U; refreshDue := true.B }.otherwise { refreshCnt := refreshCnt - 1.U }

  // the request being served
  val addr  = Reg(UInt(25.W))
  val wdata = Reg(UInt(32.W))
  val wstrb = Reg(UInt(4.W))
  val col   = addr(9, 1)
  val bank  = addr(11, 10)
  val row   = addr(24, 12)

  io.req.done   := false.B
  io.req.rword  := false.B
  io.req.rindex := 0.U
  io.req.rdata  := 0.U
  io.ready      := state =/= sInit && state =/= sInitPre && state =/= sInitRef && state =/= sInitMode

  private def waitThen(n: Int, next: UInt): Unit = { count := (n - 1).U; after := next; state := sWait }

  val rdCount = RegInit(0.U(4.W))      // cycles since READ was decided
  val lowHalf = Reg(UInt(16.W))

  switch(state) {
    is(sInit) {                                         // power-up wait, NOP, CKE high
      when(count === 0.U) { state := sInitPre }.otherwise { count := count - 1.U }
    }
    is(sInitPre) {
      cmd := CmdPrecharge; aR := 0x400.U                // A10 = 1: all banks
      refs := 0.U
      waitThen(2, sInitRef)
    }
    is(sInitRef) {
      cmd := CmdRefresh
      refs := refs + 1.U
      waitThen(3, Mux(refs === 7.U, sInitMode, sInitRef))
    }
    is(sInitMode) {
      cmd := CmdMode; aR := ModeReg.U; baR := 0.U
      waitThen(3, sIdle)
    }
    is(sIdle) {
      when(refreshDue) {
        refreshDue := false.B
        cmd := CmdRefresh
        waitThen(3, sIdle)
      }.elsewhen(io.req.valid) {
        addr := io.req.addr; wdata := io.req.wdata; wstrb := io.req.wstrb
        state := Mux(io.req.write, sWrAct, sRdAct)
      }
    }
    is(sRdAct) {
      cmd := CmdActive; baR := bank; aR := row
      state := sRd
    }
    is(sRd) {                                           // READ with auto-precharge, line-aligned column
      cmd := CmdRead; baR := bank; aR := Cat(0.U(2.W), 1.U(1.W), 0.U(1.W), col(8, 3), 0.U(3.W))
      dqmR := 0.U                                       // (DQM for reads: 2 cycles ahead; kept low through the burst)
      rdCount := 0.U
      state := sRdData
    }
    is(sRdData) {
      dqmR := 0.U
      rdCount := rdCount + 1.U
      // dqInR holds halfword k in the cycle when rdCount = ReadLatency - 1 + k (rdCount counts from the cycle after sRd)
      val k = rdCount - (ReadLatency - 1).U
      val inBurst = rdCount >= (ReadLatency - 1).U && rdCount < (ReadLatency - 1 + 8).U
      when(inBurst && !k(0)) { lowHalf := dqInR }
      when(inBurst && k(0)) {
        io.req.rword  := true.B
        io.req.rindex := k(2, 1)
        io.req.rdata  := Cat(dqInR, lowHalf)
      }
      when(rdCount === (ReadLatency - 1 + 7).U) {
        io.req.done := true.B
        state := sIdle                                  // the bank precharged itself after the burst
      }
    }
    is(sWrAct) {
      cmd := CmdActive; baR := bank; aR := row
      state := sWr1
    }
    is(sWr1) {                                          // low halfword, no auto-precharge
      cmd := CmdWrite; baR := bank; aR := Cat(0.U(2.W), 0.U(1.W), 0.U(1.W), col(8, 1), 0.U(1.W))
      dqOut := wdata(15, 0); dqOe := true.B; dqmR := ~wstrb(1, 0)
      state := sWr2
    }
    is(sWr2) {                                          // high halfword, auto-precharge
      cmd := CmdWrite; baR := bank; aR := Cat(0.U(2.W), 1.U(1.W), 0.U(1.W), col(8, 1), 1.U(1.W))
      dqOut := wdata(31, 16); dqOe := true.B; dqmR := ~wstrb(3, 2)
      io.req.done := true.B
      waitThen(4, sIdle)                                // tWR (2 clocks) + tRP before the next ACTIVE
    }
    is(sWait) {
      when(count === 0.U) { state := after }.otherwise { count := count - 1.U }
    }
  }

  io.pins.csN   := cmd(3)
  io.pins.rasN  := cmd(2)
  io.pins.casN  := cmd(1)
  io.pins.weN   := cmd(0)
  io.pins.a     := aR
  io.pins.ba    := baR
  io.pins.cke   := true.B
  io.pins.dqm   := dqmR
  io.pins.dqOut := dqOut
  io.pins.dqOe  := dqOe
}

object SdramCtrl {
  // csN, rasN, casN, weN
  val CmdNop       = "b0111".U(4.W)
  val CmdActive    = "b0011".U(4.W)
  val CmdRead      = "b0101".U(4.W)
  val CmdWrite     = "b0100".U(4.W)
  val CmdPrecharge = "b0010".U(4.W)
  val CmdRefresh   = "b0001".U(4.W)
  val CmdMode      = "b0000".U(4.W)
  val ModeReg      = 0x223              // single-location writes, CAS latency 2, sequential, burst 8
  val ReadLatency  = 3                  // cycles from the READ decision to halfword 0 in dqInR (see SdramCtrl)
  val RefreshEvery = 160                // cycles (6.4 us at 25 MHz; the chip needs one per 7.8 us, and a
                                        // refresh waits while a line burst runs)
}

/** Direct-mapped cache in front of the SDRAM controller: `lines` lines of 16 bytes. Arrays in block RAM, read
  * synchronously at `nextAddr` (the core's address for the next cycle), so a hit answers in the same cycle as the
  * address appears in `addr`.
  *
  * Instruction cache (`writable = false`) or data cache (`writable = true`: write-through, no write-allocate: a store
  * always goes to the SDRAM, and updates the cached line too if it is there; `ready` comes when the SDRAM write is
  * done).
  *
  * A read result is trusted only if the read was made at the current address and no array write happened in that
  * cycle (a refill, a store): otherwise the cache waits a cycle (ready = 0) and reads again.
  */
class LineCache(lines: Int, writable: Boolean, clearAtReset: Boolean = true) extends Module {
  require(isPow2(lines))
  val idxBits = log2Ceil(lines)
  val tagBits = 25 - 4 - idxBits
  val io = IO(new Bundle {
    val en       = Input(Bool())           // a request in this cycle (the address is in the SDRAM)
    val addr     = Input(UInt(25.W))
    val nextAddr = Input(UInt(25.W))
    val write    = Input(Bool())           // a store (writable only)
    val wdata    = Input(UInt(32.W))
    val wstrb    = Input(UInt(4.W))
    val ready    = Output(Bool())
    val rdata    = Output(UInt(32.W))
    val mem      = Flipped(new SdramReq)   // to the arbiter
  })
  private def idx(a: UInt): UInt  = a(idxBits + 3, 4)
  private def word(a: UInt): UInt = a(idxBits + 3, 2)
  private def tag(a: UInt): UInt  = a(24, idxBits + 4)

  val tags = SyncReadMem(lines, UInt((tagBits + 1).W))                   // valid ## tag
  val data = SyncReadMem(lines * 4, Vec(4, UInt(8.W)))

  // clear the valid bits after reset
  val clearing = RegInit(clearAtReset.B)
  val clearIdx = RegInit(0.U(idxBits.W))

  val sIdle :: sRefill :: sWrite :: sDone :: Nil = Enum(4)
  val state = RegInit(sIdle)
  // The line being refilled: latched when the refill starts. The requester may change its address during a refill
  // (the core's fetch follows a jump while a miss is being served): the line read must still go into the line it
  // was read for, under that line's tag. (The first version used io.addr throughout the refill: after a jump during
  // a miss, the old line was written under the new address, and the core ran instructions from the wrong place.)
  val refillLine = Reg(UInt(21.W))

  // array writes in this cycle (refill words, refill tag, a store hit)
  val wTag   = WireDefault(false.B); val wTagIdx = WireDefault(0.U(idxBits.W)); val wTagVal = WireDefault(0.U((tagBits + 1).W))
  val wData  = WireDefault(false.B); val wDataIdx = WireDefault(0.U((idxBits + 2).W))
  val wDataVal = WireDefault(VecInit(Seq.fill(4)(0.U(8.W)))); val wDataMask = WireDefault(VecInit(Seq.fill(4)(false.B)))
  when(wTag) { tags.write(wTagIdx, wTagVal) }
  when(wData) { data.write(wDataIdx, wDataVal, wDataMask) }

  // synchronous reads at nextAddr
  val tagOut  = tags.read(idx(io.nextAddr))
  val dataOut = data.read(word(io.nextAddr))
  val readAt  = RegNext(io.nextAddr(24, 2))
  val trusted = RegNext(!(wTag || wData || clearing), false.B) && readAt === io.addr(24, 2)
  val hit     = trusted && tagOut(tagBits) && tagOut(tagBits - 1, 0) === tag(io.addr)

  io.rdata := dataOut.asUInt
  io.ready := false.B
  io.mem.valid := false.B
  io.mem.write := false.B
  io.mem.addr  := Cat(refillLine, 0.U(4.W))
  io.mem.wdata := io.wdata
  io.mem.wstrb := io.wstrb

  when(clearing) {
    wTag := true.B; wTagIdx := clearIdx; wTagVal := 0.U
    clearIdx := clearIdx + 1.U
    when(clearIdx === (lines - 1).U) { clearing := false.B }
  }.otherwise {
    switch(state) {
      is(sIdle) {
        when(io.en) {
          if (writable) {
            when(io.write) {
              when(trusted) { state := sWrite }               // (wait for a trusted read: is the line here?)
              when(hit) {                                     // update the cached line now
                wData := true.B; wDataIdx := word(io.addr)
                wDataVal := VecInit(Seq.tabulate(4)(k => io.wdata(8 * k + 7, 8 * k)))
                wDataMask := VecInit(io.wstrb.asBools)
              }
            }.elsewhen(hit) { io.ready := true.B }
             .elsewhen(trusted) { state := sRefill; refillLine := io.addr(24, 4) }
          } else {
            when(hit) { io.ready := true.B }.elsewhen(trusted) { state := sRefill; refillLine := io.addr(24, 4) }
          }
        }
      }
      is(sRefill) {                                           // read the line latched in refillLine
        io.mem.valid := true.B
        when(io.mem.rword) {
          wData := true.B; wDataIdx := Cat(refillLine(idxBits - 1, 0), io.mem.rindex)
          wDataVal := VecInit(Seq.tabulate(4)(k => io.mem.rdata(8 * k + 7, 8 * k)))
          wDataMask := VecInit(Seq.fill(4)(true.B))
        }
        when(io.mem.done) {
          wTag := true.B; wTagIdx := refillLine(idxBits - 1, 0); wTagVal := Cat(1.U(1.W), refillLine(20, idxBits))
          state := sIdle                                      // then read again: a hit
        }
      }
      is(sWrite) {
        io.mem.valid := true.B
        io.mem.write := true.B
        io.mem.addr  := Cat(io.addr(24, 2), 0.U(2.W))
        when(io.mem.done) { state := sDone }
      }
      is(sDone) {                                             // the store is done: let the core go on
        io.ready := true.B
        state := sIdle
      }
    }
  }
}

/** Two requesters (data cache first, instruction cache second) for the one SDRAM controller. A request, once
  * started, keeps the controller until `done`.
  */
class SdramArbiter extends Module {
  val io = IO(new Bundle {
    val d   = new SdramReq
    val i   = new SdramReq
    val out = Flipped(new SdramReq)
  })
  val owner = RegInit(0.U(2.W))          // 0: none, 1: data, 2: instruction
  val pickD = owner === 1.U || (owner === 0.U && io.d.valid)
  val pickI = owner === 2.U || (owner === 0.U && !io.d.valid && io.i.valid)
  when(owner === 0.U) { when(io.d.valid) { owner := 1.U }.elsewhen(io.i.valid) { owner := 2.U } }
  when(io.out.done) { owner := 0.U }
  io.out.valid := Mux(pickD, io.d.valid, Mux(pickI, io.i.valid, false.B))
  io.out.write := Mux(pickD, io.d.write, false.B)
  io.out.addr  := Mux(pickD, io.d.addr, io.i.addr)
  io.out.wdata := io.d.wdata
  io.out.wstrb := io.d.wstrb
  for ((p, mine) <- Seq((io.d, pickD), (io.i, pickI))) {
    p.rword  := io.out.rword && mine
    p.rindex := io.out.rindex
    p.rdata  := io.out.rdata
    p.done   := io.out.done && mine
  }
}
