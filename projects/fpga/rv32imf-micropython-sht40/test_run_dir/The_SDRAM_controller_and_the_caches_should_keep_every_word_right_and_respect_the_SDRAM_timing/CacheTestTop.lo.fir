FIRRTL version 1.2.0
circuit CacheTestTop :
  module SdramCtrl :
    input clock : Clock
    input reset : UInt<1>
    input io_req_valid : UInt<1> @[src/main/scala/rv32i/Sdram.scala 57:14]
    input io_req_write : UInt<1> @[src/main/scala/rv32i/Sdram.scala 57:14]
    input io_req_addr : UInt<25> @[src/main/scala/rv32i/Sdram.scala 57:14]
    input io_req_wdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 57:14]
    input io_req_wstrb : UInt<4> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_req_rword : UInt<1> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_req_rindex : UInt<2> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_req_rdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_req_done : UInt<1> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_pins_a : UInt<13> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_pins_ba : UInt<2> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_pins_csN : UInt<1> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_pins_rasN : UInt<1> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_pins_casN : UInt<1> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_pins_weN : UInt<1> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_pins_cke : UInt<1> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_pins_dqm : UInt<2> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_pins_dqOut : UInt<16> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_pins_dqOe : UInt<1> @[src/main/scala/rv32i/Sdram.scala 57:14]
    input io_pins_dqIn : UInt<16> @[src/main/scala/rv32i/Sdram.scala 57:14]
    output io_ready : UInt<1> @[src/main/scala/rv32i/Sdram.scala 57:14]

    reg cmd : UInt<4>, clock with :
      reset => (UInt<1>("h0"), cmd) @[src/main/scala/rv32i/Sdram.scala 65:22]
    reg aR : UInt<13>, clock with :
      reset => (UInt<1>("h0"), aR) @[src/main/scala/rv32i/Sdram.scala 66:22]
    reg baR : UInt<2>, clock with :
      reset => (UInt<1>("h0"), baR) @[src/main/scala/rv32i/Sdram.scala 67:22]
    reg dqmR : UInt<2>, clock with :
      reset => (UInt<1>("h0"), dqmR) @[src/main/scala/rv32i/Sdram.scala 68:22]
    reg dqOut : UInt<16>, clock with :
      reset => (UInt<1>("h0"), dqOut) @[src/main/scala/rv32i/Sdram.scala 69:22]
    reg dqOe : UInt<1>, clock with :
      reset => (UInt<1>("h0"), dqOe) @[src/main/scala/rv32i/Sdram.scala 70:22]
    reg dqInR : UInt<16>, clock with :
      reset => (UInt<1>("h0"), dqInR) @[src/main/scala/rv32i/Sdram.scala 71:22]
    reg state : UInt<4>, clock with :
      reset => (UInt<1>("h0"), state) @[src/main/scala/rv32i/Sdram.scala 77:22]
    reg count : UInt<16>, clock with :
      reset => (UInt<1>("h0"), count) @[src/main/scala/rv32i/Sdram.scala 78:22]
    reg after : UInt<4>, clock with :
      reset => (UInt<1>("h0"), after) @[src/main/scala/rv32i/Sdram.scala 79:22]
    reg refs : UInt<4>, clock with :
      reset => (UInt<1>("h0"), refs) @[src/main/scala/rv32i/Sdram.scala 80:22]
    reg refreshCnt : UInt<8>, clock with :
      reset => (UInt<1>("h0"), refreshCnt) @[src/main/scala/rv32i/Sdram.scala 83:27]
    reg refreshDue : UInt<1>, clock with :
      reset => (UInt<1>("h0"), refreshDue) @[src/main/scala/rv32i/Sdram.scala 84:27]
    node _T = eq(refreshCnt, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 85:19]
    node _refreshCnt_T = sub(refreshCnt, UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 85:120]
    node _refreshCnt_T_1 = tail(_refreshCnt_T, 1) @[src/main/scala/rv32i/Sdram.scala 85:120]
    node _GEN_0 = mux(_T, UInt<8>("ha0"), _refreshCnt_T_1) @[src/main/scala/rv32i/Sdram.scala 85:{106,28,41}]
    node _GEN_1 = mux(_T, UInt<1>("h1"), refreshDue) @[src/main/scala/rv32i/Sdram.scala 84:27 85:{28,71}]
    reg addr : UInt<25>, clock with :
      reset => (UInt<1>("h0"), addr) @[src/main/scala/rv32i/Sdram.scala 88:18]
    reg wdata : UInt<32>, clock with :
      reset => (UInt<1>("h0"), wdata) @[src/main/scala/rv32i/Sdram.scala 89:18]
    reg wstrb : UInt<4>, clock with :
      reset => (UInt<1>("h0"), wstrb) @[src/main/scala/rv32i/Sdram.scala 90:18]
    node col = bits(addr, 9, 1) @[src/main/scala/rv32i/Sdram.scala 91:19]
    node bank = bits(addr, 11, 10) @[src/main/scala/rv32i/Sdram.scala 92:19]
    node row = bits(addr, 24, 12) @[src/main/scala/rv32i/Sdram.scala 93:19]
    node _io_ready_T = neq(state, UInt<4>("h0")) @[src/main/scala/rv32i/Sdram.scala 99:26]
    node _io_ready_T_1 = neq(state, UInt<4>("h1")) @[src/main/scala/rv32i/Sdram.scala 99:45]
    node _io_ready_T_2 = and(_io_ready_T, _io_ready_T_1) @[src/main/scala/rv32i/Sdram.scala 99:36]
    node _io_ready_T_3 = neq(state, UInt<4>("h2")) @[src/main/scala/rv32i/Sdram.scala 99:67]
    node _io_ready_T_4 = and(_io_ready_T_2, _io_ready_T_3) @[src/main/scala/rv32i/Sdram.scala 99:58]
    node _io_ready_T_5 = neq(state, UInt<4>("h3")) @[src/main/scala/rv32i/Sdram.scala 99:89]
    node _io_ready_T_6 = and(_io_ready_T_4, _io_ready_T_5) @[src/main/scala/rv32i/Sdram.scala 99:80]
    reg rdCount : UInt<4>, clock with :
      reset => (UInt<1>("h0"), rdCount) @[src/main/scala/rv32i/Sdram.scala 103:24]
    reg lowHalf : UInt<16>, clock with :
      reset => (UInt<1>("h0"), lowHalf) @[src/main/scala/rv32i/Sdram.scala 104:20]
    node _T_1 = eq(UInt<4>("h0"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _T_2 = eq(count, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 108:18]
    node _count_T = sub(count, UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 108:76]
    node _count_T_1 = tail(_count_T, 1) @[src/main/scala/rv32i/Sdram.scala 108:76]
    node _GEN_2 = mux(_T_2, UInt<4>("h1"), state) @[src/main/scala/rv32i/Sdram.scala 108:{27,35} 77:22]
    node _GEN_3 = mux(_T_2, count, _count_T_1) @[src/main/scala/rv32i/Sdram.scala 108:27 78:22 108:67]
    node _T_3 = eq(UInt<4>("h1"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _T_4 = eq(UInt<4>("h2"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _refs_T = add(refs, UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 117:20]
    node _refs_T_1 = tail(_refs_T, 1) @[src/main/scala/rv32i/Sdram.scala 117:20]
    node _T_5 = eq(refs, UInt<3>("h7")) @[src/main/scala/rv32i/Sdram.scala 118:28]
    node _T_6 = mux(_T_5, UInt<4>("h3"), UInt<4>("h2")) @[src/main/scala/rv32i/Sdram.scala 118:22]
    node _T_7 = eq(UInt<4>("h3"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _T_8 = eq(UInt<4>("h4"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _state_T = mux(io_req_write, UInt<4>("h9"), UInt<4>("h6")) @[src/main/scala/rv32i/Sdram.scala 131:21]
    node _GEN_4 = mux(io_req_valid, io_req_addr, addr) @[src/main/scala/rv32i/Sdram.scala 129:32 130:14 88:18]
    node _GEN_5 = mux(io_req_valid, io_req_wdata, wdata) @[src/main/scala/rv32i/Sdram.scala 129:32 130:36 89:18]
    node _GEN_6 = mux(io_req_valid, io_req_wstrb, wstrb) @[src/main/scala/rv32i/Sdram.scala 129:32 130:59 90:18]
    node _GEN_7 = mux(io_req_valid, _state_T, state) @[src/main/scala/rv32i/Sdram.scala 129:32 131:15 77:22]
    node _GEN_8 = mux(refreshDue, UInt<1>("h0"), _GEN_1) @[src/main/scala/rv32i/Sdram.scala 125:24 126:20]
    node _GEN_9 = mux(refreshDue, UInt<4>("h1"), UInt<4>("h7")) @[src/main/scala/rv32i/Sdram.scala 125:24 127:13 72:7]
    node _GEN_10 = mux(refreshDue, UInt<2>("h2"), count) @[src/main/scala/rv32i/Sdram.scala 125:24 101:60 78:22]
    node _GEN_11 = mux(refreshDue, UInt<4>("h4"), after) @[src/main/scala/rv32i/Sdram.scala 125:24 101:80 79:22]
    node _GEN_12 = mux(refreshDue, UInt<4>("hc"), _GEN_7) @[src/main/scala/rv32i/Sdram.scala 125:24 101:95]
    node _GEN_13 = mux(refreshDue, addr, _GEN_4) @[src/main/scala/rv32i/Sdram.scala 125:24 88:18]
    node _GEN_14 = mux(refreshDue, wdata, _GEN_5) @[src/main/scala/rv32i/Sdram.scala 125:24 89:18]
    node _GEN_15 = mux(refreshDue, wstrb, _GEN_6) @[src/main/scala/rv32i/Sdram.scala 125:24 90:18]
    node _T_9 = eq(UInt<4>("h6"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _T_10 = eq(UInt<4>("h7"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _aR_T = bits(col, 8, 3) @[src/main/scala/rv32i/Sdram.scala 139:79]
    node aR_lo = cat(_aR_T, UInt<3>("h0")) @[src/main/scala/rv32i/Sdram.scala 139:45]
    node aR_hi_hi = cat(UInt<2>("h0"), UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 139:45]
    node aR_hi = cat(aR_hi_hi, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 139:45]
    node _aR_T_1 = cat(aR_hi, aR_lo) @[src/main/scala/rv32i/Sdram.scala 139:45]
    node _T_11 = eq(UInt<4>("h8"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _rdCount_T = add(rdCount, UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 146:26]
    node _rdCount_T_1 = tail(_rdCount_T, 1) @[src/main/scala/rv32i/Sdram.scala 146:26]
    node _k_T = sub(rdCount, UInt<2>("h2")) @[src/main/scala/rv32i/Sdram.scala 148:23]
    node k = tail(_k_T, 1) @[src/main/scala/rv32i/Sdram.scala 148:23]
    node _inBurst_T = geq(rdCount, UInt<2>("h2")) @[src/main/scala/rv32i/Sdram.scala 149:29]
    node _inBurst_T_1 = lt(rdCount, UInt<4>("ha")) @[src/main/scala/rv32i/Sdram.scala 149:63]
    node inBurst = and(_inBurst_T, _inBurst_T_1) @[src/main/scala/rv32i/Sdram.scala 149:52]
    node _T_12 = bits(k, 0, 0) @[src/main/scala/rv32i/Sdram.scala 150:25]
    node _T_13 = eq(_T_12, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 150:23]
    node _T_14 = and(inBurst, _T_13) @[src/main/scala/rv32i/Sdram.scala 150:20]
    node _GEN_16 = mux(_T_14, dqInR, lowHalf) @[src/main/scala/rv32i/Sdram.scala 104:20 150:{30,40}]
    node _T_15 = bits(k, 0, 0) @[src/main/scala/rv32i/Sdram.scala 151:24]
    node _T_16 = and(inBurst, _T_15) @[src/main/scala/rv32i/Sdram.scala 151:20]
    node _io_req_rindex_T = bits(k, 2, 1) @[src/main/scala/rv32i/Sdram.scala 153:27]
    node _io_req_rdata_T = cat(dqInR, lowHalf) @[src/main/scala/rv32i/Sdram.scala 154:29]
    node _GEN_17 = mux(_T_16, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 151:29 152:23 96:17]
    node _GEN_18 = mux(_T_16, _io_req_rindex_T, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 151:29 153:23 97:17]
    node _GEN_19 = mux(_T_16, _io_req_rdata_T, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 151:29 154:23 98:17]
    node _T_17 = eq(rdCount, UInt<4>("h9")) @[src/main/scala/rv32i/Sdram.scala 156:20]
    node _GEN_20 = mux(_T_17, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 156:49 157:21 95:17]
    node _GEN_21 = mux(_T_17, UInt<4>("h4"), state) @[src/main/scala/rv32i/Sdram.scala 156:49 158:15 77:22]
    node _T_18 = eq(UInt<4>("h9"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _T_19 = eq(UInt<4>("ha"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _aR_T_2 = bits(col, 8, 1) @[src/main/scala/rv32i/Sdram.scala 166:80]
    node aR_lo_1 = cat(_aR_T_2, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 166:46]
    node aR_hi_hi_1 = cat(UInt<2>("h0"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 166:46]
    node aR_hi_1 = cat(aR_hi_hi_1, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 166:46]
    node _aR_T_3 = cat(aR_hi_1, aR_lo_1) @[src/main/scala/rv32i/Sdram.scala 166:46]
    node _dqOut_T = bits(wdata, 15, 0) @[src/main/scala/rv32i/Sdram.scala 167:21]
    node _dqmR_T = bits(wstrb, 1, 0) @[src/main/scala/rv32i/Sdram.scala 167:60]
    node _dqmR_T_1 = not(_dqmR_T) @[src/main/scala/rv32i/Sdram.scala 167:54]
    node _T_20 = eq(UInt<4>("hb"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _aR_T_4 = bits(col, 8, 1) @[src/main/scala/rv32i/Sdram.scala 171:80]
    node aR_lo_2 = cat(_aR_T_4, UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 171:46]
    node aR_hi_hi_2 = cat(UInt<2>("h0"), UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 171:46]
    node aR_hi_2 = cat(aR_hi_hi_2, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 171:46]
    node _aR_T_5 = cat(aR_hi_2, aR_lo_2) @[src/main/scala/rv32i/Sdram.scala 171:46]
    node _dqOut_T_1 = bits(wdata, 31, 16) @[src/main/scala/rv32i/Sdram.scala 172:21]
    node _dqmR_T_2 = bits(wstrb, 3, 2) @[src/main/scala/rv32i/Sdram.scala 172:61]
    node _dqmR_T_3 = not(_dqmR_T_2) @[src/main/scala/rv32i/Sdram.scala 172:55]
    node _T_21 = eq(UInt<4>("hc"), state) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _T_22 = eq(count, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 177:18]
    node _count_T_2 = sub(count, UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 177:73]
    node _count_T_3 = tail(_count_T_2, 1) @[src/main/scala/rv32i/Sdram.scala 177:73]
    node _GEN_22 = mux(_T_22, after, state) @[src/main/scala/rv32i/Sdram.scala 177:{27,35} 77:22]
    node _GEN_23 = mux(_T_22, count, _count_T_3) @[src/main/scala/rv32i/Sdram.scala 177:27 78:22 177:64]
    node _GEN_24 = mux(_T_21, _GEN_22, state) @[src/main/scala/rv32i/Sdram.scala 106:17 77:22]
    node _GEN_25 = mux(_T_21, _GEN_23, count) @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
    node _GEN_26 = mux(_T_20, UInt<4>("h4"), UInt<4>("h7")) @[src/main/scala/rv32i/Sdram.scala 106:17 171:11 72:7]
    node _GEN_27 = mux(_T_20, bank, baR) @[src/main/scala/rv32i/Sdram.scala 106:17 171:28 67:22]
    node _GEN_28 = mux(_T_20, _aR_T_5, aR) @[src/main/scala/rv32i/Sdram.scala 106:17 171:40 66:22]
    node _GEN_29 = mux(_T_20, _dqOut_T_1, dqOut) @[src/main/scala/rv32i/Sdram.scala 106:17 172:13 69:22]
    node _GEN_30 = mux(_T_20, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 106:17 172:36 73:8]
    node _GEN_31 = mux(_T_20, _dqmR_T_3, UInt<2>("h3")) @[src/main/scala/rv32i/Sdram.scala 106:17 172:52 74:8]
    node _GEN_32 = mux(_T_20, UInt<2>("h3"), _GEN_25) @[src/main/scala/rv32i/Sdram.scala 106:17 101:60]
    node _GEN_33 = mux(_T_20, UInt<4>("h4"), after) @[src/main/scala/rv32i/Sdram.scala 106:17 101:80 79:22]
    node _GEN_34 = mux(_T_20, UInt<4>("hc"), _GEN_24) @[src/main/scala/rv32i/Sdram.scala 106:17 101:95]
    node _GEN_35 = mux(_T_19, UInt<4>("h4"), _GEN_26) @[src/main/scala/rv32i/Sdram.scala 106:17 166:11]
    node _GEN_36 = mux(_T_19, bank, _GEN_27) @[src/main/scala/rv32i/Sdram.scala 106:17 166:28]
    node _GEN_37 = mux(_T_19, _aR_T_3, _GEN_28) @[src/main/scala/rv32i/Sdram.scala 106:17 166:40]
    node _GEN_38 = mux(_T_19, _dqOut_T, _GEN_29) @[src/main/scala/rv32i/Sdram.scala 106:17 167:13]
    node _GEN_39 = mux(_T_19, UInt<1>("h1"), _GEN_30) @[src/main/scala/rv32i/Sdram.scala 106:17 167:35]
    node _GEN_40 = mux(_T_19, _dqmR_T_1, _GEN_31) @[src/main/scala/rv32i/Sdram.scala 106:17 167:51]
    node _GEN_41 = mux(_T_19, UInt<4>("hb"), _GEN_34) @[src/main/scala/rv32i/Sdram.scala 106:17 168:13]
    node _GEN_42 = mux(_T_19, UInt<1>("h0"), _GEN_30) @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
    node _GEN_43 = mux(_T_19, count, _GEN_32) @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
    node _GEN_44 = mux(_T_19, after, _GEN_33) @[src/main/scala/rv32i/Sdram.scala 106:17 79:22]
    node _GEN_45 = mux(_T_18, UInt<4>("h3"), _GEN_35) @[src/main/scala/rv32i/Sdram.scala 106:17 162:11]
    node _GEN_46 = mux(_T_18, bank, _GEN_36) @[src/main/scala/rv32i/Sdram.scala 106:17 162:29]
    node _GEN_47 = mux(_T_18, row, _GEN_37) @[src/main/scala/rv32i/Sdram.scala 106:17 162:41]
    node _GEN_48 = mux(_T_18, UInt<4>("ha"), _GEN_41) @[src/main/scala/rv32i/Sdram.scala 106:17 163:13]
    node _GEN_49 = mux(_T_18, dqOut, _GEN_38) @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
    node _GEN_50 = mux(_T_18, UInt<1>("h0"), _GEN_39) @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
    node _GEN_51 = mux(_T_18, UInt<2>("h3"), _GEN_40) @[src/main/scala/rv32i/Sdram.scala 106:17 74:8]
    node _GEN_52 = mux(_T_18, UInt<1>("h0"), _GEN_42) @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
    node _GEN_53 = mux(_T_18, count, _GEN_43) @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
    node _GEN_54 = mux(_T_18, after, _GEN_44) @[src/main/scala/rv32i/Sdram.scala 106:17 79:22]
    node _GEN_55 = mux(_T_11, UInt<1>("h0"), _GEN_51) @[src/main/scala/rv32i/Sdram.scala 106:17 145:12]
    node _GEN_56 = mux(_T_11, _rdCount_T_1, rdCount) @[src/main/scala/rv32i/Sdram.scala 106:17 146:15 103:24]
    node _GEN_57 = mux(_T_11, _GEN_16, lowHalf) @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
    node _GEN_58 = mux(_T_11, _GEN_17, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
    node _GEN_59 = mux(_T_11, _GEN_18, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
    node _GEN_60 = mux(_T_11, _GEN_19, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
    node _GEN_61 = mux(_T_11, _GEN_20, _GEN_52) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_62 = mux(_T_11, _GEN_21, _GEN_48) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_63 = mux(_T_11, UInt<4>("h7"), _GEN_45) @[src/main/scala/rv32i/Sdram.scala 106:17 72:7]
    node _GEN_64 = mux(_T_11, baR, _GEN_46) @[src/main/scala/rv32i/Sdram.scala 106:17 67:22]
    node _GEN_65 = mux(_T_11, aR, _GEN_47) @[src/main/scala/rv32i/Sdram.scala 106:17 66:22]
    node _GEN_66 = mux(_T_11, dqOut, _GEN_49) @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
    node _GEN_67 = mux(_T_11, UInt<1>("h0"), _GEN_50) @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
    node _GEN_68 = mux(_T_11, count, _GEN_53) @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
    node _GEN_69 = mux(_T_11, after, _GEN_54) @[src/main/scala/rv32i/Sdram.scala 106:17 79:22]
    node _GEN_70 = mux(_T_10, UInt<4>("h5"), _GEN_63) @[src/main/scala/rv32i/Sdram.scala 106:17 139:11]
    node _GEN_71 = mux(_T_10, bank, _GEN_64) @[src/main/scala/rv32i/Sdram.scala 106:17 139:27]
    node _GEN_72 = mux(_T_10, _aR_T_1, _GEN_65) @[src/main/scala/rv32i/Sdram.scala 106:17 139:39]
    node _GEN_73 = mux(_T_10, UInt<1>("h0"), _GEN_55) @[src/main/scala/rv32i/Sdram.scala 106:17 140:12]
    node _GEN_74 = mux(_T_10, UInt<1>("h0"), _GEN_56) @[src/main/scala/rv32i/Sdram.scala 106:17 141:15]
    node _GEN_75 = mux(_T_10, UInt<4>("h8"), _GEN_62) @[src/main/scala/rv32i/Sdram.scala 106:17 142:13]
    node _GEN_76 = mux(_T_10, lowHalf, _GEN_57) @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
    node _GEN_77 = mux(_T_10, UInt<1>("h0"), _GEN_58) @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
    node _GEN_78 = mux(_T_10, UInt<1>("h0"), _GEN_59) @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
    node _GEN_79 = mux(_T_10, UInt<1>("h0"), _GEN_60) @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
    node _GEN_80 = mux(_T_10, UInt<1>("h0"), _GEN_61) @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
    node _GEN_81 = mux(_T_10, dqOut, _GEN_66) @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
    node _GEN_82 = mux(_T_10, UInt<1>("h0"), _GEN_67) @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
    node _GEN_83 = mux(_T_10, count, _GEN_68) @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
    node _GEN_84 = mux(_T_10, after, _GEN_69) @[src/main/scala/rv32i/Sdram.scala 106:17 79:22]
    node _GEN_85 = mux(_T_9, UInt<4>("h3"), _GEN_70) @[src/main/scala/rv32i/Sdram.scala 106:17 135:11]
    node _GEN_86 = mux(_T_9, bank, _GEN_71) @[src/main/scala/rv32i/Sdram.scala 106:17 135:29]
    node _GEN_87 = mux(_T_9, row, _GEN_72) @[src/main/scala/rv32i/Sdram.scala 106:17 135:41]
    node _GEN_88 = mux(_T_9, UInt<4>("h7"), _GEN_75) @[src/main/scala/rv32i/Sdram.scala 106:17 136:13]
    node _GEN_89 = mux(_T_9, UInt<2>("h3"), _GEN_73) @[src/main/scala/rv32i/Sdram.scala 106:17 74:8]
    node _GEN_90 = mux(_T_9, rdCount, _GEN_74) @[src/main/scala/rv32i/Sdram.scala 106:17 103:24]
    node _GEN_91 = mux(_T_9, lowHalf, _GEN_76) @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
    node _GEN_92 = mux(_T_9, UInt<1>("h0"), _GEN_77) @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
    node _GEN_93 = mux(_T_9, UInt<1>("h0"), _GEN_78) @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
    node _GEN_94 = mux(_T_9, UInt<1>("h0"), _GEN_79) @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
    node _GEN_95 = mux(_T_9, UInt<1>("h0"), _GEN_80) @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
    node _GEN_96 = mux(_T_9, dqOut, _GEN_81) @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
    node _GEN_97 = mux(_T_9, UInt<1>("h0"), _GEN_82) @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
    node _GEN_98 = mux(_T_9, count, _GEN_83) @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
    node _GEN_99 = mux(_T_9, after, _GEN_84) @[src/main/scala/rv32i/Sdram.scala 106:17 79:22]
    node _GEN_100 = mux(_T_8, _GEN_8, _GEN_1) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_101 = mux(_T_8, _GEN_9, _GEN_85) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_102 = mux(_T_8, _GEN_10, _GEN_98) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_103 = mux(_T_8, _GEN_11, _GEN_99) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_104 = mux(_T_8, _GEN_12, _GEN_88) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_105 = mux(_T_8, _GEN_13, addr) @[src/main/scala/rv32i/Sdram.scala 106:17 88:18]
    node _GEN_106 = mux(_T_8, _GEN_14, wdata) @[src/main/scala/rv32i/Sdram.scala 106:17 89:18]
    node _GEN_107 = mux(_T_8, _GEN_15, wstrb) @[src/main/scala/rv32i/Sdram.scala 106:17 90:18]
    node _GEN_108 = mux(_T_8, baR, _GEN_86) @[src/main/scala/rv32i/Sdram.scala 106:17 67:22]
    node _GEN_109 = mux(_T_8, aR, _GEN_87) @[src/main/scala/rv32i/Sdram.scala 106:17 66:22]
    node _GEN_110 = mux(_T_8, UInt<2>("h3"), _GEN_89) @[src/main/scala/rv32i/Sdram.scala 106:17 74:8]
    node _GEN_111 = mux(_T_8, rdCount, _GEN_90) @[src/main/scala/rv32i/Sdram.scala 106:17 103:24]
    node _GEN_112 = mux(_T_8, lowHalf, _GEN_91) @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
    node _GEN_113 = mux(_T_8, UInt<1>("h0"), _GEN_92) @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
    node _GEN_114 = mux(_T_8, UInt<1>("h0"), _GEN_93) @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
    node _GEN_115 = mux(_T_8, UInt<1>("h0"), _GEN_94) @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
    node _GEN_116 = mux(_T_8, UInt<1>("h0"), _GEN_95) @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
    node _GEN_117 = mux(_T_8, dqOut, _GEN_96) @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
    node _GEN_118 = mux(_T_8, UInt<1>("h0"), _GEN_97) @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
    node _GEN_119 = mux(_T_7, UInt<4>("h0"), _GEN_101) @[src/main/scala/rv32i/Sdram.scala 106:17 121:11]
    node _GEN_120 = mux(_T_7, UInt<10>("h223"), _GEN_109) @[src/main/scala/rv32i/Sdram.scala 106:17 121:26]
    node _GEN_121 = mux(_T_7, UInt<1>("h0"), _GEN_108) @[src/main/scala/rv32i/Sdram.scala 106:17 121:44]
    node _GEN_122 = mux(_T_7, UInt<2>("h2"), _GEN_102) @[src/main/scala/rv32i/Sdram.scala 106:17 101:60]
    node _GEN_123 = mux(_T_7, UInt<4>("h4"), _GEN_103) @[src/main/scala/rv32i/Sdram.scala 106:17 101:80]
    node _GEN_124 = mux(_T_7, UInt<4>("hc"), _GEN_104) @[src/main/scala/rv32i/Sdram.scala 106:17 101:95]
    node _GEN_125 = mux(_T_7, _GEN_1, _GEN_100) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_126 = mux(_T_7, addr, _GEN_105) @[src/main/scala/rv32i/Sdram.scala 106:17 88:18]
    node _GEN_127 = mux(_T_7, wdata, _GEN_106) @[src/main/scala/rv32i/Sdram.scala 106:17 89:18]
    node _GEN_128 = mux(_T_7, wstrb, _GEN_107) @[src/main/scala/rv32i/Sdram.scala 106:17 90:18]
    node _GEN_129 = mux(_T_7, UInt<2>("h3"), _GEN_110) @[src/main/scala/rv32i/Sdram.scala 106:17 74:8]
    node _GEN_130 = mux(_T_7, rdCount, _GEN_111) @[src/main/scala/rv32i/Sdram.scala 106:17 103:24]
    node _GEN_131 = mux(_T_7, lowHalf, _GEN_112) @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
    node _GEN_132 = mux(_T_7, UInt<1>("h0"), _GEN_113) @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
    node _GEN_133 = mux(_T_7, UInt<1>("h0"), _GEN_114) @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
    node _GEN_134 = mux(_T_7, UInt<1>("h0"), _GEN_115) @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
    node _GEN_135 = mux(_T_7, UInt<1>("h0"), _GEN_116) @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
    node _GEN_136 = mux(_T_7, dqOut, _GEN_117) @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
    node _GEN_137 = mux(_T_7, UInt<1>("h0"), _GEN_118) @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
    node _GEN_138 = mux(_T_4, UInt<4>("h1"), _GEN_119) @[src/main/scala/rv32i/Sdram.scala 106:17 116:11]
    node _GEN_139 = mux(_T_4, _refs_T_1, refs) @[src/main/scala/rv32i/Sdram.scala 106:17 117:12 80:22]
    node _GEN_140 = mux(_T_4, UInt<2>("h2"), _GEN_122) @[src/main/scala/rv32i/Sdram.scala 106:17 101:60]
    node _GEN_141 = mux(_T_4, _T_6, _GEN_123) @[src/main/scala/rv32i/Sdram.scala 106:17 101:80]
    node _GEN_142 = mux(_T_4, UInt<4>("hc"), _GEN_124) @[src/main/scala/rv32i/Sdram.scala 106:17 101:95]
    node _GEN_143 = mux(_T_4, aR, _GEN_120) @[src/main/scala/rv32i/Sdram.scala 106:17 66:22]
    node _GEN_144 = mux(_T_4, baR, _GEN_121) @[src/main/scala/rv32i/Sdram.scala 106:17 67:22]
    node _GEN_145 = mux(_T_4, _GEN_1, _GEN_125) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_146 = mux(_T_4, addr, _GEN_126) @[src/main/scala/rv32i/Sdram.scala 106:17 88:18]
    node _GEN_147 = mux(_T_4, wdata, _GEN_127) @[src/main/scala/rv32i/Sdram.scala 106:17 89:18]
    node _GEN_148 = mux(_T_4, wstrb, _GEN_128) @[src/main/scala/rv32i/Sdram.scala 106:17 90:18]
    node _GEN_149 = mux(_T_4, UInt<2>("h3"), _GEN_129) @[src/main/scala/rv32i/Sdram.scala 106:17 74:8]
    node _GEN_150 = mux(_T_4, rdCount, _GEN_130) @[src/main/scala/rv32i/Sdram.scala 106:17 103:24]
    node _GEN_151 = mux(_T_4, lowHalf, _GEN_131) @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
    node _GEN_152 = mux(_T_4, UInt<1>("h0"), _GEN_132) @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
    node _GEN_153 = mux(_T_4, UInt<1>("h0"), _GEN_133) @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
    node _GEN_154 = mux(_T_4, UInt<1>("h0"), _GEN_134) @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
    node _GEN_155 = mux(_T_4, UInt<1>("h0"), _GEN_135) @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
    node _GEN_156 = mux(_T_4, dqOut, _GEN_136) @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
    node _GEN_157 = mux(_T_4, UInt<1>("h0"), _GEN_137) @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
    node _GEN_158 = mux(_T_3, UInt<4>("h2"), _GEN_138) @[src/main/scala/rv32i/Sdram.scala 106:17 111:11]
    node _GEN_159 = mux(_T_3, UInt<11>("h400"), _GEN_143) @[src/main/scala/rv32i/Sdram.scala 106:17 111:31]
    node _GEN_160 = mux(_T_3, UInt<1>("h0"), _GEN_139) @[src/main/scala/rv32i/Sdram.scala 106:17 112:12]
    node _GEN_161 = mux(_T_3, UInt<1>("h1"), _GEN_140) @[src/main/scala/rv32i/Sdram.scala 106:17 101:60]
    node _GEN_162 = mux(_T_3, UInt<4>("h2"), _GEN_141) @[src/main/scala/rv32i/Sdram.scala 106:17 101:80]
    node _GEN_163 = mux(_T_3, UInt<4>("hc"), _GEN_142) @[src/main/scala/rv32i/Sdram.scala 106:17 101:95]
    node _GEN_164 = mux(_T_3, baR, _GEN_144) @[src/main/scala/rv32i/Sdram.scala 106:17 67:22]
    node _GEN_165 = mux(_T_3, _GEN_1, _GEN_145) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_166 = mux(_T_3, addr, _GEN_146) @[src/main/scala/rv32i/Sdram.scala 106:17 88:18]
    node _GEN_167 = mux(_T_3, wdata, _GEN_147) @[src/main/scala/rv32i/Sdram.scala 106:17 89:18]
    node _GEN_168 = mux(_T_3, wstrb, _GEN_148) @[src/main/scala/rv32i/Sdram.scala 106:17 90:18]
    node _GEN_169 = mux(_T_3, UInt<2>("h3"), _GEN_149) @[src/main/scala/rv32i/Sdram.scala 106:17 74:8]
    node _GEN_170 = mux(_T_3, rdCount, _GEN_150) @[src/main/scala/rv32i/Sdram.scala 106:17 103:24]
    node _GEN_171 = mux(_T_3, lowHalf, _GEN_151) @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
    node _GEN_172 = mux(_T_3, UInt<1>("h0"), _GEN_152) @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
    node _GEN_173 = mux(_T_3, UInt<1>("h0"), _GEN_153) @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
    node _GEN_174 = mux(_T_3, UInt<1>("h0"), _GEN_154) @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
    node _GEN_175 = mux(_T_3, UInt<1>("h0"), _GEN_155) @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
    node _GEN_176 = mux(_T_3, dqOut, _GEN_156) @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
    node _GEN_177 = mux(_T_3, UInt<1>("h0"), _GEN_157) @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
    node _GEN_178 = mux(_T_1, _GEN_2, _GEN_163) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_179 = mux(_T_1, _GEN_3, _GEN_161) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_180 = mux(_T_1, UInt<4>("h7"), _GEN_158) @[src/main/scala/rv32i/Sdram.scala 106:17 72:7]
    node _GEN_181 = mux(_T_1, aR, _GEN_159) @[src/main/scala/rv32i/Sdram.scala 106:17 66:22]
    node _GEN_182 = mux(_T_1, refs, _GEN_160) @[src/main/scala/rv32i/Sdram.scala 106:17 80:22]
    node _GEN_183 = mux(_T_1, after, _GEN_162) @[src/main/scala/rv32i/Sdram.scala 106:17 79:22]
    node _GEN_184 = mux(_T_1, baR, _GEN_164) @[src/main/scala/rv32i/Sdram.scala 106:17 67:22]
    node _GEN_185 = mux(_T_1, _GEN_1, _GEN_165) @[src/main/scala/rv32i/Sdram.scala 106:17]
    node _GEN_186 = mux(_T_1, addr, _GEN_166) @[src/main/scala/rv32i/Sdram.scala 106:17 88:18]
    node _GEN_187 = mux(_T_1, wdata, _GEN_167) @[src/main/scala/rv32i/Sdram.scala 106:17 89:18]
    node _GEN_188 = mux(_T_1, wstrb, _GEN_168) @[src/main/scala/rv32i/Sdram.scala 106:17 90:18]
    node _GEN_189 = mux(_T_1, UInt<2>("h3"), _GEN_169) @[src/main/scala/rv32i/Sdram.scala 106:17 74:8]
    node _GEN_190 = mux(_T_1, rdCount, _GEN_170) @[src/main/scala/rv32i/Sdram.scala 106:17 103:24]
    node _GEN_191 = mux(_T_1, lowHalf, _GEN_171) @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
    node _GEN_192 = mux(_T_1, UInt<1>("h0"), _GEN_172) @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
    node _GEN_193 = mux(_T_1, UInt<1>("h0"), _GEN_173) @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
    node _GEN_194 = mux(_T_1, UInt<1>("h0"), _GEN_174) @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
    node _GEN_195 = mux(_T_1, UInt<1>("h0"), _GEN_175) @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
    node _GEN_196 = mux(_T_1, dqOut, _GEN_176) @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
    node _GEN_197 = mux(_T_1, UInt<1>("h0"), _GEN_177) @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
    node _io_pins_csN_T = bits(cmd, 3, 3) @[src/main/scala/rv32i/Sdram.scala 181:23]
    node _io_pins_rasN_T = bits(cmd, 2, 2) @[src/main/scala/rv32i/Sdram.scala 182:23]
    node _io_pins_casN_T = bits(cmd, 1, 1) @[src/main/scala/rv32i/Sdram.scala 183:23]
    node _io_pins_weN_T = bits(cmd, 0, 0) @[src/main/scala/rv32i/Sdram.scala 184:23]
    io_req_rword <= _GEN_192
    io_req_rindex <= _GEN_193
    io_req_rdata <= _GEN_194
    io_req_done <= _GEN_195
    io_pins_a <= aR @[src/main/scala/rv32i/Sdram.scala 185:17]
    io_pins_ba <= baR @[src/main/scala/rv32i/Sdram.scala 186:17]
    io_pins_csN <= _io_pins_csN_T @[src/main/scala/rv32i/Sdram.scala 181:17]
    io_pins_rasN <= _io_pins_rasN_T @[src/main/scala/rv32i/Sdram.scala 182:17]
    io_pins_casN <= _io_pins_casN_T @[src/main/scala/rv32i/Sdram.scala 183:17]
    io_pins_weN <= _io_pins_weN_T @[src/main/scala/rv32i/Sdram.scala 184:17]
    io_pins_cke <= UInt<1>("h1") @[src/main/scala/rv32i/Sdram.scala 187:17]
    io_pins_dqm <= dqmR @[src/main/scala/rv32i/Sdram.scala 188:17]
    io_pins_dqOut <= dqOut @[src/main/scala/rv32i/Sdram.scala 189:17]
    io_pins_dqOe <= dqOe @[src/main/scala/rv32i/Sdram.scala 190:17]
    io_ready <= _io_ready_T_6 @[src/main/scala/rv32i/Sdram.scala 99:17]
    cmd <= mux(reset, UInt<4>("h7"), _GEN_180) @[src/main/scala/rv32i/Sdram.scala 65:{22,22}]
    aR <= mux(reset, UInt<13>("h0"), _GEN_181) @[src/main/scala/rv32i/Sdram.scala 66:{22,22}]
    baR <= mux(reset, UInt<2>("h0"), _GEN_184) @[src/main/scala/rv32i/Sdram.scala 67:{22,22}]
    dqmR <= mux(reset, UInt<2>("h3"), _GEN_189) @[src/main/scala/rv32i/Sdram.scala 68:{22,22}]
    dqOut <= mux(reset, UInt<16>("h0"), _GEN_196) @[src/main/scala/rv32i/Sdram.scala 69:{22,22}]
    dqOe <= mux(reset, UInt<1>("h0"), _GEN_197) @[src/main/scala/rv32i/Sdram.scala 70:{22,22}]
    dqInR <= mux(reset, UInt<1>("h0"), io_pins_dqIn) @[src/main/scala/rv32i/Sdram.scala 71:{22,22,22}]
    state <= mux(reset, UInt<4>("h0"), _GEN_178) @[src/main/scala/rv32i/Sdram.scala 77:{22,22}]
    count <= mux(reset, UInt<16>("h14"), _GEN_179) @[src/main/scala/rv32i/Sdram.scala 78:{22,22}]
    after <= mux(reset, UInt<4>("h4"), _GEN_183) @[src/main/scala/rv32i/Sdram.scala 79:{22,22}]
    refs <= mux(reset, UInt<4>("h0"), _GEN_182) @[src/main/scala/rv32i/Sdram.scala 80:{22,22}]
    refreshCnt <= mux(reset, UInt<8>("ha0"), _GEN_0) @[src/main/scala/rv32i/Sdram.scala 83:{27,27}]
    refreshDue <= mux(reset, UInt<1>("h0"), _GEN_185) @[src/main/scala/rv32i/Sdram.scala 84:{27,27}]
    addr <= _GEN_186
    wdata <= _GEN_187
    wstrb <= _GEN_188
    rdCount <= mux(reset, UInt<4>("h0"), _GEN_190) @[src/main/scala/rv32i/Sdram.scala 103:{24,24}]
    lowHalf <= _GEN_191

  module SdramArbiter :
    input clock : Clock
    input reset : UInt<1>
    input io_d_valid : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_d_write : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_d_addr : UInt<25> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_d_wdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_d_wstrb : UInt<4> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_d_rword : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_d_rindex : UInt<2> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_d_rdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_d_done : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_i_valid : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_i_write : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_i_addr : UInt<25> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_i_wdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_i_wstrb : UInt<4> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_i_rword : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_i_rindex : UInt<2> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_i_rdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_i_done : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_out_valid : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_out_write : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_out_addr : UInt<25> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_out_wdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 328:14]
    output io_out_wstrb : UInt<4> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_out_rword : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_out_rindex : UInt<2> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_out_rdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 328:14]
    input io_out_done : UInt<1> @[src/main/scala/rv32i/Sdram.scala 328:14]

    reg owner : UInt<2>, clock with :
      reset => (UInt<1>("h0"), owner) @[src/main/scala/rv32i/Sdram.scala 333:22]
    node _pickD_T = eq(owner, UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 334:21]
    node _pickD_T_1 = eq(owner, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 334:39]
    node _pickD_T_2 = and(_pickD_T_1, io_d_valid) @[src/main/scala/rv32i/Sdram.scala 334:47]
    node pickD = or(_pickD_T, _pickD_T_2) @[src/main/scala/rv32i/Sdram.scala 334:29]
    node _pickI_T = eq(owner, UInt<2>("h2")) @[src/main/scala/rv32i/Sdram.scala 335:21]
    node _pickI_T_1 = eq(owner, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 335:39]
    node _pickI_T_2 = eq(io_d_valid, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 335:50]
    node _pickI_T_3 = and(_pickI_T_1, _pickI_T_2) @[src/main/scala/rv32i/Sdram.scala 335:47]
    node _pickI_T_4 = and(_pickI_T_3, io_i_valid) @[src/main/scala/rv32i/Sdram.scala 335:62]
    node pickI = or(_pickI_T, _pickI_T_4) @[src/main/scala/rv32i/Sdram.scala 335:29]
    node _T = eq(owner, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 336:14]
    node _GEN_0 = mux(io_i_valid, UInt<2>("h2"), owner) @[src/main/scala/rv32i/Sdram.scala 333:22 336:{80,88}]
    node _GEN_1 = mux(io_d_valid, UInt<1>("h1"), _GEN_0) @[src/main/scala/rv32i/Sdram.scala 336:{42,50}]
    node _GEN_2 = mux(_T, _GEN_1, owner) @[src/main/scala/rv32i/Sdram.scala 333:22 336:23]
    node _GEN_3 = mux(io_out_done, UInt<1>("h0"), _GEN_2) @[src/main/scala/rv32i/Sdram.scala 337:{21,29}]
    node _io_out_valid_T = mux(pickI, io_i_valid, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 338:45]
    node _io_out_valid_T_1 = mux(pickD, io_d_valid, _io_out_valid_T) @[src/main/scala/rv32i/Sdram.scala 338:22]
    node _io_out_write_T = mux(pickD, io_d_write, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 339:22]
    node _io_out_addr_T = mux(pickD, io_d_addr, io_i_addr) @[src/main/scala/rv32i/Sdram.scala 340:22]
    node _io_d_rword_T = and(io_out_rword, pickD) @[src/main/scala/rv32i/Sdram.scala 344:30]
    node _io_d_done_T = and(io_out_done, pickD) @[src/main/scala/rv32i/Sdram.scala 347:29]
    node _io_i_rword_T = and(io_out_rword, pickI) @[src/main/scala/rv32i/Sdram.scala 344:30]
    node _io_i_done_T = and(io_out_done, pickI) @[src/main/scala/rv32i/Sdram.scala 347:29]
    io_d_rword <= _io_d_rword_T @[src/main/scala/rv32i/Sdram.scala 344:14]
    io_d_rindex <= io_out_rindex @[src/main/scala/rv32i/Sdram.scala 345:14]
    io_d_rdata <= io_out_rdata @[src/main/scala/rv32i/Sdram.scala 346:14]
    io_d_done <= _io_d_done_T @[src/main/scala/rv32i/Sdram.scala 347:14]
    io_i_rword <= _io_i_rword_T @[src/main/scala/rv32i/Sdram.scala 344:14]
    io_i_rindex <= io_out_rindex @[src/main/scala/rv32i/Sdram.scala 345:14]
    io_i_rdata <= io_out_rdata @[src/main/scala/rv32i/Sdram.scala 346:14]
    io_i_done <= _io_i_done_T @[src/main/scala/rv32i/Sdram.scala 347:14]
    io_out_valid <= _io_out_valid_T_1 @[src/main/scala/rv32i/Sdram.scala 338:16]
    io_out_write <= _io_out_write_T @[src/main/scala/rv32i/Sdram.scala 339:16]
    io_out_addr <= _io_out_addr_T @[src/main/scala/rv32i/Sdram.scala 340:16]
    io_out_wdata <= io_d_wdata @[src/main/scala/rv32i/Sdram.scala 341:16]
    io_out_wstrb <= io_d_wstrb @[src/main/scala/rv32i/Sdram.scala 342:16]
    owner <= mux(reset, UInt<2>("h0"), _GEN_3) @[src/main/scala/rv32i/Sdram.scala 333:{22,22}]

  module LineCache :
    input clock : Clock
    input reset : UInt<1>
    input io_en : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_addr : UInt<25> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_nextAddr : UInt<25> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_write : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_wdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_wstrb : UInt<4> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_ready : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_rdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_mem_valid : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_mem_write : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_mem_addr : UInt<25> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_mem_wdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_mem_wstrb : UInt<4> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_mem_rword : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_mem_rindex : UInt<2> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_mem_rdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_mem_done : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]

    mem tags : @[src/main/scala/rv32i/Sdram.scala 238:25]
      data-type => UInt<18>
      depth => 16
      read-latency => 1
      write-latency => 1
      reader => tagOut
      writer => MPORT
      read-under-write => undefined
    mem data_0 : @[src/main/scala/rv32i/Sdram.scala 239:25]
      data-type => UInt<8>
      depth => 64
      read-latency => 1
      write-latency => 1
      reader => dataOut
      writer => MPORT_1
      read-under-write => undefined
    mem data_1 : @[src/main/scala/rv32i/Sdram.scala 239:25]
      data-type => UInt<8>
      depth => 64
      read-latency => 1
      write-latency => 1
      reader => dataOut
      writer => MPORT_1
      read-under-write => undefined
    mem data_2 : @[src/main/scala/rv32i/Sdram.scala 239:25]
      data-type => UInt<8>
      depth => 64
      read-latency => 1
      write-latency => 1
      reader => dataOut
      writer => MPORT_1
      read-under-write => undefined
    mem data_3 : @[src/main/scala/rv32i/Sdram.scala 239:25]
      data-type => UInt<8>
      depth => 64
      read-latency => 1
      write-latency => 1
      reader => dataOut
      writer => MPORT_1
      read-under-write => undefined
    reg clearing : UInt<1>, clock with :
      reset => (UInt<1>("h0"), clearing) @[src/main/scala/rv32i/Sdram.scala 242:25]
    reg clearIdx : UInt<4>, clock with :
      reset => (UInt<1>("h0"), clearIdx) @[src/main/scala/rv32i/Sdram.scala 243:25]
    reg state : UInt<2>, clock with :
      reset => (UInt<1>("h0"), state) @[src/main/scala/rv32i/Sdram.scala 246:22]
    reg refillLine : UInt<21>, clock with :
      reset => (UInt<1>("h0"), refillLine) @[src/main/scala/rv32i/Sdram.scala 251:23]
    node _T_1 = eq(UInt<2>("h0"), state) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _T_2 = eq(UInt<2>("h1"), state) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_49 = mux(io_mem_done, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 305:27 306:16 254:27]
    node _GEN_71 = mux(_T_2, _GEN_49, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 280:19 254:27]
    node _GEN_92 = mux(_T_1, UInt<1>("h0"), _GEN_71) @[src/main/scala/rv32i/Sdram.scala 280:19 254:27]
    node _GEN_97 = mux(clearing, UInt<1>("h1"), _GEN_92) @[src/main/scala/rv32i/Sdram.scala 275:18 276:10]
    node wTag = _GEN_97 @[src/main/scala/rv32i/Sdram.scala 254:27]
    node _wTagIdx_T = bits(refillLine, 3, 0) @[src/main/scala/rv32i/Sdram.scala 306:48]
    node _GEN_50 = mux(io_mem_done, _wTagIdx_T, UInt<4>("h0")) @[src/main/scala/rv32i/Sdram.scala 305:27 306:35 254:63]
    node _GEN_72 = mux(_T_2, _GEN_50, UInt<4>("h0")) @[src/main/scala/rv32i/Sdram.scala 280:19 254:63]
    node _GEN_93 = mux(_T_1, UInt<4>("h0"), _GEN_72) @[src/main/scala/rv32i/Sdram.scala 280:19 254:63]
    node _GEN_98 = mux(clearing, clearIdx, _GEN_93) @[src/main/scala/rv32i/Sdram.scala 275:18 276:29]
    node wTagIdx = _GEN_98 @[src/main/scala/rv32i/Sdram.scala 254:63]
    node _GEN_0 = validif(wTag, wTagIdx) @[src/main/scala/rv32i/Sdram.scala 257:14]
    node _GEN_1 = validif(wTag, clock) @[src/main/scala/rv32i/Sdram.scala 257:14]
    node _GEN_2 = mux(wTag, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 257:14 238:25]
    node _GEN_3 = validif(wTag, UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 257:14]
    node _wTagVal_T = bits(refillLine, 20, 4) @[src/main/scala/rv32i/Sdram.scala 306:101]
    node _wTagVal_T_1 = cat(UInt<1>("h1"), _wTagVal_T) @[src/main/scala/rv32i/Sdram.scala 306:80]
    node _GEN_51 = mux(io_mem_done, _wTagVal_T_1, UInt<18>("h0")) @[src/main/scala/rv32i/Sdram.scala 254:106 305:27 306:74]
    node _GEN_73 = mux(_T_2, _GEN_51, UInt<18>("h0")) @[src/main/scala/rv32i/Sdram.scala 254:106 280:19]
    node _GEN_94 = mux(_T_1, UInt<18>("h0"), _GEN_73) @[src/main/scala/rv32i/Sdram.scala 254:106 280:19]
    node _GEN_99 = mux(clearing, UInt<1>("h0"), _GEN_94) @[src/main/scala/rv32i/Sdram.scala 275:18 276:50]
    node wTagVal = _GEN_99 @[src/main/scala/rv32i/Sdram.scala 254:106]
    node _GEN_4 = validif(wTag, wTagVal) @[src/main/scala/rv32i/Sdram.scala 257:14]
    node _wDataMask_WIRE_0 = UInt<1>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{98,98}]
    node _WIRE_1_0 = UInt<1>("h1") @[src/main/scala/rv32i/Sdram.scala 303:{31,31}]
    node _GEN_45 = mux(io_mem_rword, _WIRE_1_0, _wDataMask_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 300:28 303:21 256:90]
    node _GEN_67 = mux(_T_2, _GEN_45, _wDataMask_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_88 = mux(_T_1, _wDataMask_WIRE_0, _GEN_67) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_112 = mux(clearing, _wDataMask_WIRE_0, _GEN_88) @[src/main/scala/rv32i/Sdram.scala 275:18 256:90]
    node wDataMask_0 = _GEN_112 @[src/main/scala/rv32i/Sdram.scala 256:90]
    node _wDataVal_WIRE_0 = UInt<8>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{37,37}]
    node _T_3 = bits(io_mem_rdata, 7, 0) @[src/main/scala/rv32i/Sdram.scala 302:64]
    node _WIRE__0 = _T_3 @[src/main/scala/rv32i/Sdram.scala 302:{30,30}]
    node _GEN_41 = mux(io_mem_rword, _WIRE__0, _wDataVal_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
    node _GEN_63 = mux(_T_2, _GEN_41, _wDataVal_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_84 = mux(_T_1, _wDataVal_WIRE_0, _GEN_63) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_108 = mux(clearing, _wDataVal_WIRE_0, _GEN_84) @[src/main/scala/rv32i/Sdram.scala 275:18 256:29]
    node wDataVal_0 = _GEN_108 @[src/main/scala/rv32i/Sdram.scala 256:29]
    node _GEN_5 = validif(wDataMask_0, wDataVal_0)
    node _GEN_6 = mux(wDataMask_0, UInt<1>("h1"), UInt<1>("h0"))
    node _wDataMask_WIRE_1 = UInt<1>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{98,98}]
    node _WIRE_1_1 = UInt<1>("h1") @[src/main/scala/rv32i/Sdram.scala 303:{31,31}]
    node _GEN_46 = mux(io_mem_rword, _WIRE_1_1, _wDataMask_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 300:28 303:21 256:90]
    node _GEN_68 = mux(_T_2, _GEN_46, _wDataMask_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_89 = mux(_T_1, _wDataMask_WIRE_1, _GEN_68) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_113 = mux(clearing, _wDataMask_WIRE_1, _GEN_89) @[src/main/scala/rv32i/Sdram.scala 275:18 256:90]
    node wDataMask_1 = _GEN_113 @[src/main/scala/rv32i/Sdram.scala 256:90]
    node _wDataVal_WIRE_1 = UInt<8>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{37,37}]
    node _T_4 = bits(io_mem_rdata, 15, 8) @[src/main/scala/rv32i/Sdram.scala 302:64]
    node _WIRE__1 = _T_4 @[src/main/scala/rv32i/Sdram.scala 302:{30,30}]
    node _GEN_42 = mux(io_mem_rword, _WIRE__1, _wDataVal_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
    node _GEN_64 = mux(_T_2, _GEN_42, _wDataVal_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_85 = mux(_T_1, _wDataVal_WIRE_1, _GEN_64) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_109 = mux(clearing, _wDataVal_WIRE_1, _GEN_85) @[src/main/scala/rv32i/Sdram.scala 275:18 256:29]
    node wDataVal_1 = _GEN_109 @[src/main/scala/rv32i/Sdram.scala 256:29]
    node _GEN_7 = validif(wDataMask_1, wDataVal_1)
    node _GEN_8 = mux(wDataMask_1, UInt<1>("h1"), UInt<1>("h0"))
    node _wDataMask_WIRE_2 = UInt<1>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{98,98}]
    node _WIRE_1_2 = UInt<1>("h1") @[src/main/scala/rv32i/Sdram.scala 303:{31,31}]
    node _GEN_47 = mux(io_mem_rword, _WIRE_1_2, _wDataMask_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 300:28 303:21 256:90]
    node _GEN_69 = mux(_T_2, _GEN_47, _wDataMask_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_90 = mux(_T_1, _wDataMask_WIRE_2, _GEN_69) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_114 = mux(clearing, _wDataMask_WIRE_2, _GEN_90) @[src/main/scala/rv32i/Sdram.scala 275:18 256:90]
    node wDataMask_2 = _GEN_114 @[src/main/scala/rv32i/Sdram.scala 256:90]
    node _wDataVal_WIRE_2 = UInt<8>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{37,37}]
    node _T_5 = bits(io_mem_rdata, 23, 16) @[src/main/scala/rv32i/Sdram.scala 302:64]
    node _WIRE__2 = _T_5 @[src/main/scala/rv32i/Sdram.scala 302:{30,30}]
    node _GEN_43 = mux(io_mem_rword, _WIRE__2, _wDataVal_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
    node _GEN_65 = mux(_T_2, _GEN_43, _wDataVal_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_86 = mux(_T_1, _wDataVal_WIRE_2, _GEN_65) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_110 = mux(clearing, _wDataVal_WIRE_2, _GEN_86) @[src/main/scala/rv32i/Sdram.scala 275:18 256:29]
    node wDataVal_2 = _GEN_110 @[src/main/scala/rv32i/Sdram.scala 256:29]
    node _GEN_9 = validif(wDataMask_2, wDataVal_2)
    node _GEN_10 = mux(wDataMask_2, UInt<1>("h1"), UInt<1>("h0"))
    node _wDataMask_WIRE_3 = UInt<1>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{98,98}]
    node _WIRE_1_3 = UInt<1>("h1") @[src/main/scala/rv32i/Sdram.scala 303:{31,31}]
    node _GEN_48 = mux(io_mem_rword, _WIRE_1_3, _wDataMask_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 300:28 303:21 256:90]
    node _GEN_70 = mux(_T_2, _GEN_48, _wDataMask_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_91 = mux(_T_1, _wDataMask_WIRE_3, _GEN_70) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_115 = mux(clearing, _wDataMask_WIRE_3, _GEN_91) @[src/main/scala/rv32i/Sdram.scala 275:18 256:90]
    node wDataMask_3 = _GEN_115 @[src/main/scala/rv32i/Sdram.scala 256:90]
    node _wDataVal_WIRE_3 = UInt<8>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{37,37}]
    node _T_6 = bits(io_mem_rdata, 31, 24) @[src/main/scala/rv32i/Sdram.scala 302:64]
    node _WIRE__3 = _T_6 @[src/main/scala/rv32i/Sdram.scala 302:{30,30}]
    node _GEN_44 = mux(io_mem_rword, _WIRE__3, _wDataVal_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
    node _GEN_66 = mux(_T_2, _GEN_44, _wDataVal_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_87 = mux(_T_1, _wDataVal_WIRE_3, _GEN_66) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_111 = mux(clearing, _wDataVal_WIRE_3, _GEN_87) @[src/main/scala/rv32i/Sdram.scala 275:18 256:29]
    node wDataVal_3 = _GEN_111 @[src/main/scala/rv32i/Sdram.scala 256:29]
    node _GEN_11 = validif(wDataMask_3, wDataVal_3)
    node _GEN_12 = mux(wDataMask_3, UInt<1>("h1"), UInt<1>("h0"))
    node _GEN_39 = mux(io_mem_rword, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 300:28 301:17 255:27]
    node _GEN_61 = mux(_T_2, _GEN_39, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 280:19 255:27]
    node _GEN_82 = mux(_T_1, UInt<1>("h0"), _GEN_61) @[src/main/scala/rv32i/Sdram.scala 280:19 255:27]
    node _GEN_106 = mux(clearing, UInt<1>("h0"), _GEN_82) @[src/main/scala/rv32i/Sdram.scala 275:18 255:27]
    node wData = _GEN_106 @[src/main/scala/rv32i/Sdram.scala 255:27]
    node _wDataIdx_T = bits(refillLine, 3, 0) @[src/main/scala/rv32i/Sdram.scala 301:54]
    node _wDataIdx_T_1 = cat(_wDataIdx_T, io_mem_rindex) @[src/main/scala/rv32i/Sdram.scala 301:43]
    node _GEN_40 = mux(io_mem_rword, _wDataIdx_T_1, UInt<6>("h0")) @[src/main/scala/rv32i/Sdram.scala 300:28 301:37 255:64]
    node _GEN_62 = mux(_T_2, _GEN_40, UInt<6>("h0")) @[src/main/scala/rv32i/Sdram.scala 280:19 255:64]
    node _GEN_83 = mux(_T_1, UInt<6>("h0"), _GEN_62) @[src/main/scala/rv32i/Sdram.scala 280:19 255:64]
    node _GEN_107 = mux(clearing, UInt<6>("h0"), _GEN_83) @[src/main/scala/rv32i/Sdram.scala 275:18 255:64]
    node wDataIdx = _GEN_107 @[src/main/scala/rv32i/Sdram.scala 255:64]
    node _GEN_13 = validif(wData, wDataIdx) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_14 = validif(wData, clock) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_15 = mux(wData, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 258:15 239:25]
    node _GEN_16 = validif(wData, _GEN_6) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_17 = validif(wData, _GEN_8) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_18 = validif(wData, _GEN_10) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_19 = validif(wData, _GEN_12) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_20 = validif(wData, _GEN_5) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_21 = validif(wData, _GEN_7) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_22 = validif(wData, _GEN_9) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_23 = validif(wData, _GEN_11) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _tagOut_T = bits(io_nextAddr, 7, 4) @[src/main/scala/rv32i/Sdram.scala 234:38]
    node _GEN_24 = validif(UInt<1>("h1"), _tagOut_T) @[src/main/scala/rv32i/Sdram.scala 261:{26,26}]
    node _tagOut_WIRE = _GEN_24 @[src/main/scala/rv32i/Sdram.scala 261:26]
    node _tagOut_T_1 = or(_tagOut_WIRE, UInt<4>("h0")) @[src/main/scala/rv32i/Sdram.scala 261:26]
    node _tagOut_T_2 = bits(_tagOut_T_1, 3, 0) @[src/main/scala/rv32i/Sdram.scala 261:26]
    node _GEN_25 = mux(UInt<1>("h1"), UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 238:25 261:{26,26}]
    node _GEN_26 = validif(UInt<1>("h1"), _tagOut_T_2) @[src/main/scala/rv32i/Sdram.scala 261:{26,26}]
    node _GEN_27 = validif(UInt<1>("h1"), clock) @[src/main/scala/rv32i/Sdram.scala 261:{26,26}]
    node _dataOut_T = bits(io_nextAddr, 7, 2) @[src/main/scala/rv32i/Sdram.scala 235:38]
    node _GEN_28 = validif(UInt<1>("h1"), _dataOut_T) @[src/main/scala/rv32i/Sdram.scala 262:{26,26}]
    node _dataOut_WIRE = _GEN_28 @[src/main/scala/rv32i/Sdram.scala 262:26]
    node _dataOut_T_1 = or(_dataOut_WIRE, UInt<6>("h0")) @[src/main/scala/rv32i/Sdram.scala 262:26]
    node _dataOut_T_2 = bits(_dataOut_T_1, 5, 0) @[src/main/scala/rv32i/Sdram.scala 262:26]
    node _GEN_29 = validif(UInt<1>("h1"), _dataOut_T_2) @[src/main/scala/rv32i/Sdram.scala 262:{26,26}]
    node _readAt_T = bits(io_nextAddr, 24, 2) @[src/main/scala/rv32i/Sdram.scala 263:36]
    reg readAt : UInt<23>, clock with :
      reset => (UInt<1>("h0"), readAt) @[src/main/scala/rv32i/Sdram.scala 263:24]
    node _trusted_T = or(wTag, wData) @[src/main/scala/rv32i/Sdram.scala 264:32]
    node _trusted_T_1 = or(_trusted_T, clearing) @[src/main/scala/rv32i/Sdram.scala 264:41]
    node _trusted_T_2 = eq(_trusted_T_1, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 264:25]
    reg trusted_REG : UInt<1>, clock with :
      reset => (UInt<1>("h0"), trusted_REG) @[src/main/scala/rv32i/Sdram.scala 264:24]
    node _trusted_T_3 = bits(io_addr, 24, 2) @[src/main/scala/rv32i/Sdram.scala 264:85]
    node _trusted_T_4 = eq(readAt, _trusted_T_3) @[src/main/scala/rv32i/Sdram.scala 264:74]
    node trusted = and(trusted_REG, _trusted_T_4) @[src/main/scala/rv32i/Sdram.scala 264:64]
    node _hit_T = bits(tags.tagOut.data, 17, 17) @[src/main/scala/rv32i/Sdram.scala 265:34]
    node _hit_T_1 = and(trusted, _hit_T) @[src/main/scala/rv32i/Sdram.scala 265:25]
    node _hit_T_2 = bits(tags.tagOut.data, 16, 0) @[src/main/scala/rv32i/Sdram.scala 265:53]
    node _hit_T_3 = bits(io_addr, 24, 8) @[src/main/scala/rv32i/Sdram.scala 236:38]
    node _hit_T_4 = eq(_hit_T_2, _hit_T_3) @[src/main/scala/rv32i/Sdram.scala 265:70]
    node hit = and(_hit_T_1, _hit_T_4) @[src/main/scala/rv32i/Sdram.scala 265:44]
    node io_rdata_lo = cat(data_1.dataOut.data, data_0.dataOut.data) @[src/main/scala/rv32i/Sdram.scala 267:23]
    node io_rdata_hi = cat(data_3.dataOut.data, data_2.dataOut.data) @[src/main/scala/rv32i/Sdram.scala 267:23]
    node _io_rdata_T = cat(io_rdata_hi, io_rdata_lo) @[src/main/scala/rv32i/Sdram.scala 267:23]
    node _io_mem_addr_T = cat(refillLine, UInt<4>("h0")) @[src/main/scala/rv32i/Sdram.scala 271:22]
    node _clearIdx_T = add(clearIdx, UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 277:26]
    node _clearIdx_T_1 = tail(_clearIdx_T, 1) @[src/main/scala/rv32i/Sdram.scala 277:26]
    node _T = eq(clearIdx, UInt<4>("hf")) @[src/main/scala/rv32i/Sdram.scala 278:19]
    node _GEN_30 = mux(_T, UInt<1>("h0"), clearing) @[src/main/scala/rv32i/Sdram.scala 242:25 278:{38,49}]
    node _refillLine_T = bits(io_addr, 24, 4) @[src/main/scala/rv32i/Sdram.scala 294:105]
    node _GEN_31 = mux(trusted, UInt<2>("h1"), state) @[src/main/scala/rv32i/Sdram.scala 246:22 294:{64,72}]
    node _GEN_32 = mux(trusted, _refillLine_T, refillLine) @[src/main/scala/rv32i/Sdram.scala 251:23 294:{64,95}]
    node _GEN_33 = mux(hit, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 268:12 294:{23,34}]
    node _GEN_34 = mux(hit, state, _GEN_31) @[src/main/scala/rv32i/Sdram.scala 246:22 294:23]
    node _GEN_35 = mux(hit, refillLine, _GEN_32) @[src/main/scala/rv32i/Sdram.scala 251:23 294:23]
    node _GEN_36 = mux(io_en, _GEN_33, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 268:12 282:21]
    node _GEN_37 = mux(io_en, _GEN_34, state) @[src/main/scala/rv32i/Sdram.scala 282:21 246:22]
    node _GEN_38 = mux(io_en, _GEN_35, refillLine) @[src/main/scala/rv32i/Sdram.scala 282:21 251:23]
    node _GEN_52 = mux(io_mem_done, UInt<2>("h0"), state) @[src/main/scala/rv32i/Sdram.scala 305:27 307:17 246:22]
    node _T_7 = eq(UInt<2>("h2"), state) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _io_mem_addr_T_1 = bits(io_addr, 24, 2) @[src/main/scala/rv32i/Sdram.scala 313:36]
    node _io_mem_addr_T_2 = cat(_io_mem_addr_T_1, UInt<2>("h0")) @[src/main/scala/rv32i/Sdram.scala 313:28]
    node _GEN_53 = mux(io_mem_done, UInt<2>("h3"), state) @[src/main/scala/rv32i/Sdram.scala 246:22 314:{27,35}]
    node _T_8 = eq(UInt<2>("h3"), state) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_54 = mux(_T_8, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 268:12 280:19 317:18]
    node _GEN_55 = mux(_T_8, UInt<2>("h0"), state) @[src/main/scala/rv32i/Sdram.scala 280:19 318:15 246:22]
    node _GEN_56 = mux(_T_7, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 269:16 280:19 311:22]
    node _GEN_57 = mux(_T_7, _io_mem_addr_T_2, _io_mem_addr_T) @[src/main/scala/rv32i/Sdram.scala 271:16 280:19 313:22]
    node _GEN_58 = mux(_T_7, _GEN_53, _GEN_55) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_59 = mux(_T_7, UInt<1>("h0"), _GEN_54) @[src/main/scala/rv32i/Sdram.scala 268:12 280:19]
    node _GEN_60 = mux(_T_2, UInt<1>("h1"), _GEN_56) @[src/main/scala/rv32i/Sdram.scala 280:19 299:22]
    node _GEN_74 = mux(_T_2, _GEN_52, _GEN_58) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_75 = mux(_T_2, UInt<1>("h0"), _GEN_56) @[src/main/scala/rv32i/Sdram.scala 270:16 280:19]
    node _GEN_76 = mux(_T_2, _io_mem_addr_T, _GEN_57) @[src/main/scala/rv32i/Sdram.scala 271:16 280:19]
    node _GEN_77 = mux(_T_2, UInt<1>("h0"), _GEN_59) @[src/main/scala/rv32i/Sdram.scala 268:12 280:19]
    node _GEN_78 = mux(_T_1, _GEN_36, _GEN_77) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_79 = mux(_T_1, _GEN_37, _GEN_74) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_80 = mux(_T_1, _GEN_38, refillLine) @[src/main/scala/rv32i/Sdram.scala 280:19 251:23]
    node _GEN_81 = mux(_T_1, UInt<1>("h0"), _GEN_60) @[src/main/scala/rv32i/Sdram.scala 269:16 280:19]
    node _GEN_95 = mux(_T_1, UInt<1>("h0"), _GEN_75) @[src/main/scala/rv32i/Sdram.scala 270:16 280:19]
    node _GEN_96 = mux(_T_1, _io_mem_addr_T, _GEN_76) @[src/main/scala/rv32i/Sdram.scala 271:16 280:19]
    node _GEN_100 = mux(clearing, _clearIdx_T_1, clearIdx) @[src/main/scala/rv32i/Sdram.scala 275:18 277:14 243:25]
    node _GEN_101 = mux(clearing, _GEN_30, clearing) @[src/main/scala/rv32i/Sdram.scala 275:18 242:25]
    node _GEN_102 = mux(clearing, UInt<1>("h0"), _GEN_78) @[src/main/scala/rv32i/Sdram.scala 268:12 275:18]
    node _GEN_103 = mux(clearing, state, _GEN_79) @[src/main/scala/rv32i/Sdram.scala 275:18 246:22]
    node _GEN_104 = mux(clearing, refillLine, _GEN_80) @[src/main/scala/rv32i/Sdram.scala 275:18 251:23]
    node _GEN_105 = mux(clearing, UInt<1>("h0"), _GEN_81) @[src/main/scala/rv32i/Sdram.scala 269:16 275:18]
    node _GEN_116 = mux(clearing, UInt<1>("h0"), _GEN_95) @[src/main/scala/rv32i/Sdram.scala 270:16 275:18]
    node _GEN_117 = mux(clearing, _io_mem_addr_T, _GEN_96) @[src/main/scala/rv32i/Sdram.scala 271:16 275:18]
    io_ready <= _GEN_102
    io_rdata <= _io_rdata_T @[src/main/scala/rv32i/Sdram.scala 267:12]
    io_mem_valid <= _GEN_105
    io_mem_write <= _GEN_116
    io_mem_addr <= _GEN_117
    io_mem_wdata <= io_wdata @[src/main/scala/rv32i/Sdram.scala 272:16]
    io_mem_wstrb <= io_wstrb @[src/main/scala/rv32i/Sdram.scala 273:16]
    tags.tagOut.addr <= _GEN_26
    tags.tagOut.en <= _GEN_25
    tags.tagOut.clk <= _GEN_27
    tags.MPORT.addr <= _GEN_0
    tags.MPORT.en <= _GEN_2
    tags.MPORT.clk <= _GEN_1
    tags.MPORT.data <= _GEN_4
    tags.MPORT.mask <= _GEN_3
    data_0.dataOut.addr <= _GEN_29
    data_1.dataOut.addr <= _GEN_29
    data_2.dataOut.addr <= _GEN_29
    data_3.dataOut.addr <= _GEN_29
    data_0.dataOut.en <= _GEN_25
    data_1.dataOut.en <= _GEN_25
    data_2.dataOut.en <= _GEN_25
    data_3.dataOut.en <= _GEN_25
    data_0.dataOut.clk <= _GEN_27
    data_1.dataOut.clk <= _GEN_27
    data_2.dataOut.clk <= _GEN_27
    data_3.dataOut.clk <= _GEN_27
    data_0.MPORT_1.addr <= _GEN_13
    data_1.MPORT_1.addr <= _GEN_13
    data_2.MPORT_1.addr <= _GEN_13
    data_3.MPORT_1.addr <= _GEN_13
    data_0.MPORT_1.en <= _GEN_15
    data_1.MPORT_1.en <= _GEN_15
    data_2.MPORT_1.en <= _GEN_15
    data_3.MPORT_1.en <= _GEN_15
    data_0.MPORT_1.clk <= _GEN_14
    data_1.MPORT_1.clk <= _GEN_14
    data_2.MPORT_1.clk <= _GEN_14
    data_3.MPORT_1.clk <= _GEN_14
    data_0.MPORT_1.data <= _GEN_20
    data_1.MPORT_1.data <= _GEN_21
    data_2.MPORT_1.data <= _GEN_22
    data_3.MPORT_1.data <= _GEN_23
    data_0.MPORT_1.mask <= _GEN_16
    data_1.MPORT_1.mask <= _GEN_17
    data_2.MPORT_1.mask <= _GEN_18
    data_3.MPORT_1.mask <= _GEN_19
    clearing <= mux(reset, UInt<1>("h1"), _GEN_101) @[src/main/scala/rv32i/Sdram.scala 242:{25,25}]
    clearIdx <= mux(reset, UInt<4>("h0"), _GEN_100) @[src/main/scala/rv32i/Sdram.scala 243:{25,25}]
    state <= mux(reset, UInt<2>("h0"), _GEN_103) @[src/main/scala/rv32i/Sdram.scala 246:{22,22}]
    refillLine <= _GEN_104
    readAt <= _readAt_T @[src/main/scala/rv32i/Sdram.scala 263:24]
    trusted_REG <= mux(reset, UInt<1>("h0"), _trusted_T_2) @[src/main/scala/rv32i/Sdram.scala 264:{24,24,24}]

  module LineCache_1 :
    input clock : Clock
    input reset : UInt<1>
    input io_en : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_addr : UInt<25> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_nextAddr : UInt<25> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_write : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_wdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_wstrb : UInt<4> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_ready : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_rdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_mem_valid : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_mem_write : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_mem_addr : UInt<25> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_mem_wdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 223:14]
    output io_mem_wstrb : UInt<4> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_mem_rword : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_mem_rindex : UInt<2> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_mem_rdata : UInt<32> @[src/main/scala/rv32i/Sdram.scala 223:14]
    input io_mem_done : UInt<1> @[src/main/scala/rv32i/Sdram.scala 223:14]

    mem tags : @[src/main/scala/rv32i/Sdram.scala 238:25]
      data-type => UInt<18>
      depth => 16
      read-latency => 1
      write-latency => 1
      reader => tagOut
      writer => MPORT
      read-under-write => undefined
    mem data_0 : @[src/main/scala/rv32i/Sdram.scala 239:25]
      data-type => UInt<8>
      depth => 64
      read-latency => 1
      write-latency => 1
      reader => dataOut
      writer => MPORT_1
      read-under-write => undefined
    mem data_1 : @[src/main/scala/rv32i/Sdram.scala 239:25]
      data-type => UInt<8>
      depth => 64
      read-latency => 1
      write-latency => 1
      reader => dataOut
      writer => MPORT_1
      read-under-write => undefined
    mem data_2 : @[src/main/scala/rv32i/Sdram.scala 239:25]
      data-type => UInt<8>
      depth => 64
      read-latency => 1
      write-latency => 1
      reader => dataOut
      writer => MPORT_1
      read-under-write => undefined
    mem data_3 : @[src/main/scala/rv32i/Sdram.scala 239:25]
      data-type => UInt<8>
      depth => 64
      read-latency => 1
      write-latency => 1
      reader => dataOut
      writer => MPORT_1
      read-under-write => undefined
    reg clearing : UInt<1>, clock with :
      reset => (UInt<1>("h0"), clearing) @[src/main/scala/rv32i/Sdram.scala 242:25]
    reg clearIdx : UInt<4>, clock with :
      reset => (UInt<1>("h0"), clearIdx) @[src/main/scala/rv32i/Sdram.scala 243:25]
    reg state : UInt<2>, clock with :
      reset => (UInt<1>("h0"), state) @[src/main/scala/rv32i/Sdram.scala 246:22]
    reg refillLine : UInt<21>, clock with :
      reset => (UInt<1>("h0"), refillLine) @[src/main/scala/rv32i/Sdram.scala 251:23]
    node _T_1 = eq(UInt<2>("h0"), state) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _T_10 = eq(UInt<2>("h1"), state) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_82 = mux(io_mem_done, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 305:27 306:16 254:27]
    node _GEN_104 = mux(_T_10, _GEN_82, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 280:19 254:27]
    node _GEN_125 = mux(_T_1, UInt<1>("h0"), _GEN_104) @[src/main/scala/rv32i/Sdram.scala 280:19 254:27]
    node _GEN_130 = mux(clearing, UInt<1>("h1"), _GEN_125) @[src/main/scala/rv32i/Sdram.scala 275:18 276:10]
    node wTag = _GEN_130 @[src/main/scala/rv32i/Sdram.scala 254:27]
    node _wTagIdx_T = bits(refillLine, 3, 0) @[src/main/scala/rv32i/Sdram.scala 306:48]
    node _GEN_83 = mux(io_mem_done, _wTagIdx_T, UInt<4>("h0")) @[src/main/scala/rv32i/Sdram.scala 305:27 306:35 254:63]
    node _GEN_105 = mux(_T_10, _GEN_83, UInt<4>("h0")) @[src/main/scala/rv32i/Sdram.scala 280:19 254:63]
    node _GEN_126 = mux(_T_1, UInt<4>("h0"), _GEN_105) @[src/main/scala/rv32i/Sdram.scala 280:19 254:63]
    node _GEN_131 = mux(clearing, clearIdx, _GEN_126) @[src/main/scala/rv32i/Sdram.scala 275:18 276:29]
    node wTagIdx = _GEN_131 @[src/main/scala/rv32i/Sdram.scala 254:63]
    node _GEN_0 = validif(wTag, wTagIdx) @[src/main/scala/rv32i/Sdram.scala 257:14]
    node _GEN_1 = validif(wTag, clock) @[src/main/scala/rv32i/Sdram.scala 257:14]
    node _GEN_2 = mux(wTag, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 257:14 238:25]
    node _GEN_3 = validif(wTag, UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 257:14]
    node _wTagVal_T = bits(refillLine, 20, 4) @[src/main/scala/rv32i/Sdram.scala 306:101]
    node _wTagVal_T_1 = cat(UInt<1>("h1"), _wTagVal_T) @[src/main/scala/rv32i/Sdram.scala 306:80]
    node _GEN_84 = mux(io_mem_done, _wTagVal_T_1, UInt<18>("h0")) @[src/main/scala/rv32i/Sdram.scala 254:106 305:27 306:74]
    node _GEN_106 = mux(_T_10, _GEN_84, UInt<18>("h0")) @[src/main/scala/rv32i/Sdram.scala 254:106 280:19]
    node _GEN_127 = mux(_T_1, UInt<18>("h0"), _GEN_106) @[src/main/scala/rv32i/Sdram.scala 254:106 280:19]
    node _GEN_132 = mux(clearing, UInt<1>("h0"), _GEN_127) @[src/main/scala/rv32i/Sdram.scala 275:18 276:50]
    node wTagVal = _GEN_132 @[src/main/scala/rv32i/Sdram.scala 254:106]
    node _GEN_4 = validif(wTag, wTagVal) @[src/main/scala/rv32i/Sdram.scala 257:14]
    node _wDataMask_WIRE_0 = UInt<1>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{98,98}]
    reg trusted_REG : UInt<1>, clock with :
      reset => (UInt<1>("h0"), trusted_REG) @[src/main/scala/rv32i/Sdram.scala 264:24]
    reg readAt : UInt<23>, clock with :
      reset => (UInt<1>("h0"), readAt) @[src/main/scala/rv32i/Sdram.scala 263:24]
    node _trusted_T_3 = bits(io_addr, 24, 2) @[src/main/scala/rv32i/Sdram.scala 264:85]
    node _trusted_T_4 = eq(readAt, _trusted_T_3) @[src/main/scala/rv32i/Sdram.scala 264:74]
    node trusted = and(trusted_REG, _trusted_T_4) @[src/main/scala/rv32i/Sdram.scala 264:64]
    node _hit_T = bits(tags.tagOut.data, 17, 17) @[src/main/scala/rv32i/Sdram.scala 265:34]
    node _hit_T_1 = and(trusted, _hit_T) @[src/main/scala/rv32i/Sdram.scala 265:25]
    node _hit_T_2 = bits(tags.tagOut.data, 16, 0) @[src/main/scala/rv32i/Sdram.scala 265:53]
    node _hit_T_3 = bits(io_addr, 24, 8) @[src/main/scala/rv32i/Sdram.scala 236:38]
    node _hit_T_4 = eq(_hit_T_2, _hit_T_3) @[src/main/scala/rv32i/Sdram.scala 265:70]
    node hit = and(_hit_T_1, _hit_T_4) @[src/main/scala/rv32i/Sdram.scala 265:44]
    node _T_6 = bits(io_wstrb, 0, 0) @[src/main/scala/rv32i/Sdram.scala 289:47]
    node _WIRE_1_0 = _T_6 @[src/main/scala/rv32i/Sdram.scala 289:{37,37}]
    node _GEN_38 = mux(hit, _WIRE_1_0, _wDataMask_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 286:25 289:27 256:90]
    node _GEN_53 = mux(io_write, _GEN_38, _wDataMask_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 284:28 256:90]
    node _GEN_66 = mux(io_en, _GEN_53, _wDataMask_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 282:21 256:90]
    node _WIRE_3_0 = UInt<1>("h1") @[src/main/scala/rv32i/Sdram.scala 303:{31,31}]
    node _GEN_78 = mux(io_mem_rword, _WIRE_3_0, _wDataMask_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 300:28 303:21 256:90]
    node _GEN_100 = mux(_T_10, _GEN_78, _wDataMask_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_118 = mux(_T_1, _GEN_66, _GEN_100) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_142 = mux(clearing, _wDataMask_WIRE_0, _GEN_118) @[src/main/scala/rv32i/Sdram.scala 275:18 256:90]
    node wDataMask_0 = _GEN_142 @[src/main/scala/rv32i/Sdram.scala 256:90]
    node _wDataVal_WIRE_0 = UInt<8>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{37,37}]
    node _T_2 = bits(io_wdata, 7, 0) @[src/main/scala/rv32i/Sdram.scala 288:66]
    node _WIRE__0 = _T_2 @[src/main/scala/rv32i/Sdram.scala 288:{36,36}]
    node _GEN_34 = mux(hit, _WIRE__0, _wDataVal_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 286:25 288:26 256:29]
    node _GEN_49 = mux(io_write, _GEN_34, _wDataVal_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 284:28 256:29]
    node _GEN_62 = mux(io_en, _GEN_49, _wDataVal_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 282:21 256:29]
    node _T_11 = bits(io_mem_rdata, 7, 0) @[src/main/scala/rv32i/Sdram.scala 302:64]
    node _WIRE_2_0 = _T_11 @[src/main/scala/rv32i/Sdram.scala 302:{30,30}]
    node _GEN_74 = mux(io_mem_rword, _WIRE_2_0, _wDataVal_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
    node _GEN_96 = mux(_T_10, _GEN_74, _wDataVal_WIRE_0) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_114 = mux(_T_1, _GEN_62, _GEN_96) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_138 = mux(clearing, _wDataVal_WIRE_0, _GEN_114) @[src/main/scala/rv32i/Sdram.scala 275:18 256:29]
    node wDataVal_0 = _GEN_138 @[src/main/scala/rv32i/Sdram.scala 256:29]
    node _GEN_5 = validif(wDataMask_0, wDataVal_0)
    node _GEN_6 = mux(wDataMask_0, UInt<1>("h1"), UInt<1>("h0"))
    node _wDataMask_WIRE_1 = UInt<1>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{98,98}]
    node _T_7 = bits(io_wstrb, 1, 1) @[src/main/scala/rv32i/Sdram.scala 289:47]
    node _WIRE_1_1 = _T_7 @[src/main/scala/rv32i/Sdram.scala 289:{37,37}]
    node _GEN_39 = mux(hit, _WIRE_1_1, _wDataMask_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 286:25 289:27 256:90]
    node _GEN_54 = mux(io_write, _GEN_39, _wDataMask_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 284:28 256:90]
    node _GEN_67 = mux(io_en, _GEN_54, _wDataMask_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 282:21 256:90]
    node _WIRE_3_1 = UInt<1>("h1") @[src/main/scala/rv32i/Sdram.scala 303:{31,31}]
    node _GEN_79 = mux(io_mem_rword, _WIRE_3_1, _wDataMask_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 300:28 303:21 256:90]
    node _GEN_101 = mux(_T_10, _GEN_79, _wDataMask_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_119 = mux(_T_1, _GEN_67, _GEN_101) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_143 = mux(clearing, _wDataMask_WIRE_1, _GEN_119) @[src/main/scala/rv32i/Sdram.scala 275:18 256:90]
    node wDataMask_1 = _GEN_143 @[src/main/scala/rv32i/Sdram.scala 256:90]
    node _wDataVal_WIRE_1 = UInt<8>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{37,37}]
    node _T_3 = bits(io_wdata, 15, 8) @[src/main/scala/rv32i/Sdram.scala 288:66]
    node _WIRE__1 = _T_3 @[src/main/scala/rv32i/Sdram.scala 288:{36,36}]
    node _GEN_35 = mux(hit, _WIRE__1, _wDataVal_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 286:25 288:26 256:29]
    node _GEN_50 = mux(io_write, _GEN_35, _wDataVal_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 284:28 256:29]
    node _GEN_63 = mux(io_en, _GEN_50, _wDataVal_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 282:21 256:29]
    node _T_12 = bits(io_mem_rdata, 15, 8) @[src/main/scala/rv32i/Sdram.scala 302:64]
    node _WIRE_2_1 = _T_12 @[src/main/scala/rv32i/Sdram.scala 302:{30,30}]
    node _GEN_75 = mux(io_mem_rword, _WIRE_2_1, _wDataVal_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
    node _GEN_97 = mux(_T_10, _GEN_75, _wDataVal_WIRE_1) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_115 = mux(_T_1, _GEN_63, _GEN_97) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_139 = mux(clearing, _wDataVal_WIRE_1, _GEN_115) @[src/main/scala/rv32i/Sdram.scala 275:18 256:29]
    node wDataVal_1 = _GEN_139 @[src/main/scala/rv32i/Sdram.scala 256:29]
    node _GEN_7 = validif(wDataMask_1, wDataVal_1)
    node _GEN_8 = mux(wDataMask_1, UInt<1>("h1"), UInt<1>("h0"))
    node _wDataMask_WIRE_2 = UInt<1>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{98,98}]
    node _T_8 = bits(io_wstrb, 2, 2) @[src/main/scala/rv32i/Sdram.scala 289:47]
    node _WIRE_1_2 = _T_8 @[src/main/scala/rv32i/Sdram.scala 289:{37,37}]
    node _GEN_40 = mux(hit, _WIRE_1_2, _wDataMask_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 286:25 289:27 256:90]
    node _GEN_55 = mux(io_write, _GEN_40, _wDataMask_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 284:28 256:90]
    node _GEN_68 = mux(io_en, _GEN_55, _wDataMask_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 282:21 256:90]
    node _WIRE_3_2 = UInt<1>("h1") @[src/main/scala/rv32i/Sdram.scala 303:{31,31}]
    node _GEN_80 = mux(io_mem_rword, _WIRE_3_2, _wDataMask_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 300:28 303:21 256:90]
    node _GEN_102 = mux(_T_10, _GEN_80, _wDataMask_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_120 = mux(_T_1, _GEN_68, _GEN_102) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_144 = mux(clearing, _wDataMask_WIRE_2, _GEN_120) @[src/main/scala/rv32i/Sdram.scala 275:18 256:90]
    node wDataMask_2 = _GEN_144 @[src/main/scala/rv32i/Sdram.scala 256:90]
    node _wDataVal_WIRE_2 = UInt<8>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{37,37}]
    node _T_4 = bits(io_wdata, 23, 16) @[src/main/scala/rv32i/Sdram.scala 288:66]
    node _WIRE__2 = _T_4 @[src/main/scala/rv32i/Sdram.scala 288:{36,36}]
    node _GEN_36 = mux(hit, _WIRE__2, _wDataVal_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 286:25 288:26 256:29]
    node _GEN_51 = mux(io_write, _GEN_36, _wDataVal_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 284:28 256:29]
    node _GEN_64 = mux(io_en, _GEN_51, _wDataVal_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 282:21 256:29]
    node _T_13 = bits(io_mem_rdata, 23, 16) @[src/main/scala/rv32i/Sdram.scala 302:64]
    node _WIRE_2_2 = _T_13 @[src/main/scala/rv32i/Sdram.scala 302:{30,30}]
    node _GEN_76 = mux(io_mem_rword, _WIRE_2_2, _wDataVal_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
    node _GEN_98 = mux(_T_10, _GEN_76, _wDataVal_WIRE_2) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_116 = mux(_T_1, _GEN_64, _GEN_98) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_140 = mux(clearing, _wDataVal_WIRE_2, _GEN_116) @[src/main/scala/rv32i/Sdram.scala 275:18 256:29]
    node wDataVal_2 = _GEN_140 @[src/main/scala/rv32i/Sdram.scala 256:29]
    node _GEN_9 = validif(wDataMask_2, wDataVal_2)
    node _GEN_10 = mux(wDataMask_2, UInt<1>("h1"), UInt<1>("h0"))
    node _wDataMask_WIRE_3 = UInt<1>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{98,98}]
    node _T_9 = bits(io_wstrb, 3, 3) @[src/main/scala/rv32i/Sdram.scala 289:47]
    node _WIRE_1_3 = _T_9 @[src/main/scala/rv32i/Sdram.scala 289:{37,37}]
    node _GEN_41 = mux(hit, _WIRE_1_3, _wDataMask_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 286:25 289:27 256:90]
    node _GEN_56 = mux(io_write, _GEN_41, _wDataMask_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 284:28 256:90]
    node _GEN_69 = mux(io_en, _GEN_56, _wDataMask_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 282:21 256:90]
    node _WIRE_3_3 = UInt<1>("h1") @[src/main/scala/rv32i/Sdram.scala 303:{31,31}]
    node _GEN_81 = mux(io_mem_rword, _WIRE_3_3, _wDataMask_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 300:28 303:21 256:90]
    node _GEN_103 = mux(_T_10, _GEN_81, _wDataMask_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
    node _GEN_121 = mux(_T_1, _GEN_69, _GEN_103) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_145 = mux(clearing, _wDataMask_WIRE_3, _GEN_121) @[src/main/scala/rv32i/Sdram.scala 275:18 256:90]
    node wDataMask_3 = _GEN_145 @[src/main/scala/rv32i/Sdram.scala 256:90]
    node _wDataVal_WIRE_3 = UInt<8>("h0") @[src/main/scala/rv32i/Sdram.scala 256:{37,37}]
    node _T_5 = bits(io_wdata, 31, 24) @[src/main/scala/rv32i/Sdram.scala 288:66]
    node _WIRE__3 = _T_5 @[src/main/scala/rv32i/Sdram.scala 288:{36,36}]
    node _GEN_37 = mux(hit, _WIRE__3, _wDataVal_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 286:25 288:26 256:29]
    node _GEN_52 = mux(io_write, _GEN_37, _wDataVal_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 284:28 256:29]
    node _GEN_65 = mux(io_en, _GEN_52, _wDataVal_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 282:21 256:29]
    node _T_14 = bits(io_mem_rdata, 31, 24) @[src/main/scala/rv32i/Sdram.scala 302:64]
    node _WIRE_2_3 = _T_14 @[src/main/scala/rv32i/Sdram.scala 302:{30,30}]
    node _GEN_77 = mux(io_mem_rword, _WIRE_2_3, _wDataVal_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
    node _GEN_99 = mux(_T_10, _GEN_77, _wDataVal_WIRE_3) @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
    node _GEN_117 = mux(_T_1, _GEN_65, _GEN_99) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_141 = mux(clearing, _wDataVal_WIRE_3, _GEN_117) @[src/main/scala/rv32i/Sdram.scala 275:18 256:29]
    node wDataVal_3 = _GEN_141 @[src/main/scala/rv32i/Sdram.scala 256:29]
    node _GEN_11 = validif(wDataMask_3, wDataVal_3)
    node _GEN_12 = mux(wDataMask_3, UInt<1>("h1"), UInt<1>("h0"))
    node _GEN_32 = mux(hit, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 286:25 287:23 255:27]
    node _GEN_47 = mux(io_write, _GEN_32, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 255:27 284:28]
    node _GEN_60 = mux(io_en, _GEN_47, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 282:21 255:27]
    node _GEN_72 = mux(io_mem_rword, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 300:28 301:17 255:27]
    node _GEN_94 = mux(_T_10, _GEN_72, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 280:19 255:27]
    node _GEN_112 = mux(_T_1, _GEN_60, _GEN_94) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_136 = mux(clearing, UInt<1>("h0"), _GEN_112) @[src/main/scala/rv32i/Sdram.scala 275:18 255:27]
    node wData = _GEN_136 @[src/main/scala/rv32i/Sdram.scala 255:27]
    node _wDataIdx_T = bits(io_addr, 7, 2) @[src/main/scala/rv32i/Sdram.scala 235:38]
    node _GEN_33 = mux(hit, _wDataIdx_T, UInt<6>("h0")) @[src/main/scala/rv32i/Sdram.scala 286:25 287:43 255:64]
    node _GEN_48 = mux(io_write, _GEN_33, UInt<6>("h0")) @[src/main/scala/rv32i/Sdram.scala 284:28 255:64]
    node _GEN_61 = mux(io_en, _GEN_48, UInt<6>("h0")) @[src/main/scala/rv32i/Sdram.scala 282:21 255:64]
    node _wDataIdx_T_1 = bits(refillLine, 3, 0) @[src/main/scala/rv32i/Sdram.scala 301:54]
    node _wDataIdx_T_2 = cat(_wDataIdx_T_1, io_mem_rindex) @[src/main/scala/rv32i/Sdram.scala 301:43]
    node _GEN_73 = mux(io_mem_rword, _wDataIdx_T_2, UInt<6>("h0")) @[src/main/scala/rv32i/Sdram.scala 300:28 301:37 255:64]
    node _GEN_95 = mux(_T_10, _GEN_73, UInt<6>("h0")) @[src/main/scala/rv32i/Sdram.scala 280:19 255:64]
    node _GEN_113 = mux(_T_1, _GEN_61, _GEN_95) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_137 = mux(clearing, UInt<6>("h0"), _GEN_113) @[src/main/scala/rv32i/Sdram.scala 275:18 255:64]
    node wDataIdx = _GEN_137 @[src/main/scala/rv32i/Sdram.scala 255:64]
    node _GEN_13 = validif(wData, wDataIdx) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_14 = validif(wData, clock) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_15 = mux(wData, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 258:15 239:25]
    node _GEN_16 = validif(wData, _GEN_6) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_17 = validif(wData, _GEN_8) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_18 = validif(wData, _GEN_10) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_19 = validif(wData, _GEN_12) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_20 = validif(wData, _GEN_5) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_21 = validif(wData, _GEN_7) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_22 = validif(wData, _GEN_9) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _GEN_23 = validif(wData, _GEN_11) @[src/main/scala/rv32i/Sdram.scala 258:15]
    node _tagOut_T = bits(io_nextAddr, 7, 4) @[src/main/scala/rv32i/Sdram.scala 234:38]
    node _GEN_24 = validif(UInt<1>("h1"), _tagOut_T) @[src/main/scala/rv32i/Sdram.scala 261:{26,26}]
    node _tagOut_WIRE = _GEN_24 @[src/main/scala/rv32i/Sdram.scala 261:26]
    node _tagOut_T_1 = or(_tagOut_WIRE, UInt<4>("h0")) @[src/main/scala/rv32i/Sdram.scala 261:26]
    node _tagOut_T_2 = bits(_tagOut_T_1, 3, 0) @[src/main/scala/rv32i/Sdram.scala 261:26]
    node _GEN_25 = mux(UInt<1>("h1"), UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 238:25 261:{26,26}]
    node _GEN_26 = validif(UInt<1>("h1"), _tagOut_T_2) @[src/main/scala/rv32i/Sdram.scala 261:{26,26}]
    node _GEN_27 = validif(UInt<1>("h1"), clock) @[src/main/scala/rv32i/Sdram.scala 261:{26,26}]
    node _dataOut_T = bits(io_nextAddr, 7, 2) @[src/main/scala/rv32i/Sdram.scala 235:38]
    node _GEN_28 = validif(UInt<1>("h1"), _dataOut_T) @[src/main/scala/rv32i/Sdram.scala 262:{26,26}]
    node _dataOut_WIRE = _GEN_28 @[src/main/scala/rv32i/Sdram.scala 262:26]
    node _dataOut_T_1 = or(_dataOut_WIRE, UInt<6>("h0")) @[src/main/scala/rv32i/Sdram.scala 262:26]
    node _dataOut_T_2 = bits(_dataOut_T_1, 5, 0) @[src/main/scala/rv32i/Sdram.scala 262:26]
    node _GEN_29 = validif(UInt<1>("h1"), _dataOut_T_2) @[src/main/scala/rv32i/Sdram.scala 262:{26,26}]
    node _readAt_T = bits(io_nextAddr, 24, 2) @[src/main/scala/rv32i/Sdram.scala 263:36]
    node _trusted_T = or(wTag, wData) @[src/main/scala/rv32i/Sdram.scala 264:32]
    node _trusted_T_1 = or(_trusted_T, clearing) @[src/main/scala/rv32i/Sdram.scala 264:41]
    node _trusted_T_2 = eq(_trusted_T_1, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 264:25]
    node io_rdata_lo = cat(data_1.dataOut.data, data_0.dataOut.data) @[src/main/scala/rv32i/Sdram.scala 267:23]
    node io_rdata_hi = cat(data_3.dataOut.data, data_2.dataOut.data) @[src/main/scala/rv32i/Sdram.scala 267:23]
    node _io_rdata_T = cat(io_rdata_hi, io_rdata_lo) @[src/main/scala/rv32i/Sdram.scala 267:23]
    node _io_mem_addr_T = cat(refillLine, UInt<4>("h0")) @[src/main/scala/rv32i/Sdram.scala 271:22]
    node _clearIdx_T = add(clearIdx, UInt<1>("h1")) @[src/main/scala/rv32i/Sdram.scala 277:26]
    node _clearIdx_T_1 = tail(_clearIdx_T, 1) @[src/main/scala/rv32i/Sdram.scala 277:26]
    node _T = eq(clearIdx, UInt<4>("hf")) @[src/main/scala/rv32i/Sdram.scala 278:19]
    node _GEN_30 = mux(_T, UInt<1>("h0"), clearing) @[src/main/scala/rv32i/Sdram.scala 242:25 278:{38,49}]
    node _GEN_31 = mux(trusted, UInt<2>("h2"), state) @[src/main/scala/rv32i/Sdram.scala 246:22 285:{29,37}]
    node _refillLine_T = bits(io_addr, 24, 4) @[src/main/scala/rv32i/Sdram.scala 292:74]
    node _GEN_42 = mux(trusted, UInt<2>("h1"), state) @[src/main/scala/rv32i/Sdram.scala 246:22 292:{33,41}]
    node _GEN_43 = mux(trusted, _refillLine_T, refillLine) @[src/main/scala/rv32i/Sdram.scala 251:23 292:{33,64}]
    node _GEN_44 = mux(hit, state, _GEN_42) @[src/main/scala/rv32i/Sdram.scala 246:22 291:29]
    node _GEN_45 = mux(hit, refillLine, _GEN_43) @[src/main/scala/rv32i/Sdram.scala 251:23 291:29]
    node _GEN_46 = mux(io_write, _GEN_31, _GEN_44) @[src/main/scala/rv32i/Sdram.scala 284:28]
    node _GEN_57 = mux(io_write, UInt<1>("h0"), _GEN_32) @[src/main/scala/rv32i/Sdram.scala 268:12 284:28]
    node _GEN_58 = mux(io_write, refillLine, _GEN_45) @[src/main/scala/rv32i/Sdram.scala 251:23 284:28]
    node _GEN_59 = mux(io_en, _GEN_46, state) @[src/main/scala/rv32i/Sdram.scala 282:21 246:22]
    node _GEN_70 = mux(io_en, _GEN_57, UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 268:12 282:21]
    node _GEN_71 = mux(io_en, _GEN_58, refillLine) @[src/main/scala/rv32i/Sdram.scala 282:21 251:23]
    node _GEN_85 = mux(io_mem_done, UInt<2>("h0"), state) @[src/main/scala/rv32i/Sdram.scala 305:27 307:17 246:22]
    node _T_15 = eq(UInt<2>("h2"), state) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _io_mem_addr_T_1 = bits(io_addr, 24, 2) @[src/main/scala/rv32i/Sdram.scala 313:36]
    node _io_mem_addr_T_2 = cat(_io_mem_addr_T_1, UInt<2>("h0")) @[src/main/scala/rv32i/Sdram.scala 313:28]
    node _GEN_86 = mux(io_mem_done, UInt<2>("h3"), state) @[src/main/scala/rv32i/Sdram.scala 246:22 314:{27,35}]
    node _T_16 = eq(UInt<2>("h3"), state) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_87 = mux(_T_16, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 268:12 280:19 317:18]
    node _GEN_88 = mux(_T_16, UInt<2>("h0"), state) @[src/main/scala/rv32i/Sdram.scala 280:19 318:15 246:22]
    node _GEN_89 = mux(_T_15, UInt<1>("h1"), UInt<1>("h0")) @[src/main/scala/rv32i/Sdram.scala 269:16 280:19 311:22]
    node _GEN_90 = mux(_T_15, _io_mem_addr_T_2, _io_mem_addr_T) @[src/main/scala/rv32i/Sdram.scala 271:16 280:19 313:22]
    node _GEN_91 = mux(_T_15, _GEN_86, _GEN_88) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_92 = mux(_T_15, UInt<1>("h0"), _GEN_87) @[src/main/scala/rv32i/Sdram.scala 268:12 280:19]
    node _GEN_93 = mux(_T_10, UInt<1>("h1"), _GEN_89) @[src/main/scala/rv32i/Sdram.scala 280:19 299:22]
    node _GEN_107 = mux(_T_10, _GEN_85, _GEN_91) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_108 = mux(_T_10, UInt<1>("h0"), _GEN_89) @[src/main/scala/rv32i/Sdram.scala 270:16 280:19]
    node _GEN_109 = mux(_T_10, _io_mem_addr_T, _GEN_90) @[src/main/scala/rv32i/Sdram.scala 271:16 280:19]
    node _GEN_110 = mux(_T_10, UInt<1>("h0"), _GEN_92) @[src/main/scala/rv32i/Sdram.scala 268:12 280:19]
    node _GEN_111 = mux(_T_1, _GEN_59, _GEN_107) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_122 = mux(_T_1, _GEN_70, _GEN_110) @[src/main/scala/rv32i/Sdram.scala 280:19]
    node _GEN_123 = mux(_T_1, _GEN_71, refillLine) @[src/main/scala/rv32i/Sdram.scala 280:19 251:23]
    node _GEN_124 = mux(_T_1, UInt<1>("h0"), _GEN_93) @[src/main/scala/rv32i/Sdram.scala 269:16 280:19]
    node _GEN_128 = mux(_T_1, UInt<1>("h0"), _GEN_108) @[src/main/scala/rv32i/Sdram.scala 270:16 280:19]
    node _GEN_129 = mux(_T_1, _io_mem_addr_T, _GEN_109) @[src/main/scala/rv32i/Sdram.scala 271:16 280:19]
    node _GEN_133 = mux(clearing, _clearIdx_T_1, clearIdx) @[src/main/scala/rv32i/Sdram.scala 275:18 277:14 243:25]
    node _GEN_134 = mux(clearing, _GEN_30, clearing) @[src/main/scala/rv32i/Sdram.scala 275:18 242:25]
    node _GEN_135 = mux(clearing, state, _GEN_111) @[src/main/scala/rv32i/Sdram.scala 275:18 246:22]
    node _GEN_146 = mux(clearing, UInt<1>("h0"), _GEN_122) @[src/main/scala/rv32i/Sdram.scala 268:12 275:18]
    node _GEN_147 = mux(clearing, refillLine, _GEN_123) @[src/main/scala/rv32i/Sdram.scala 275:18 251:23]
    node _GEN_148 = mux(clearing, UInt<1>("h0"), _GEN_124) @[src/main/scala/rv32i/Sdram.scala 269:16 275:18]
    node _GEN_149 = mux(clearing, UInt<1>("h0"), _GEN_128) @[src/main/scala/rv32i/Sdram.scala 270:16 275:18]
    node _GEN_150 = mux(clearing, _io_mem_addr_T, _GEN_129) @[src/main/scala/rv32i/Sdram.scala 271:16 275:18]
    io_ready <= _GEN_146
    io_rdata <= _io_rdata_T @[src/main/scala/rv32i/Sdram.scala 267:12]
    io_mem_valid <= _GEN_148
    io_mem_write <= _GEN_149
    io_mem_addr <= _GEN_150
    io_mem_wdata <= io_wdata @[src/main/scala/rv32i/Sdram.scala 272:16]
    io_mem_wstrb <= io_wstrb @[src/main/scala/rv32i/Sdram.scala 273:16]
    tags.tagOut.addr <= _GEN_26
    tags.tagOut.en <= _GEN_25
    tags.tagOut.clk <= _GEN_27
    tags.MPORT.addr <= _GEN_0
    tags.MPORT.en <= _GEN_2
    tags.MPORT.clk <= _GEN_1
    tags.MPORT.data <= _GEN_4
    tags.MPORT.mask <= _GEN_3
    data_0.dataOut.addr <= _GEN_29
    data_1.dataOut.addr <= _GEN_29
    data_2.dataOut.addr <= _GEN_29
    data_3.dataOut.addr <= _GEN_29
    data_0.dataOut.en <= _GEN_25
    data_1.dataOut.en <= _GEN_25
    data_2.dataOut.en <= _GEN_25
    data_3.dataOut.en <= _GEN_25
    data_0.dataOut.clk <= _GEN_27
    data_1.dataOut.clk <= _GEN_27
    data_2.dataOut.clk <= _GEN_27
    data_3.dataOut.clk <= _GEN_27
    data_0.MPORT_1.addr <= _GEN_13
    data_1.MPORT_1.addr <= _GEN_13
    data_2.MPORT_1.addr <= _GEN_13
    data_3.MPORT_1.addr <= _GEN_13
    data_0.MPORT_1.en <= _GEN_15
    data_1.MPORT_1.en <= _GEN_15
    data_2.MPORT_1.en <= _GEN_15
    data_3.MPORT_1.en <= _GEN_15
    data_0.MPORT_1.clk <= _GEN_14
    data_1.MPORT_1.clk <= _GEN_14
    data_2.MPORT_1.clk <= _GEN_14
    data_3.MPORT_1.clk <= _GEN_14
    data_0.MPORT_1.data <= _GEN_20
    data_1.MPORT_1.data <= _GEN_21
    data_2.MPORT_1.data <= _GEN_22
    data_3.MPORT_1.data <= _GEN_23
    data_0.MPORT_1.mask <= _GEN_16
    data_1.MPORT_1.mask <= _GEN_17
    data_2.MPORT_1.mask <= _GEN_18
    data_3.MPORT_1.mask <= _GEN_19
    clearing <= mux(reset, UInt<1>("h1"), _GEN_134) @[src/main/scala/rv32i/Sdram.scala 242:{25,25}]
    clearIdx <= mux(reset, UInt<4>("h0"), _GEN_133) @[src/main/scala/rv32i/Sdram.scala 243:{25,25}]
    state <= mux(reset, UInt<2>("h0"), _GEN_135) @[src/main/scala/rv32i/Sdram.scala 246:{22,22}]
    refillLine <= _GEN_147
    readAt <= _readAt_T @[src/main/scala/rv32i/Sdram.scala 263:24]
    trusted_REG <= mux(reset, UInt<1>("h0"), _trusted_T_2) @[src/main/scala/rv32i/Sdram.scala 264:{24,24,24}]

  module CacheTestTop :
    input clock : Clock
    input reset : UInt<1>
    input io_i_en : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_i_addr : UInt<25> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_i_nextAddr : UInt<25> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_i_write : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_i_wdata : UInt<32> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_i_wstrb : UInt<4> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_i_ready : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_i_rdata : UInt<32> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_d_en : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_d_addr : UInt<25> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_d_nextAddr : UInt<25> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_d_write : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_d_wdata : UInt<32> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_d_wstrb : UInt<4> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_d_ready : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_d_rdata : UInt<32> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_pins_a : UInt<13> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_pins_ba : UInt<2> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_pins_csN : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_pins_rasN : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_pins_casN : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_pins_weN : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_pins_cke : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_pins_dqm : UInt<2> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_pins_dqOut : UInt<16> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_pins_dqOe : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    input io_pins_dqIn : UInt<16> @[src/test/scala/rv32i/SdramSpec.scala 11:14]
    output io_init : UInt<1> @[src/test/scala/rv32i/SdramSpec.scala 11:14]

    inst ctrl of SdramCtrl @[src/test/scala/rv32i/SdramSpec.scala 17:20]
    inst arb of SdramArbiter @[src/test/scala/rv32i/SdramSpec.scala 18:20]
    inst ic of LineCache @[src/test/scala/rv32i/SdramSpec.scala 19:20]
    inst dc of LineCache_1 @[src/test/scala/rv32i/SdramSpec.scala 20:20]
    io_i_ready <= ic.io_ready @[src/test/scala/rv32i/SdramSpec.scala 27:13]
    io_i_rdata <= ic.io_rdata @[src/test/scala/rv32i/SdramSpec.scala 27:36]
    io_d_ready <= dc.io_ready @[src/test/scala/rv32i/SdramSpec.scala 27:13]
    io_d_rdata <= dc.io_rdata @[src/test/scala/rv32i/SdramSpec.scala 27:36]
    io_pins_a <= ctrl.io_pins_a @[src/test/scala/rv32i/SdramSpec.scala 29:11]
    io_pins_ba <= ctrl.io_pins_ba @[src/test/scala/rv32i/SdramSpec.scala 29:11]
    io_pins_csN <= ctrl.io_pins_csN @[src/test/scala/rv32i/SdramSpec.scala 29:11]
    io_pins_rasN <= ctrl.io_pins_rasN @[src/test/scala/rv32i/SdramSpec.scala 29:11]
    io_pins_casN <= ctrl.io_pins_casN @[src/test/scala/rv32i/SdramSpec.scala 29:11]
    io_pins_weN <= ctrl.io_pins_weN @[src/test/scala/rv32i/SdramSpec.scala 29:11]
    io_pins_cke <= ctrl.io_pins_cke @[src/test/scala/rv32i/SdramSpec.scala 29:11]
    io_pins_dqm <= ctrl.io_pins_dqm @[src/test/scala/rv32i/SdramSpec.scala 29:11]
    io_pins_dqOut <= ctrl.io_pins_dqOut @[src/test/scala/rv32i/SdramSpec.scala 29:11]
    io_pins_dqOe <= ctrl.io_pins_dqOe @[src/test/scala/rv32i/SdramSpec.scala 29:11]
    io_init <= ctrl.io_ready @[src/test/scala/rv32i/SdramSpec.scala 30:11]
    ctrl.clock <= clock
    ctrl.reset <= reset
    ctrl.io_req_valid <= arb.io_out_valid @[src/test/scala/rv32i/SdramSpec.scala 21:14]
    ctrl.io_req_write <= arb.io_out_write @[src/test/scala/rv32i/SdramSpec.scala 21:14]
    ctrl.io_req_addr <= arb.io_out_addr @[src/test/scala/rv32i/SdramSpec.scala 21:14]
    ctrl.io_req_wdata <= arb.io_out_wdata @[src/test/scala/rv32i/SdramSpec.scala 21:14]
    ctrl.io_req_wstrb <= arb.io_out_wstrb @[src/test/scala/rv32i/SdramSpec.scala 21:14]
    ctrl.io_pins_dqIn <= io_pins_dqIn @[src/test/scala/rv32i/SdramSpec.scala 29:11]
    arb.clock <= clock
    arb.reset <= reset
    arb.io_d_valid <= dc.io_mem_valid @[src/test/scala/rv32i/SdramSpec.scala 23:13]
    arb.io_d_write <= dc.io_mem_write @[src/test/scala/rv32i/SdramSpec.scala 23:13]
    arb.io_d_addr <= dc.io_mem_addr @[src/test/scala/rv32i/SdramSpec.scala 23:13]
    arb.io_d_wdata <= dc.io_mem_wdata @[src/test/scala/rv32i/SdramSpec.scala 23:13]
    arb.io_d_wstrb <= dc.io_mem_wstrb @[src/test/scala/rv32i/SdramSpec.scala 23:13]
    arb.io_i_valid <= ic.io_mem_valid @[src/test/scala/rv32i/SdramSpec.scala 22:13]
    arb.io_i_write <= ic.io_mem_write @[src/test/scala/rv32i/SdramSpec.scala 22:13]
    arb.io_i_addr <= ic.io_mem_addr @[src/test/scala/rv32i/SdramSpec.scala 22:13]
    arb.io_i_wdata <= ic.io_mem_wdata @[src/test/scala/rv32i/SdramSpec.scala 22:13]
    arb.io_i_wstrb <= ic.io_mem_wstrb @[src/test/scala/rv32i/SdramSpec.scala 22:13]
    arb.io_out_rword <= ctrl.io_req_rword @[src/test/scala/rv32i/SdramSpec.scala 21:14]
    arb.io_out_rindex <= ctrl.io_req_rindex @[src/test/scala/rv32i/SdramSpec.scala 21:14]
    arb.io_out_rdata <= ctrl.io_req_rdata @[src/test/scala/rv32i/SdramSpec.scala 21:14]
    arb.io_out_done <= ctrl.io_req_done @[src/test/scala/rv32i/SdramSpec.scala 21:14]
    ic.clock <= clock
    ic.reset <= reset
    ic.io_en <= io_i_en @[src/test/scala/rv32i/SdramSpec.scala 25:13]
    ic.io_addr <= io_i_addr @[src/test/scala/rv32i/SdramSpec.scala 25:32]
    ic.io_nextAddr <= io_i_nextAddr @[src/test/scala/rv32i/SdramSpec.scala 25:57]
    ic.io_write <= io_i_write @[src/test/scala/rv32i/SdramSpec.scala 26:16]
    ic.io_wdata <= io_i_wdata @[src/test/scala/rv32i/SdramSpec.scala 26:39]
    ic.io_wstrb <= io_i_wstrb @[src/test/scala/rv32i/SdramSpec.scala 26:62]
    ic.io_mem_rword <= arb.io_i_rword @[src/test/scala/rv32i/SdramSpec.scala 22:13]
    ic.io_mem_rindex <= arb.io_i_rindex @[src/test/scala/rv32i/SdramSpec.scala 22:13]
    ic.io_mem_rdata <= arb.io_i_rdata @[src/test/scala/rv32i/SdramSpec.scala 22:13]
    ic.io_mem_done <= arb.io_i_done @[src/test/scala/rv32i/SdramSpec.scala 22:13]
    dc.clock <= clock
    dc.reset <= reset
    dc.io_en <= io_d_en @[src/test/scala/rv32i/SdramSpec.scala 25:13]
    dc.io_addr <= io_d_addr @[src/test/scala/rv32i/SdramSpec.scala 25:32]
    dc.io_nextAddr <= io_d_nextAddr @[src/test/scala/rv32i/SdramSpec.scala 25:57]
    dc.io_write <= io_d_write @[src/test/scala/rv32i/SdramSpec.scala 26:16]
    dc.io_wdata <= io_d_wdata @[src/test/scala/rv32i/SdramSpec.scala 26:39]
    dc.io_wstrb <= io_d_wstrb @[src/test/scala/rv32i/SdramSpec.scala 26:62]
    dc.io_mem_rword <= arb.io_d_rword @[src/test/scala/rv32i/SdramSpec.scala 23:13]
    dc.io_mem_rindex <= arb.io_d_rindex @[src/test/scala/rv32i/SdramSpec.scala 23:13]
    dc.io_mem_rdata <= arb.io_d_rdata @[src/test/scala/rv32i/SdramSpec.scala 23:13]
    dc.io_mem_done <= arb.io_d_done @[src/test/scala/rv32i/SdramSpec.scala 23:13]
