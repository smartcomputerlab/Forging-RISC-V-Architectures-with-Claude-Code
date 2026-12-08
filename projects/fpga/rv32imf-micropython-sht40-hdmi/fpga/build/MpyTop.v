module Decoder(
  input  [31:0] io_inst, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output [2:0]  io_immSel, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output [1:0]  io_aluSrcA, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_aluSrcImm, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output [3:0]  io_aluOp, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_branch, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_jal, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_jalr, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_memRead, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_memWrite, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output [1:0]  io_memSize, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_memUnsigned, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output [1:0]  io_wbSel, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_regWrite, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_csr, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_ecall, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_ebreak, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_mret, // @[src/main/scala/rv32i/Decoder.scala 15:14]
  output        io_illegal // @[src/main/scala/rv32i/Decoder.scala 15:14]
);
  wire [6:0] opcode = io_inst[6:0]; // @[src/main/scala/rv32i/Decoder.scala 41:20]
  wire [2:0] f3 = io_inst[14:12]; // @[src/main/scala/rv32i/Decoder.scala 42:20]
  wire [6:0] f7 = io_inst[31:25]; // @[src/main/scala/rv32i/Decoder.scala 43:20]
  wire  _T_4 = f3 == 3'h0; // @[src/main/scala/rv32i/Decoder.scala 107:15]
  wire  _GEN_0 = f3 == 3'h0 ? 1'h0 : 1'h1; // @[src/main/scala/rv32i/Decoder.scala 107:24 108:22 66:18]
  wire [1:0] _GEN_2 = f3 == 3'h0 ? 2'h2 : 2'h0; // @[src/main/scala/rv32i/Decoder.scala 107:24 111:22 60:18]
  wire  _T_8 = f3 != 3'h2 & f3 != 3'h3; // @[src/main/scala/rv32i/Decoder.scala 116:23]
  wire  _GEN_3 = f3 != 3'h2 & f3 != 3'h3 ? 1'h0 : 1'h1; // @[src/main/scala/rv32i/Decoder.scala 116:38 117:20 66:18]
  wire [1:0] _GEN_5 = f3 != 3'h2 & f3 != 3'h3 ? 2'h2 : 2'h0; // @[src/main/scala/rv32i/Decoder.scala 116:38 119:20 49:18]
  wire  _T_11 = f3 == 3'h1; // @[src/main/scala/rv32i/Decoder.scala 123:29]
  wire  _T_14 = _T_4 | f3 == 3'h1 | f3 == 3'h2; // @[src/main/scala/rv32i/Decoder.scala 123:37]
  wire  _T_17 = f3 == 3'h5; // @[src/main/scala/rv32i/Decoder.scala 123:71]
  wire  _T_18 = _T_4 | f3 == 3'h1 | f3 == 3'h2 | f3 == 3'h4 | f3 == 3'h5; // @[src/main/scala/rv32i/Decoder.scala 123:65]
  wire  _GEN_6 = _T_4 | f3 == 3'h1 | f3 == 3'h2 | f3 == 3'h4 | f3 == 3'h5 ? 1'h0 : 1'h1; // @[src/main/scala/rv32i/Decoder.scala 123:80 124:22 66:18]
  wire  _GEN_8 = _T_14 ? 1'h0 : 1'h1; // @[src/main/scala/rv32i/Decoder.scala 132:52 133:22 66:18]
  wire  _shiftOk_T_1 = f7 == 7'h0; // @[src/main/scala/rv32i/Decoder.scala 140:40]
  wire  _shiftOk_T_4 = f7 == 7'h20; // @[src/main/scala/rv32i/Decoder.scala 140:82]
  wire  _shiftOk_T_6 = _T_17 ? f7 == 7'h0 | f7 == 7'h20 : 1'h1; // @[src/main/scala/rv32i/Decoder.scala 140:52]
  wire  shiftOk = _T_11 ? f7 == 7'h0 : _shiftOk_T_6; // @[src/main/scala/rv32i/Decoder.scala 140:24]
  wire  _io_aluOp_T_2 = _T_17 & f7[5]; // @[src/main/scala/rv32i/Decoder.scala 145:43]
  wire [2:0] _io_aluOp_op_T_1 = _io_aluOp_T_2 ? 3'h7 : 3'h6; // @[src/main/scala/rv32i/Decoder.scala 77:26]
  wire [3:0] _GEN_10 = 3'h7 == f3 ? 4'h9 : 4'h0; // @[src/main/scala/rv32i/Decoder.scala 71:16 79:20 70:25]
  wire [3:0] _GEN_11 = 3'h6 == f3 ? 4'h8 : _GEN_10; // @[src/main/scala/rv32i/Decoder.scala 71:16 78:20]
  wire [3:0] _GEN_12 = 3'h5 == f3 ? {{1'd0}, _io_aluOp_op_T_1} : _GEN_11; // @[src/main/scala/rv32i/Decoder.scala 71:16 77:20]
  wire [3:0] _GEN_13 = 3'h4 == f3 ? 4'h5 : _GEN_12; // @[src/main/scala/rv32i/Decoder.scala 71:16 76:20]
  wire [3:0] _GEN_14 = 3'h3 == f3 ? 4'h4 : _GEN_13; // @[src/main/scala/rv32i/Decoder.scala 71:16 75:20]
  wire [3:0] _GEN_15 = 3'h2 == f3 ? 4'h3 : _GEN_14; // @[src/main/scala/rv32i/Decoder.scala 71:16 74:20]
  wire [3:0] _GEN_16 = 3'h1 == f3 ? 4'h2 : _GEN_15; // @[src/main/scala/rv32i/Decoder.scala 71:16 73:20]
  wire [3:0] io_aluOp_op = 3'h0 == f3 ? {{3'd0}, _io_aluOp_T_2} : _GEN_16; // @[src/main/scala/rv32i/Decoder.scala 71:16 72:20]
  wire  _GEN_18 = shiftOk ? 1'h0 : 1'h1; // @[src/main/scala/rv32i/Decoder.scala 141:21 142:22 66:18]
  wire [3:0] _GEN_20 = shiftOk ? io_aluOp_op : 4'h0; // @[src/main/scala/rv32i/Decoder.scala 141:21 145:22 52:18]
  wire  altOk = _shiftOk_T_4 & (_T_4 | _T_17); // @[src/main/scala/rv32i/Decoder.scala 149:39]
  wire  _T_28 = _shiftOk_T_1 | altOk; // @[src/main/scala/rv32i/Decoder.scala 150:23]
  wire [2:0] _io_aluOp_op_T_3 = f7[5] ? 3'h7 : 3'h6; // @[src/main/scala/rv32i/Decoder.scala 77:26]
  wire [3:0] _GEN_23 = 3'h5 == f3 ? {{1'd0}, _io_aluOp_op_T_3} : _GEN_11; // @[src/main/scala/rv32i/Decoder.scala 71:16 77:20]
  wire [3:0] _GEN_24 = 3'h4 == f3 ? 4'h5 : _GEN_23; // @[src/main/scala/rv32i/Decoder.scala 71:16 76:20]
  wire [3:0] _GEN_25 = 3'h3 == f3 ? 4'h4 : _GEN_24; // @[src/main/scala/rv32i/Decoder.scala 71:16 75:20]
  wire [3:0] _GEN_26 = 3'h2 == f3 ? 4'h3 : _GEN_25; // @[src/main/scala/rv32i/Decoder.scala 71:16 74:20]
  wire [3:0] _GEN_27 = 3'h1 == f3 ? 4'h2 : _GEN_26; // @[src/main/scala/rv32i/Decoder.scala 71:16 73:20]
  wire [3:0] io_aluOp_op_1 = 3'h0 == f3 ? {{3'd0}, f7[5]} : _GEN_27; // @[src/main/scala/rv32i/Decoder.scala 71:16 72:20]
  wire  _GEN_29 = _shiftOk_T_1 | altOk ? 1'h0 : 1'h1; // @[src/main/scala/rv32i/Decoder.scala 150:33 151:21 66:18]
  wire [3:0] _GEN_31 = _shiftOk_T_1 | altOk ? io_aluOp_op_1 : 4'h0; // @[src/main/scala/rv32i/Decoder.scala 150:33 153:21 52:18]
  wire  _T_33 = io_inst == 32'h73; // @[src/main/scala/rv32i/Decoder.scala 161:19]
  wire  _GEN_33 = io_inst == 32'h73 ? 1'h0 : 1'h1; // @[src/main/scala/rv32i/Decoder.scala 161:{38,51} 66:18]
  wire  _T_34 = io_inst == 32'h100073; // @[src/main/scala/rv32i/Decoder.scala 162:19]
  wire  _GEN_35 = io_inst == 32'h100073 ? 1'h0 : _GEN_33; // @[src/main/scala/rv32i/Decoder.scala 162:{38,51}]
  wire  _T_35 = io_inst == 32'h30200073; // @[src/main/scala/rv32i/Decoder.scala 163:19]
  wire  _GEN_37 = io_inst == 32'h30200073 ? 1'h0 : _GEN_35; // @[src/main/scala/rv32i/Decoder.scala 163:{38,51}]
  wire  _GEN_39 = io_inst == 32'h10500073 ? 1'h0 : _GEN_37; // @[src/main/scala/rv32i/Decoder.scala 164:{38,51}]
  wire  _T_37 = f3 != 3'h4; // @[src/main/scala/rv32i/Decoder.scala 165:21]
  wire  _GEN_40 = f3 != 3'h4 ? 1'h0 : 1'h1; // @[src/main/scala/rv32i/Decoder.scala 165:30 166:21 66:18]
  wire [1:0] _GEN_42 = f3 != 3'h4 ? 2'h3 : 2'h0; // @[src/main/scala/rv32i/Decoder.scala 165:30 169:21 60:18]
  wire  _GEN_43 = _T_4 ? _GEN_39 : _GEN_40; // @[src/main/scala/rv32i/Decoder.scala 160:24]
  wire  _GEN_44 = _T_4 & _T_33; // @[src/main/scala/rv32i/Decoder.scala 160:24 63:18]
  wire  _GEN_45 = _T_4 & _T_34; // @[src/main/scala/rv32i/Decoder.scala 160:24 64:18]
  wire  _GEN_46 = _T_4 & _T_35; // @[src/main/scala/rv32i/Decoder.scala 160:24 65:18]
  wire  _GEN_47 = _T_4 ? 1'h0 : _T_37; // @[src/main/scala/rv32i/Decoder.scala 160:24 62:18]
  wire [1:0] _GEN_48 = _T_4 ? 2'h0 : _GEN_42; // @[src/main/scala/rv32i/Decoder.scala 160:24 60:18]
  wire  _GEN_49 = 7'h73 == opcode ? _GEN_43 : 1'h1; // @[src/main/scala/rv32i/Decoder.scala 66:18 84:18]
  wire [1:0] _GEN_54 = 7'h73 == opcode ? _GEN_48 : 2'h0; // @[src/main/scala/rv32i/Decoder.scala 60:18 84:18]
  wire  _GEN_55 = 7'hf == opcode ? _GEN_0 : _GEN_49; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_56 = 7'hf == opcode ? 1'h0 : 7'h73 == opcode & _GEN_44; // @[src/main/scala/rv32i/Decoder.scala 63:18 84:18]
  wire  _GEN_57 = 7'hf == opcode ? 1'h0 : 7'h73 == opcode & _GEN_45; // @[src/main/scala/rv32i/Decoder.scala 64:18 84:18]
  wire  _GEN_58 = 7'hf == opcode ? 1'h0 : 7'h73 == opcode & _GEN_46; // @[src/main/scala/rv32i/Decoder.scala 65:18 84:18]
  wire  _GEN_59 = 7'hf == opcode ? 1'h0 : 7'h73 == opcode & _GEN_47; // @[src/main/scala/rv32i/Decoder.scala 62:18 84:18]
  wire [1:0] _GEN_60 = 7'hf == opcode ? 2'h0 : _GEN_54; // @[src/main/scala/rv32i/Decoder.scala 60:18 84:18]
  wire  _GEN_61 = 7'h33 == opcode ? _GEN_29 : _GEN_55; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_62 = 7'h33 == opcode ? _T_28 : _GEN_59; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire [3:0] _GEN_63 = 7'h33 == opcode ? _GEN_31 : 4'h0; // @[src/main/scala/rv32i/Decoder.scala 52:18 84:18]
  wire  _GEN_64 = 7'h33 == opcode ? 1'h0 : _GEN_56; // @[src/main/scala/rv32i/Decoder.scala 63:18 84:18]
  wire  _GEN_65 = 7'h33 == opcode ? 1'h0 : _GEN_57; // @[src/main/scala/rv32i/Decoder.scala 64:18 84:18]
  wire  _GEN_66 = 7'h33 == opcode ? 1'h0 : _GEN_58; // @[src/main/scala/rv32i/Decoder.scala 65:18 84:18]
  wire  _GEN_67 = 7'h33 == opcode ? 1'h0 : _GEN_59; // @[src/main/scala/rv32i/Decoder.scala 62:18 84:18]
  wire [1:0] _GEN_68 = 7'h33 == opcode ? 2'h0 : _GEN_60; // @[src/main/scala/rv32i/Decoder.scala 60:18 84:18]
  wire  _GEN_69 = 7'h13 == opcode ? _GEN_18 : _GEN_61; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_70 = 7'h13 == opcode ? shiftOk : _GEN_62; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_71 = 7'h13 == opcode & shiftOk; // @[src/main/scala/rv32i/Decoder.scala 51:18 84:18]
  wire [3:0] _GEN_72 = 7'h13 == opcode ? _GEN_20 : _GEN_63; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_73 = 7'h13 == opcode ? 1'h0 : _GEN_64; // @[src/main/scala/rv32i/Decoder.scala 63:18 84:18]
  wire  _GEN_74 = 7'h13 == opcode ? 1'h0 : _GEN_65; // @[src/main/scala/rv32i/Decoder.scala 64:18 84:18]
  wire  _GEN_75 = 7'h13 == opcode ? 1'h0 : _GEN_66; // @[src/main/scala/rv32i/Decoder.scala 65:18 84:18]
  wire  _GEN_76 = 7'h13 == opcode ? 1'h0 : _GEN_67; // @[src/main/scala/rv32i/Decoder.scala 62:18 84:18]
  wire [1:0] _GEN_77 = 7'h13 == opcode ? 2'h0 : _GEN_68; // @[src/main/scala/rv32i/Decoder.scala 60:18 84:18]
  wire  _GEN_78 = 7'h23 == opcode ? _GEN_8 : _GEN_69; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_80 = 7'h23 == opcode ? _T_14 : _GEN_71; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_81 = 7'h23 == opcode ? 1'h0 : _GEN_70; // @[src/main/scala/rv32i/Decoder.scala 61:18 84:18]
  wire [3:0] _GEN_82 = 7'h23 == opcode ? 4'h0 : _GEN_72; // @[src/main/scala/rv32i/Decoder.scala 52:18 84:18]
  wire  _GEN_83 = 7'h23 == opcode ? 1'h0 : _GEN_73; // @[src/main/scala/rv32i/Decoder.scala 63:18 84:18]
  wire  _GEN_84 = 7'h23 == opcode ? 1'h0 : _GEN_74; // @[src/main/scala/rv32i/Decoder.scala 64:18 84:18]
  wire  _GEN_85 = 7'h23 == opcode ? 1'h0 : _GEN_75; // @[src/main/scala/rv32i/Decoder.scala 65:18 84:18]
  wire  _GEN_86 = 7'h23 == opcode ? 1'h0 : _GEN_76; // @[src/main/scala/rv32i/Decoder.scala 62:18 84:18]
  wire [1:0] _GEN_87 = 7'h23 == opcode ? 2'h0 : _GEN_77; // @[src/main/scala/rv32i/Decoder.scala 60:18 84:18]
  wire  _GEN_88 = 7'h3 == opcode ? _GEN_6 : _GEN_78; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_90 = 7'h3 == opcode ? _T_18 : _GEN_81; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire [1:0] _GEN_91 = 7'h3 == opcode ? {{1'd0}, _T_18} : _GEN_87; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_92 = 7'h3 == opcode ? _T_18 : _GEN_80; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_93 = 7'h3 == opcode ? 1'h0 : 7'h23 == opcode & _T_14; // @[src/main/scala/rv32i/Decoder.scala 57:18 84:18]
  wire [3:0] _GEN_94 = 7'h3 == opcode ? 4'h0 : _GEN_82; // @[src/main/scala/rv32i/Decoder.scala 52:18 84:18]
  wire  _GEN_95 = 7'h3 == opcode ? 1'h0 : _GEN_83; // @[src/main/scala/rv32i/Decoder.scala 63:18 84:18]
  wire  _GEN_96 = 7'h3 == opcode ? 1'h0 : _GEN_84; // @[src/main/scala/rv32i/Decoder.scala 64:18 84:18]
  wire  _GEN_97 = 7'h3 == opcode ? 1'h0 : _GEN_85; // @[src/main/scala/rv32i/Decoder.scala 65:18 84:18]
  wire  _GEN_98 = 7'h3 == opcode ? 1'h0 : _GEN_86; // @[src/main/scala/rv32i/Decoder.scala 62:18 84:18]
  wire  _GEN_99 = 7'h63 == opcode ? _GEN_3 : _GEN_88; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire [1:0] _GEN_101 = 7'h63 == opcode ? _GEN_5 : {{1'd0}, _GEN_93}; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_102 = 7'h63 == opcode ? 1'h0 : 7'h3 == opcode & _T_18; // @[src/main/scala/rv32i/Decoder.scala 56:18 84:18]
  wire  _GEN_103 = 7'h63 == opcode ? 1'h0 : _GEN_90; // @[src/main/scala/rv32i/Decoder.scala 61:18 84:18]
  wire [1:0] _GEN_104 = 7'h63 == opcode ? 2'h0 : _GEN_91; // @[src/main/scala/rv32i/Decoder.scala 60:18 84:18]
  wire  _GEN_105 = 7'h63 == opcode ? 1'h0 : _GEN_92; // @[src/main/scala/rv32i/Decoder.scala 51:18 84:18]
  wire  _GEN_106 = 7'h63 == opcode ? 1'h0 : _GEN_93; // @[src/main/scala/rv32i/Decoder.scala 57:18 84:18]
  wire [3:0] _GEN_107 = 7'h63 == opcode ? 4'h0 : _GEN_94; // @[src/main/scala/rv32i/Decoder.scala 52:18 84:18]
  wire  _GEN_108 = 7'h63 == opcode ? 1'h0 : _GEN_95; // @[src/main/scala/rv32i/Decoder.scala 63:18 84:18]
  wire  _GEN_109 = 7'h63 == opcode ? 1'h0 : _GEN_96; // @[src/main/scala/rv32i/Decoder.scala 64:18 84:18]
  wire  _GEN_110 = 7'h63 == opcode ? 1'h0 : _GEN_97; // @[src/main/scala/rv32i/Decoder.scala 65:18 84:18]
  wire  _GEN_111 = 7'h63 == opcode ? 1'h0 : _GEN_98; // @[src/main/scala/rv32i/Decoder.scala 62:18 84:18]
  wire  _GEN_112 = 7'h67 == opcode ? _GEN_0 : _GEN_99; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_114 = 7'h67 == opcode ? _T_4 : _GEN_103; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire [1:0] _GEN_115 = 7'h67 == opcode ? _GEN_2 : _GEN_104; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_116 = 7'h67 == opcode ? _T_4 : _GEN_105; // @[src/main/scala/rv32i/Decoder.scala 84:18]
  wire  _GEN_117 = 7'h67 == opcode ? 1'h0 : 7'h63 == opcode & _T_8; // @[src/main/scala/rv32i/Decoder.scala 53:18 84:18]
  wire [1:0] _GEN_118 = 7'h67 == opcode ? 2'h0 : _GEN_101; // @[src/main/scala/rv32i/Decoder.scala 49:18 84:18]
  wire  _GEN_119 = 7'h67 == opcode ? 1'h0 : _GEN_102; // @[src/main/scala/rv32i/Decoder.scala 56:18 84:18]
  wire  _GEN_120 = 7'h67 == opcode ? 1'h0 : _GEN_106; // @[src/main/scala/rv32i/Decoder.scala 57:18 84:18]
  wire [3:0] _GEN_121 = 7'h67 == opcode ? 4'h0 : _GEN_107; // @[src/main/scala/rv32i/Decoder.scala 52:18 84:18]
  wire  _GEN_122 = 7'h67 == opcode ? 1'h0 : _GEN_108; // @[src/main/scala/rv32i/Decoder.scala 63:18 84:18]
  wire  _GEN_123 = 7'h67 == opcode ? 1'h0 : _GEN_109; // @[src/main/scala/rv32i/Decoder.scala 64:18 84:18]
  wire  _GEN_124 = 7'h67 == opcode ? 1'h0 : _GEN_110; // @[src/main/scala/rv32i/Decoder.scala 65:18 84:18]
  wire  _GEN_125 = 7'h67 == opcode ? 1'h0 : _GEN_111; // @[src/main/scala/rv32i/Decoder.scala 62:18 84:18]
  wire  _GEN_126 = 7'h6f == opcode ? 1'h0 : _GEN_112; // @[src/main/scala/rv32i/Decoder.scala 84:18 100:19]
  wire  _GEN_128 = 7'h6f == opcode | _GEN_114; // @[src/main/scala/rv32i/Decoder.scala 84:18 102:19]
  wire [1:0] _GEN_129 = 7'h6f == opcode ? 2'h2 : _GEN_115; // @[src/main/scala/rv32i/Decoder.scala 84:18 103:19]
  wire [2:0] _GEN_130 = 7'h6f == opcode ? 3'h4 : {{1'd0}, _GEN_118}; // @[src/main/scala/rv32i/Decoder.scala 84:18 104:19]
  wire  _GEN_131 = 7'h6f == opcode ? 1'h0 : 7'h67 == opcode & _T_4; // @[src/main/scala/rv32i/Decoder.scala 55:18 84:18]
  wire  _GEN_132 = 7'h6f == opcode ? 1'h0 : _GEN_116; // @[src/main/scala/rv32i/Decoder.scala 51:18 84:18]
  wire  _GEN_133 = 7'h6f == opcode ? 1'h0 : _GEN_117; // @[src/main/scala/rv32i/Decoder.scala 53:18 84:18]
  wire  _GEN_134 = 7'h6f == opcode ? 1'h0 : _GEN_119; // @[src/main/scala/rv32i/Decoder.scala 56:18 84:18]
  wire  _GEN_135 = 7'h6f == opcode ? 1'h0 : _GEN_120; // @[src/main/scala/rv32i/Decoder.scala 57:18 84:18]
  wire [3:0] _GEN_136 = 7'h6f == opcode ? 4'h0 : _GEN_121; // @[src/main/scala/rv32i/Decoder.scala 52:18 84:18]
  wire  _GEN_137 = 7'h6f == opcode ? 1'h0 : _GEN_122; // @[src/main/scala/rv32i/Decoder.scala 63:18 84:18]
  wire  _GEN_138 = 7'h6f == opcode ? 1'h0 : _GEN_123; // @[src/main/scala/rv32i/Decoder.scala 64:18 84:18]
  wire  _GEN_139 = 7'h6f == opcode ? 1'h0 : _GEN_124; // @[src/main/scala/rv32i/Decoder.scala 65:18 84:18]
  wire  _GEN_140 = 7'h6f == opcode ? 1'h0 : _GEN_125; // @[src/main/scala/rv32i/Decoder.scala 62:18 84:18]
  wire  _GEN_141 = 7'h17 == opcode ? 1'h0 : _GEN_126; // @[src/main/scala/rv32i/Decoder.scala 84:18 93:20]
  wire  _GEN_142 = 7'h17 == opcode | _GEN_128; // @[src/main/scala/rv32i/Decoder.scala 84:18 94:20]
  wire [2:0] _GEN_143 = 7'h17 == opcode ? 3'h3 : _GEN_130; // @[src/main/scala/rv32i/Decoder.scala 84:18 95:20]
  wire  _GEN_145 = 7'h17 == opcode | _GEN_132; // @[src/main/scala/rv32i/Decoder.scala 84:18 97:20]
  wire  _GEN_146 = 7'h17 == opcode ? 1'h0 : 7'h6f == opcode; // @[src/main/scala/rv32i/Decoder.scala 54:18 84:18]
  wire [1:0] _GEN_147 = 7'h17 == opcode ? 2'h0 : _GEN_129; // @[src/main/scala/rv32i/Decoder.scala 60:18 84:18]
  wire  _GEN_148 = 7'h17 == opcode ? 1'h0 : _GEN_131; // @[src/main/scala/rv32i/Decoder.scala 55:18 84:18]
  wire  _GEN_149 = 7'h17 == opcode ? 1'h0 : _GEN_133; // @[src/main/scala/rv32i/Decoder.scala 53:18 84:18]
  wire  _GEN_150 = 7'h17 == opcode ? 1'h0 : _GEN_134; // @[src/main/scala/rv32i/Decoder.scala 56:18 84:18]
  wire  _GEN_151 = 7'h17 == opcode ? 1'h0 : _GEN_135; // @[src/main/scala/rv32i/Decoder.scala 57:18 84:18]
  wire [3:0] _GEN_152 = 7'h17 == opcode ? 4'h0 : _GEN_136; // @[src/main/scala/rv32i/Decoder.scala 52:18 84:18]
  wire  _GEN_153 = 7'h17 == opcode ? 1'h0 : _GEN_137; // @[src/main/scala/rv32i/Decoder.scala 63:18 84:18]
  wire  _GEN_154 = 7'h17 == opcode ? 1'h0 : _GEN_138; // @[src/main/scala/rv32i/Decoder.scala 64:18 84:18]
  wire  _GEN_155 = 7'h17 == opcode ? 1'h0 : _GEN_139; // @[src/main/scala/rv32i/Decoder.scala 65:18 84:18]
  wire  _GEN_156 = 7'h17 == opcode ? 1'h0 : _GEN_140; // @[src/main/scala/rv32i/Decoder.scala 62:18 84:18]
  assign io_immSel = 7'h37 == opcode ? 3'h3 : _GEN_143; // @[src/main/scala/rv32i/Decoder.scala 84:18 88:20]
  assign io_aluSrcA = 7'h37 == opcode ? 2'h2 : {{1'd0}, 7'h17 == opcode}; // @[src/main/scala/rv32i/Decoder.scala 84:18 89:20]
  assign io_aluSrcImm = 7'h37 == opcode | _GEN_145; // @[src/main/scala/rv32i/Decoder.scala 84:18 90:20]
  assign io_aluOp = 7'h37 == opcode ? 4'h0 : _GEN_152; // @[src/main/scala/rv32i/Decoder.scala 52:18 84:18]
  assign io_branch = 7'h37 == opcode ? 1'h0 : _GEN_149; // @[src/main/scala/rv32i/Decoder.scala 53:18 84:18]
  assign io_jal = 7'h37 == opcode ? 1'h0 : _GEN_146; // @[src/main/scala/rv32i/Decoder.scala 54:18 84:18]
  assign io_jalr = 7'h37 == opcode ? 1'h0 : _GEN_148; // @[src/main/scala/rv32i/Decoder.scala 55:18 84:18]
  assign io_memRead = 7'h37 == opcode ? 1'h0 : _GEN_150; // @[src/main/scala/rv32i/Decoder.scala 56:18 84:18]
  assign io_memWrite = 7'h37 == opcode ? 1'h0 : _GEN_151; // @[src/main/scala/rv32i/Decoder.scala 57:18 84:18]
  assign io_memSize = f3[1:0]; // @[src/main/scala/rv32i/Decoder.scala 58:23]
  assign io_memUnsigned = f3[2]; // @[src/main/scala/rv32i/Decoder.scala 59:23]
  assign io_wbSel = 7'h37 == opcode ? 2'h0 : _GEN_147; // @[src/main/scala/rv32i/Decoder.scala 60:18 84:18]
  assign io_regWrite = 7'h37 == opcode | _GEN_142; // @[src/main/scala/rv32i/Decoder.scala 84:18 87:20]
  assign io_csr = 7'h37 == opcode ? 1'h0 : _GEN_156; // @[src/main/scala/rv32i/Decoder.scala 62:18 84:18]
  assign io_ecall = 7'h37 == opcode ? 1'h0 : _GEN_153; // @[src/main/scala/rv32i/Decoder.scala 63:18 84:18]
  assign io_ebreak = 7'h37 == opcode ? 1'h0 : _GEN_154; // @[src/main/scala/rv32i/Decoder.scala 64:18 84:18]
  assign io_mret = 7'h37 == opcode ? 1'h0 : _GEN_155; // @[src/main/scala/rv32i/Decoder.scala 65:18 84:18]
  assign io_illegal = 7'h37 == opcode ? 1'h0 : _GEN_141; // @[src/main/scala/rv32i/Decoder.scala 84:18 86:20]
endmodule
module ImmGen(
  input  [31:0] io_inst, // @[src/main/scala/rv32i/ImmGen.scala 8:14]
  input  [2:0]  io_sel, // @[src/main/scala/rv32i/ImmGen.scala 8:14]
  output [31:0] io_imm // @[src/main/scala/rv32i/ImmGen.scala 8:14]
);
  wire  sign = io_inst[31]; // @[src/main/scala/rv32i/ImmGen.scala 15:15]
  wire [20:0] _immI_T = sign ? 21'h1fffff : 21'h0; // @[src/main/scala/rv32i/ImmGen.scala 16:22]
  wire [31:0] immI = {_immI_T,io_inst[30:20]}; // @[src/main/scala/rv32i/ImmGen.scala 16:17]
  wire [31:0] immS = {_immI_T,io_inst[30:25],io_inst[11:7]}; // @[src/main/scala/rv32i/ImmGen.scala 17:17]
  wire [19:0] _immB_T = sign ? 20'hfffff : 20'h0; // @[src/main/scala/rv32i/ImmGen.scala 18:22]
  wire [31:0] immB = {_immB_T,io_inst[7],io_inst[30:25],io_inst[11:8],1'h0}; // @[src/main/scala/rv32i/ImmGen.scala 18:17]
  wire [31:0] immU = {io_inst[31:12],12'h0}; // @[src/main/scala/rv32i/ImmGen.scala 19:17]
  wire [11:0] _immJ_T = sign ? 12'hfff : 12'h0; // @[src/main/scala/rv32i/ImmGen.scala 20:22]
  wire [31:0] immJ = {_immJ_T,io_inst[19:12],io_inst[20],io_inst[30:21],1'h0}; // @[src/main/scala/rv32i/ImmGen.scala 20:17]
  wire [31:0] _GEN_0 = 3'h4 == io_sel ? immJ : immI; // @[src/main/scala/rv32i/ImmGen.scala 22:10 23:18 28:27]
  wire [31:0] _GEN_1 = 3'h3 == io_sel ? immU : _GEN_0; // @[src/main/scala/rv32i/ImmGen.scala 23:18 27:27]
  wire [31:0] _GEN_2 = 3'h2 == io_sel ? immB : _GEN_1; // @[src/main/scala/rv32i/ImmGen.scala 23:18 26:27]
  wire [31:0] _GEN_3 = 3'h1 == io_sel ? immS : _GEN_2; // @[src/main/scala/rv32i/ImmGen.scala 23:18 25:27]
  assign io_imm = 3'h0 == io_sel ? immI : _GEN_3; // @[src/main/scala/rv32i/ImmGen.scala 23:18 24:27]
endmodule
module RegFile(
  input         clock,
  input         reset,
  input  [4:0]  io_rs1, // @[src/main/scala/rv32i/RegFile.scala 9:14]
  input  [4:0]  io_rs2, // @[src/main/scala/rv32i/RegFile.scala 9:14]
  output [31:0] io_rd1, // @[src/main/scala/rv32i/RegFile.scala 9:14]
  output [31:0] io_rd2, // @[src/main/scala/rv32i/RegFile.scala 9:14]
  input         io_we, // @[src/main/scala/rv32i/RegFile.scala 9:14]
  input  [4:0]  io_waddr, // @[src/main/scala/rv32i/RegFile.scala 9:14]
  input  [31:0] io_wdata // @[src/main/scala/rv32i/RegFile.scala 9:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
  reg [31:0] _RAND_9;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
  reg [31:0] _RAND_12;
  reg [31:0] _RAND_13;
  reg [31:0] _RAND_14;
  reg [31:0] _RAND_15;
  reg [31:0] _RAND_16;
  reg [31:0] _RAND_17;
  reg [31:0] _RAND_18;
  reg [31:0] _RAND_19;
  reg [31:0] _RAND_20;
  reg [31:0] _RAND_21;
  reg [31:0] _RAND_22;
  reg [31:0] _RAND_23;
  reg [31:0] _RAND_24;
  reg [31:0] _RAND_25;
  reg [31:0] _RAND_26;
  reg [31:0] _RAND_27;
  reg [31:0] _RAND_28;
  reg [31:0] _RAND_29;
  reg [31:0] _RAND_30;
  reg [31:0] _RAND_31;
`endif // RANDOMIZE_REG_INIT
  reg [31:0] regs_0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_1; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_2; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_3; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_4; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_5; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_6; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_7; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_8; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_9; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_10; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_11; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_12; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_13; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_14; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_15; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_16; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_17; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_18; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_19; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_20; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_21; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_22; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_23; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_24; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_25; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_26; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_27; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_28; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_29; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_30; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  reg [31:0] regs_31; // @[src/main/scala/rv32i/RegFile.scala 19:21]
  wire [31:0] _GEN_1 = 5'h1 == io_rs1 ? regs_1 : regs_0; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_2 = 5'h2 == io_rs1 ? regs_2 : _GEN_1; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_3 = 5'h3 == io_rs1 ? regs_3 : _GEN_2; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_4 = 5'h4 == io_rs1 ? regs_4 : _GEN_3; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_5 = 5'h5 == io_rs1 ? regs_5 : _GEN_4; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_6 = 5'h6 == io_rs1 ? regs_6 : _GEN_5; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_7 = 5'h7 == io_rs1 ? regs_7 : _GEN_6; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_8 = 5'h8 == io_rs1 ? regs_8 : _GEN_7; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_9 = 5'h9 == io_rs1 ? regs_9 : _GEN_8; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_10 = 5'ha == io_rs1 ? regs_10 : _GEN_9; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_11 = 5'hb == io_rs1 ? regs_11 : _GEN_10; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_12 = 5'hc == io_rs1 ? regs_12 : _GEN_11; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_13 = 5'hd == io_rs1 ? regs_13 : _GEN_12; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_14 = 5'he == io_rs1 ? regs_14 : _GEN_13; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_15 = 5'hf == io_rs1 ? regs_15 : _GEN_14; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_16 = 5'h10 == io_rs1 ? regs_16 : _GEN_15; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_17 = 5'h11 == io_rs1 ? regs_17 : _GEN_16; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_18 = 5'h12 == io_rs1 ? regs_18 : _GEN_17; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_19 = 5'h13 == io_rs1 ? regs_19 : _GEN_18; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_20 = 5'h14 == io_rs1 ? regs_20 : _GEN_19; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_21 = 5'h15 == io_rs1 ? regs_21 : _GEN_20; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_22 = 5'h16 == io_rs1 ? regs_22 : _GEN_21; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_23 = 5'h17 == io_rs1 ? regs_23 : _GEN_22; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_24 = 5'h18 == io_rs1 ? regs_24 : _GEN_23; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_25 = 5'h19 == io_rs1 ? regs_25 : _GEN_24; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_26 = 5'h1a == io_rs1 ? regs_26 : _GEN_25; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_27 = 5'h1b == io_rs1 ? regs_27 : _GEN_26; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_28 = 5'h1c == io_rs1 ? regs_28 : _GEN_27; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_29 = 5'h1d == io_rs1 ? regs_29 : _GEN_28; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_30 = 5'h1e == io_rs1 ? regs_30 : _GEN_29; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_31 = 5'h1f == io_rs1 ? regs_31 : _GEN_30; // @[src/main/scala/rv32i/RegFile.scala 21:{16,16}]
  wire [31:0] _GEN_33 = 5'h1 == io_rs2 ? regs_1 : regs_0; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_34 = 5'h2 == io_rs2 ? regs_2 : _GEN_33; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_35 = 5'h3 == io_rs2 ? regs_3 : _GEN_34; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_36 = 5'h4 == io_rs2 ? regs_4 : _GEN_35; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_37 = 5'h5 == io_rs2 ? regs_5 : _GEN_36; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_38 = 5'h6 == io_rs2 ? regs_6 : _GEN_37; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_39 = 5'h7 == io_rs2 ? regs_7 : _GEN_38; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_40 = 5'h8 == io_rs2 ? regs_8 : _GEN_39; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_41 = 5'h9 == io_rs2 ? regs_9 : _GEN_40; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_42 = 5'ha == io_rs2 ? regs_10 : _GEN_41; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_43 = 5'hb == io_rs2 ? regs_11 : _GEN_42; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_44 = 5'hc == io_rs2 ? regs_12 : _GEN_43; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_45 = 5'hd == io_rs2 ? regs_13 : _GEN_44; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_46 = 5'he == io_rs2 ? regs_14 : _GEN_45; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_47 = 5'hf == io_rs2 ? regs_15 : _GEN_46; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_48 = 5'h10 == io_rs2 ? regs_16 : _GEN_47; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_49 = 5'h11 == io_rs2 ? regs_17 : _GEN_48; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_50 = 5'h12 == io_rs2 ? regs_18 : _GEN_49; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_51 = 5'h13 == io_rs2 ? regs_19 : _GEN_50; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_52 = 5'h14 == io_rs2 ? regs_20 : _GEN_51; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_53 = 5'h15 == io_rs2 ? regs_21 : _GEN_52; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_54 = 5'h16 == io_rs2 ? regs_22 : _GEN_53; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_55 = 5'h17 == io_rs2 ? regs_23 : _GEN_54; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_56 = 5'h18 == io_rs2 ? regs_24 : _GEN_55; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_57 = 5'h19 == io_rs2 ? regs_25 : _GEN_56; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_58 = 5'h1a == io_rs2 ? regs_26 : _GEN_57; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_59 = 5'h1b == io_rs2 ? regs_27 : _GEN_58; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_60 = 5'h1c == io_rs2 ? regs_28 : _GEN_59; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_61 = 5'h1d == io_rs2 ? regs_29 : _GEN_60; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_62 = 5'h1e == io_rs2 ? regs_30 : _GEN_61; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  wire [31:0] _GEN_63 = 5'h1f == io_rs2 ? regs_31 : _GEN_62; // @[src/main/scala/rv32i/RegFile.scala 22:{16,16}]
  assign io_rd1 = io_rs1 == 5'h0 ? 32'h0 : _GEN_31; // @[src/main/scala/rv32i/RegFile.scala 21:16]
  assign io_rd2 = io_rs2 == 5'h0 ? 32'h0 : _GEN_63; // @[src/main/scala/rv32i/RegFile.scala 22:16]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_0 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h0 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_0 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_1 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h1 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_1 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_2 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h2 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_2 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_3 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h3 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_3 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_4 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h4 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_4 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_5 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h5 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_5 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_6 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h6 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_6 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_7 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h7 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_7 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_8 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h8 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_8 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_9 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h9 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_9 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_10 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'ha == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_10 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_11 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'hb == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_11 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_12 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'hc == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_12 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_13 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'hd == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_13 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_14 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'he == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_14 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_15 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'hf == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_15 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_16 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h10 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_16 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_17 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h11 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_17 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_18 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h12 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_18 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_19 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h13 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_19 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_20 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h14 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_20 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_21 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h15 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_21 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_22 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h16 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_22 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_23 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h17 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_23 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_24 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h18 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_24 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_25 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h19 == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_25 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_26 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h1a == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_26 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_27 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h1b == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_27 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_28 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h1c == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_28 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_29 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h1d == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_29 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_30 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h1e == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_30 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/RegFile.scala 19:21]
      regs_31 <= 32'h0; // @[src/main/scala/rv32i/RegFile.scala 19:21]
    end else if (io_we & io_waddr != 5'h0) begin // @[src/main/scala/rv32i/RegFile.scala 24:35]
      if (5'h1f == io_waddr) begin // @[src/main/scala/rv32i/RegFile.scala 25:20]
        regs_31 <= io_wdata; // @[src/main/scala/rv32i/RegFile.scala 25:20]
      end
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  regs_0 = _RAND_0[31:0];
  _RAND_1 = {1{`RANDOM}};
  regs_1 = _RAND_1[31:0];
  _RAND_2 = {1{`RANDOM}};
  regs_2 = _RAND_2[31:0];
  _RAND_3 = {1{`RANDOM}};
  regs_3 = _RAND_3[31:0];
  _RAND_4 = {1{`RANDOM}};
  regs_4 = _RAND_4[31:0];
  _RAND_5 = {1{`RANDOM}};
  regs_5 = _RAND_5[31:0];
  _RAND_6 = {1{`RANDOM}};
  regs_6 = _RAND_6[31:0];
  _RAND_7 = {1{`RANDOM}};
  regs_7 = _RAND_7[31:0];
  _RAND_8 = {1{`RANDOM}};
  regs_8 = _RAND_8[31:0];
  _RAND_9 = {1{`RANDOM}};
  regs_9 = _RAND_9[31:0];
  _RAND_10 = {1{`RANDOM}};
  regs_10 = _RAND_10[31:0];
  _RAND_11 = {1{`RANDOM}};
  regs_11 = _RAND_11[31:0];
  _RAND_12 = {1{`RANDOM}};
  regs_12 = _RAND_12[31:0];
  _RAND_13 = {1{`RANDOM}};
  regs_13 = _RAND_13[31:0];
  _RAND_14 = {1{`RANDOM}};
  regs_14 = _RAND_14[31:0];
  _RAND_15 = {1{`RANDOM}};
  regs_15 = _RAND_15[31:0];
  _RAND_16 = {1{`RANDOM}};
  regs_16 = _RAND_16[31:0];
  _RAND_17 = {1{`RANDOM}};
  regs_17 = _RAND_17[31:0];
  _RAND_18 = {1{`RANDOM}};
  regs_18 = _RAND_18[31:0];
  _RAND_19 = {1{`RANDOM}};
  regs_19 = _RAND_19[31:0];
  _RAND_20 = {1{`RANDOM}};
  regs_20 = _RAND_20[31:0];
  _RAND_21 = {1{`RANDOM}};
  regs_21 = _RAND_21[31:0];
  _RAND_22 = {1{`RANDOM}};
  regs_22 = _RAND_22[31:0];
  _RAND_23 = {1{`RANDOM}};
  regs_23 = _RAND_23[31:0];
  _RAND_24 = {1{`RANDOM}};
  regs_24 = _RAND_24[31:0];
  _RAND_25 = {1{`RANDOM}};
  regs_25 = _RAND_25[31:0];
  _RAND_26 = {1{`RANDOM}};
  regs_26 = _RAND_26[31:0];
  _RAND_27 = {1{`RANDOM}};
  regs_27 = _RAND_27[31:0];
  _RAND_28 = {1{`RANDOM}};
  regs_28 = _RAND_28[31:0];
  _RAND_29 = {1{`RANDOM}};
  regs_29 = _RAND_29[31:0];
  _RAND_30 = {1{`RANDOM}};
  regs_30 = _RAND_30[31:0];
  _RAND_31 = {1{`RANDOM}};
  regs_31 = _RAND_31[31:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module Alu(
  input  [3:0]  io_op, // @[src/main/scala/rv32i/Alu.scala 8:14]
  input  [31:0] io_a, // @[src/main/scala/rv32i/Alu.scala 8:14]
  input  [31:0] io_b, // @[src/main/scala/rv32i/Alu.scala 8:14]
  output [31:0] io_y // @[src/main/scala/rv32i/Alu.scala 8:14]
);
  wire [4:0] sh = io_b[4:0]; // @[src/main/scala/rv32i/Alu.scala 15:16]
  wire [31:0] _io_y_T_1 = io_a + io_b; // @[src/main/scala/rv32i/Alu.scala 16:16]
  wire [31:0] _io_y_T_5 = io_a - io_b; // @[src/main/scala/rv32i/Alu.scala 19:35]
  wire [62:0] _GEN_10 = {{31'd0}, io_a}; // @[src/main/scala/rv32i/Alu.scala 20:36]
  wire [62:0] _io_y_T_6 = _GEN_10 << sh; // @[src/main/scala/rv32i/Alu.scala 20:36]
  wire [31:0] _io_y_T_8 = io_a; // @[src/main/scala/rv32i/Alu.scala 21:36]
  wire [31:0] _io_y_T_9 = io_b; // @[src/main/scala/rv32i/Alu.scala 21:50]
  wire [31:0] _io_y_T_12 = io_a ^ io_b; // @[src/main/scala/rv32i/Alu.scala 23:35]
  wire [31:0] _io_y_T_13 = io_a >> sh; // @[src/main/scala/rv32i/Alu.scala 24:35]
  wire [31:0] _io_y_T_16 = $signed(io_a) >>> sh; // @[src/main/scala/rv32i/Alu.scala 25:50]
  wire [31:0] _io_y_T_17 = io_a | io_b; // @[src/main/scala/rv32i/Alu.scala 26:35]
  wire [31:0] _io_y_T_18 = io_a & io_b; // @[src/main/scala/rv32i/Alu.scala 27:35]
  wire [31:0] _GEN_0 = 4'h9 == io_op ? _io_y_T_18 : _io_y_T_1; // @[src/main/scala/rv32i/Alu.scala 17:17 27:27 16:8]
  wire [31:0] _GEN_1 = 4'h8 == io_op ? _io_y_T_17 : _GEN_0; // @[src/main/scala/rv32i/Alu.scala 17:17 26:27]
  wire [31:0] _GEN_2 = 4'h7 == io_op ? _io_y_T_16 : _GEN_1; // @[src/main/scala/rv32i/Alu.scala 17:17 25:27]
  wire [31:0] _GEN_3 = 4'h6 == io_op ? _io_y_T_13 : _GEN_2; // @[src/main/scala/rv32i/Alu.scala 17:17 24:27]
  wire [31:0] _GEN_4 = 4'h5 == io_op ? _io_y_T_12 : _GEN_3; // @[src/main/scala/rv32i/Alu.scala 17:17 23:27]
  wire [31:0] _GEN_5 = 4'h4 == io_op ? {{31'd0}, io_a < io_b} : _GEN_4; // @[src/main/scala/rv32i/Alu.scala 17:17 22:27]
  wire [31:0] _GEN_6 = 4'h3 == io_op ? {{31'd0}, $signed(_io_y_T_8) < $signed(_io_y_T_9)} : _GEN_5; // @[src/main/scala/rv32i/Alu.scala 17:17 21:27]
  wire [31:0] _GEN_7 = 4'h2 == io_op ? _io_y_T_6[31:0] : _GEN_6; // @[src/main/scala/rv32i/Alu.scala 17:17 20:27]
  wire [31:0] _GEN_8 = 4'h1 == io_op ? _io_y_T_5 : _GEN_7; // @[src/main/scala/rv32i/Alu.scala 17:17 19:27]
  assign io_y = 4'h0 == io_op ? _io_y_T_1 : _GEN_8; // @[src/main/scala/rv32i/Alu.scala 17:17 18:27]
endmodule
module CsrFile(
  input         clock,
  input         reset,
  input  [11:0] io_addr, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input         io_en, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input  [1:0]  io_op, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input  [31:0] io_src, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input         io_wrEn, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  output [31:0] io_rdata, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  output        io_illegal, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input         io_commit, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input         io_trapEnter, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input  [31:0] io_trapCause, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input  [31:0] io_trapPc, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input  [31:0] io_trapVal, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input         io_mretEnter, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  output [31:0] io_mtvecBase, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  output [31:0] io_mepc, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input         io_mtip, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  output        io_irqPending, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  input  [4:0]  io_fflagsSet, // @[src/main/scala/rv32i/CsrFile.scala 23:14]
  output [2:0]  io_frm // @[src/main/scala/rv32i/CsrFile.scala 23:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [63:0] _RAND_8;
  reg [63:0] _RAND_9;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
`endif // RANDOMIZE_REG_INIT
  reg  mie_; // @[src/main/scala/rv32i/CsrFile.scala 45:25]
  reg  mpie; // @[src/main/scala/rv32i/CsrFile.scala 46:25]
  reg [31:0] mieReg; // @[src/main/scala/rv32i/CsrFile.scala 47:25]
  reg [31:0] mtvec; // @[src/main/scala/rv32i/CsrFile.scala 48:25]
  reg [31:0] mscratch; // @[src/main/scala/rv32i/CsrFile.scala 49:25]
  reg [31:0] mepc; // @[src/main/scala/rv32i/CsrFile.scala 50:25]
  reg [31:0] mcause; // @[src/main/scala/rv32i/CsrFile.scala 51:25]
  reg [31:0] mtval; // @[src/main/scala/rv32i/CsrFile.scala 52:25]
  reg [63:0] mcycle; // @[src/main/scala/rv32i/CsrFile.scala 53:25]
  reg [63:0] minstret; // @[src/main/scala/rv32i/CsrFile.scala 54:25]
  reg [4:0] fflags; // @[src/main/scala/rv32i/CsrFile.scala 55:25]
  reg [2:0] frmReg; // @[src/main/scala/rv32i/CsrFile.scala 56:25]
  wire [31:0] mstatus = {24'h800078,mpie,3'h0,mie_,3'h0}; // @[src/main/scala/rv32i/CsrFile.scala 59:20]
  wire [31:0] _T = {27'h0,fflags}; // @[src/main/scala/rv32i/CsrFile.scala 63:23]
  wire [31:0] _T_1 = {29'h0,frmReg}; // @[src/main/scala/rv32i/CsrFile.scala 64:23]
  wire [31:0] _T_2 = {24'h0,frmReg,fflags}; // @[src/main/scala/rv32i/CsrFile.scala 65:23]
  wire [31:0] _T_3 = {24'h0,io_mtip,7'h0}; // @[src/main/scala/rv32i/CsrFile.scala 75:23]
  wire  hit_0 = io_addr == 12'h1; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_1 = io_addr == 12'h2; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_2 = io_addr == 12'h3; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_3 = io_addr == 12'h300; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_4 = io_addr == 12'h301; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_5 = io_addr == 12'h304; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_6 = io_addr == 12'h305; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_7 = io_addr == 12'h310; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_8 = io_addr == 12'h340; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_9 = io_addr == 12'h341; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_10 = io_addr == 12'h342; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_11 = io_addr == 12'h343; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_12 = io_addr == 12'h344; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_13 = io_addr == 12'hb00; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_14 = io_addr == 12'hb80; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_15 = io_addr == 12'hb02; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_16 = io_addr == 12'hb82; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_17 = io_addr == 12'hc00; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_18 = io_addr == 12'hc80; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_19 = io_addr == 12'hc02; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_20 = io_addr == 12'hc82; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_21 = io_addr == 12'hf11; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_22 = io_addr == 12'hf12; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_23 = io_addr == 12'hf13; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  hit_24 = io_addr == 12'hf14; // @[src/main/scala/rv32i/CsrFile.scala 90:53]
  wire  known = hit_0 | hit_1 | hit_2 | hit_3 | hit_4 | hit_5 | hit_6 | hit_7 | hit_8 | hit_9 | hit_10 | hit_11 | hit_12
     | hit_13 | hit_14 | hit_15 | hit_16 | hit_17 | hit_18 | hit_19 | hit_20 | hit_21 | hit_22 | hit_23 | hit_24; // @[src/main/scala/rv32i/CsrFile.scala 91:31]
  wire [31:0] _old_T = hit_0 ? _T : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_1 = hit_1 ? _T_1 : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_2 = hit_2 ? _T_2 : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_3 = hit_3 ? mstatus : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_4 = hit_4 ? 32'h40001120 : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_5 = hit_5 ? mieReg : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_6 = hit_6 ? mtvec : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_8 = hit_8 ? mscratch : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_9 = hit_9 ? mepc : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_10 = hit_10 ? mcause : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_11 = hit_11 ? mtval : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_12 = hit_12 ? _T_3 : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_13 = hit_13 ? mcycle[31:0] : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_14 = hit_14 ? mcycle[63:32] : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_15 = hit_15 ? minstret[31:0] : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_16 = hit_16 ? minstret[63:32] : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_17 = hit_17 ? mcycle[31:0] : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_18 = hit_18 ? mcycle[63:32] : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_19 = hit_19 ? minstret[31:0] : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_20 = hit_20 ? minstret[63:32] : 32'h0; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_25 = _old_T | _old_T_1; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_26 = _old_T_25 | _old_T_2; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_27 = _old_T_26 | _old_T_3; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_28 = _old_T_27 | _old_T_4; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_29 = _old_T_28 | _old_T_5; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_30 = _old_T_29 | _old_T_6; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_32 = _old_T_30 | _old_T_8; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_33 = _old_T_32 | _old_T_9; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_34 = _old_T_33 | _old_T_10; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_35 = _old_T_34 | _old_T_11; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_36 = _old_T_35 | _old_T_12; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_37 = _old_T_36 | _old_T_13; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_38 = _old_T_37 | _old_T_14; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_39 = _old_T_38 | _old_T_15; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_40 = _old_T_39 | _old_T_16; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_41 = _old_T_40 | _old_T_17; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_42 = _old_T_41 | _old_T_18; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] _old_T_43 = _old_T_42 | _old_T_19; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire [31:0] old = _old_T_43 | _old_T_20; // @[src/main/scala/chisel3/util/Mux.scala 30:73]
  wire  readOnly = io_addr[11:10] == 2'h3; // @[src/main/scala/rv32i/CsrFile.scala 93:34]
  wire [31:0] _wval_T = old | io_src; // @[src/main/scala/rv32i/CsrFile.scala 99:17]
  wire [31:0] _wval_T_1 = ~io_src; // @[src/main/scala/rv32i/CsrFile.scala 100:19]
  wire [31:0] _wval_T_2 = old & _wval_T_1; // @[src/main/scala/rv32i/CsrFile.scala 100:17]
  wire [31:0] _wval_T_6 = 2'h2 == io_op ? _wval_T : io_src; // @[src/main/scala/rv32i/CsrFile.scala 97:38]
  wire [31:0] wval = 2'h3 == io_op ? _wval_T_2 : _wval_T_6; // @[src/main/scala/rv32i/CsrFile.scala 97:38]
  wire  doWrite = io_en & io_wrEn & io_commit & ~io_illegal; // @[src/main/scala/rv32i/CsrFile.scala 102:47]
  wire [63:0] cycleInc = mcycle + 64'h1; // @[src/main/scala/rv32i/CsrFile.scala 106:27]
  wire [63:0] _GEN_20 = {{63'd0}, io_commit}; // @[src/main/scala/rv32i/CsrFile.scala 107:29]
  wire [63:0] instretInc = minstret + _GEN_20; // @[src/main/scala/rv32i/CsrFile.scala 107:29]
  wire  _mcycle_T_1 = doWrite & hit_13; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire [63:0] _mcycle_T_3 = {cycleInc[63:32],wval}; // @[src/main/scala/rv32i/CsrFile.scala 109:24]
  wire  _mcycle_T_5 = doWrite & hit_14; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire [63:0] _mcycle_T_7 = {wval,cycleInc[31:0]}; // @[src/main/scala/rv32i/CsrFile.scala 110:32]
  wire  _minstret_T_1 = doWrite & hit_15; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire [63:0] _minstret_T_3 = {instretInc[63:32],wval}; // @[src/main/scala/rv32i/CsrFile.scala 113:26]
  wire  _minstret_T_5 = doWrite & hit_16; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire [63:0] _minstret_T_7 = {wval,instretInc[31:0]}; // @[src/main/scala/rv32i/CsrFile.scala 114:34]
  wire  _T_13 = doWrite & hit_3; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire  _GEN_1 = _T_13 ? wval[7] : mpie; // @[src/main/scala/rv32i/CsrFile.scala 118:{23,47} 46:25]
  wire  _T_15 = doWrite & hit_5; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire [31:0] _mieReg_T = wval & 32'h888; // @[src/main/scala/rv32i/CsrFile.scala 119:40]
  wire  _T_17 = doWrite & hit_6; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire [31:0] _mtvec_T_1 = {wval[31:2],2'h0}; // @[src/main/scala/rv32i/CsrFile.scala 120:37]
  wire  _T_19 = doWrite & hit_8; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire  _T_21 = doWrite & hit_9; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire  _T_23 = doWrite & hit_10; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire  _T_25 = doWrite & hit_11; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire [4:0] _fflags_T = fflags | io_fflagsSet; // @[src/main/scala/rv32i/CsrFile.scala 128:38]
  wire  _T_27 = doWrite & hit_0; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire  _T_29 = doWrite & hit_1; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire  _T_31 = doWrite & hit_2; // @[src/main/scala/rv32i/CsrFile.scala 103:34]
  wire  _GEN_14 = io_mretEnter | _GEN_1; // @[src/main/scala/rv32i/CsrFile.scala 142:28 144:10]
  assign io_rdata = known ? old : 32'h0; // @[src/main/scala/rv32i/CsrFile.scala 94:20]
  assign io_illegal = io_en & (~known | readOnly & io_wrEn); // @[src/main/scala/rv32i/CsrFile.scala 95:23]
  assign io_mtvecBase = mtvec; // @[src/main/scala/rv32i/CsrFile.scala 147:16]
  assign io_mepc = mepc; // @[src/main/scala/rv32i/CsrFile.scala 148:16]
  assign io_irqPending = mie_ & mieReg[7] & io_mtip; // @[src/main/scala/rv32i/CsrFile.scala 133:38]
  assign io_frm = frmReg; // @[src/main/scala/rv32i/CsrFile.scala 132:10]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 45:25]
      mie_ <= 1'h0; // @[src/main/scala/rv32i/CsrFile.scala 45:25]
    end else if (io_trapEnter) begin // @[src/main/scala/rv32i/CsrFile.scala 136:22]
      mie_ <= 1'h0; // @[src/main/scala/rv32i/CsrFile.scala 141:12]
    end else if (io_mretEnter) begin // @[src/main/scala/rv32i/CsrFile.scala 142:28]
      mie_ <= mpie; // @[src/main/scala/rv32i/CsrFile.scala 143:10]
    end else if (_T_13) begin // @[src/main/scala/rv32i/CsrFile.scala 118:23]
      mie_ <= wval[3]; // @[src/main/scala/rv32i/CsrFile.scala 118:30]
    end
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 46:25]
      mpie <= 1'h0; // @[src/main/scala/rv32i/CsrFile.scala 46:25]
    end else if (io_trapEnter) begin // @[src/main/scala/rv32i/CsrFile.scala 136:22]
      mpie <= mie_; // @[src/main/scala/rv32i/CsrFile.scala 140:12]
    end else begin
      mpie <= _GEN_14;
    end
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 47:25]
      mieReg <= 32'h0; // @[src/main/scala/rv32i/CsrFile.scala 47:25]
    end else if (_T_15) begin // @[src/main/scala/rv32i/CsrFile.scala 119:23]
      mieReg <= _mieReg_T; // @[src/main/scala/rv32i/CsrFile.scala 119:32]
    end
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 48:25]
      mtvec <= 32'h0; // @[src/main/scala/rv32i/CsrFile.scala 48:25]
    end else if (_T_17) begin // @[src/main/scala/rv32i/CsrFile.scala 120:23]
      mtvec <= _mtvec_T_1; // @[src/main/scala/rv32i/CsrFile.scala 120:31]
    end
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 49:25]
      mscratch <= 32'h0; // @[src/main/scala/rv32i/CsrFile.scala 49:25]
    end else if (_T_19) begin // @[src/main/scala/rv32i/CsrFile.scala 121:24]
      if (2'h3 == io_op) begin // @[src/main/scala/rv32i/CsrFile.scala 97:38]
        mscratch <= _wval_T_2;
      end else if (2'h2 == io_op) begin // @[src/main/scala/rv32i/CsrFile.scala 97:38]
        mscratch <= _wval_T;
      end else begin
        mscratch <= io_src;
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 50:25]
      mepc <= 32'h0; // @[src/main/scala/rv32i/CsrFile.scala 50:25]
    end else if (io_trapEnter) begin // @[src/main/scala/rv32i/CsrFile.scala 136:22]
      mepc <= io_trapPc; // @[src/main/scala/rv32i/CsrFile.scala 137:12]
    end else if (_T_21) begin // @[src/main/scala/rv32i/CsrFile.scala 122:23]
      mepc <= _mtvec_T_1; // @[src/main/scala/rv32i/CsrFile.scala 122:30]
    end
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 51:25]
      mcause <= 32'h0; // @[src/main/scala/rv32i/CsrFile.scala 51:25]
    end else if (io_trapEnter) begin // @[src/main/scala/rv32i/CsrFile.scala 136:22]
      mcause <= io_trapCause; // @[src/main/scala/rv32i/CsrFile.scala 138:12]
    end else if (_T_23) begin // @[src/main/scala/rv32i/CsrFile.scala 123:23]
      if (2'h3 == io_op) begin // @[src/main/scala/rv32i/CsrFile.scala 97:38]
        mcause <= _wval_T_2;
      end else begin
        mcause <= _wval_T_6;
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 52:25]
      mtval <= 32'h0; // @[src/main/scala/rv32i/CsrFile.scala 52:25]
    end else if (io_trapEnter) begin // @[src/main/scala/rv32i/CsrFile.scala 136:22]
      mtval <= io_trapVal; // @[src/main/scala/rv32i/CsrFile.scala 139:12]
    end else if (_T_25) begin // @[src/main/scala/rv32i/CsrFile.scala 124:23]
      if (2'h3 == io_op) begin // @[src/main/scala/rv32i/CsrFile.scala 97:38]
        mtval <= _wval_T_2;
      end else begin
        mtval <= _wval_T_6;
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 53:25]
      mcycle <= 64'h0; // @[src/main/scala/rv32i/CsrFile.scala 53:25]
    end else if (_mcycle_T_1) begin // @[src/main/scala/chisel3/util/Mux.scala 141:16]
      mcycle <= _mcycle_T_3;
    end else if (_mcycle_T_5) begin // @[src/main/scala/chisel3/util/Mux.scala 141:16]
      mcycle <= _mcycle_T_7;
    end else begin
      mcycle <= cycleInc;
    end
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 54:25]
      minstret <= 64'h0; // @[src/main/scala/rv32i/CsrFile.scala 54:25]
    end else if (_minstret_T_1) begin // @[src/main/scala/chisel3/util/Mux.scala 141:16]
      minstret <= _minstret_T_3;
    end else if (_minstret_T_5) begin // @[src/main/scala/chisel3/util/Mux.scala 141:16]
      minstret <= _minstret_T_7;
    end else begin
      minstret <= instretInc;
    end
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 55:25]
      fflags <= 5'h0; // @[src/main/scala/rv32i/CsrFile.scala 55:25]
    end else if (_T_31) begin // @[src/main/scala/rv32i/CsrFile.scala 131:22]
      fflags <= wval[4:0]; // @[src/main/scala/rv32i/CsrFile.scala 131:53]
    end else if (_T_27) begin // @[src/main/scala/rv32i/CsrFile.scala 129:22]
      fflags <= wval[4:0]; // @[src/main/scala/rv32i/CsrFile.scala 129:31]
    end else if (io_commit) begin // @[src/main/scala/rv32i/CsrFile.scala 128:19]
      fflags <= _fflags_T; // @[src/main/scala/rv32i/CsrFile.scala 128:28]
    end
    if (reset) begin // @[src/main/scala/rv32i/CsrFile.scala 56:25]
      frmReg <= 3'h0; // @[src/main/scala/rv32i/CsrFile.scala 56:25]
    end else if (_T_31) begin // @[src/main/scala/rv32i/CsrFile.scala 131:22]
      frmReg <= wval[7:5]; // @[src/main/scala/rv32i/CsrFile.scala 131:31]
    end else if (_T_29) begin // @[src/main/scala/rv32i/CsrFile.scala 130:22]
      frmReg <= wval[2:0]; // @[src/main/scala/rv32i/CsrFile.scala 130:31]
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  mie_ = _RAND_0[0:0];
  _RAND_1 = {1{`RANDOM}};
  mpie = _RAND_1[0:0];
  _RAND_2 = {1{`RANDOM}};
  mieReg = _RAND_2[31:0];
  _RAND_3 = {1{`RANDOM}};
  mtvec = _RAND_3[31:0];
  _RAND_4 = {1{`RANDOM}};
  mscratch = _RAND_4[31:0];
  _RAND_5 = {1{`RANDOM}};
  mepc = _RAND_5[31:0];
  _RAND_6 = {1{`RANDOM}};
  mcause = _RAND_6[31:0];
  _RAND_7 = {1{`RANDOM}};
  mtval = _RAND_7[31:0];
  _RAND_8 = {2{`RANDOM}};
  mcycle = _RAND_8[63:0];
  _RAND_9 = {2{`RANDOM}};
  minstret = _RAND_9[63:0];
  _RAND_10 = {1{`RANDOM}};
  fflags = _RAND_10[4:0];
  _RAND_11 = {1{`RANDOM}};
  frmReg = _RAND_11[2:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module Multiplier(
  input  [1:0]  io_fn, // @[src/main/scala/rv32i/Multiplier.scala 17:14]
  input  [31:0] io_a, // @[src/main/scala/rv32i/Multiplier.scala 17:14]
  input  [31:0] io_b, // @[src/main/scala/rv32i/Multiplier.scala 17:14]
  output [31:0] io_result // @[src/main/scala/rv32i/Multiplier.scala 17:14]
);
  wire  _aSigned_T = io_fn == 2'h1; // @[src/main/scala/rv32i/Multiplier.scala 24:23]
  wire  aSigned = io_fn == 2'h1 | io_fn == 2'h2; // @[src/main/scala/rv32i/Multiplier.scala 24:31]
  wire  _aExt_T_1 = aSigned & io_a[31]; // @[src/main/scala/rv32i/Multiplier.scala 26:29]
  wire [32:0] aExt = {_aExt_T_1,io_a}; // @[src/main/scala/rv32i/Multiplier.scala 26:48]
  wire  _bExt_T_1 = _aSigned_T & io_b[31]; // @[src/main/scala/rv32i/Multiplier.scala 27:29]
  wire [32:0] bExt = {_bExt_T_1,io_b}; // @[src/main/scala/rv32i/Multiplier.scala 27:48]
  wire [65:0] product = $signed(aExt) * $signed(bExt); // @[src/main/scala/rv32i/Multiplier.scala 28:31]
  assign io_result = io_fn == 2'h0 ? product[31:0] : product[63:32]; // @[src/main/scala/rv32i/Multiplier.scala 30:19]
endmodule
module DivUnit(
  input         clock,
  input         reset,
  output        io_req_ready, // @[src/main/scala/rv32i/DivUnit.scala 37:14]
  input         io_req_valid, // @[src/main/scala/rv32i/DivUnit.scala 37:14]
  input  [1:0]  io_req_bits_op, // @[src/main/scala/rv32i/DivUnit.scala 37:14]
  input  [31:0] io_req_bits_a, // @[src/main/scala/rv32i/DivUnit.scala 37:14]
  input  [31:0] io_req_bits_b, // @[src/main/scala/rv32i/DivUnit.scala 37:14]
  output        io_resp_valid, // @[src/main/scala/rv32i/DivUnit.scala 37:14]
  output [31:0] io_resp_bits, // @[src/main/scala/rv32i/DivUnit.scala 37:14]
  input         io_kill, // @[src/main/scala/rv32i/DivUnit.scala 37:14]
  output        io_busy // @[src/main/scala/rv32i/DivUnit.scala 37:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
`endif // RANDOMIZE_REG_INIT
  reg [1:0] state; // @[src/main/scala/rv32i/DivUnit.scala 45:30]
  reg [31:0] quot; // @[src/main/scala/rv32i/DivUnit.scala 50:28]
  reg [31:0] rem; // @[src/main/scala/rv32i/DivUnit.scala 51:28]
  reg [31:0] divisor; // @[src/main/scala/rv32i/DivUnit.scala 52:28]
  reg [4:0] count; // @[src/main/scala/rv32i/DivUnit.scala 53:28]
  reg  negQ; // @[src/main/scala/rv32i/DivUnit.scala 54:28]
  reg  negR; // @[src/main/scala/rv32i/DivUnit.scala 55:28]
  reg  wantRem; // @[src/main/scala/rv32i/DivUnit.scala 56:28]
  reg [31:0] result; // @[src/main/scala/rv32i/DivUnit.scala 57:28]
  wire  _io_resp_valid_T = state == 2'h2; // @[src/main/scala/rv32i/DivUnit.scala 60:26]
  wire  _T = io_req_ready & io_req_valid; // @[src/main/scala/chisel3/util/Decoupled.scala 57:35]
  wire  signed_ = ~io_req_bits_op[0]; // @[src/main/scala/rv32i/DivUnit.scala 68:18]
  wire  isRem = io_req_bits_op[1]; // @[src/main/scala/rv32i/DivUnit.scala 69:32]
  wire  negA = signed_ & io_req_bits_a[31]; // @[src/main/scala/rv32i/DivUnit.scala 70:25]
  wire  negB = signed_ & io_req_bits_b[31]; // @[src/main/scala/rv32i/DivUnit.scala 71:25]
  wire [31:0] _quot_T_1 = 32'h0 - io_req_bits_a; // @[src/main/scala/rv32i/DivUnit.scala 76:38]
  wire [31:0] _divisor_T_1 = 32'h0 - io_req_bits_b; // @[src/main/scala/rv32i/DivUnit.scala 77:38]
  wire [31:0] _result_T = isRem ? io_req_bits_a : 32'hffffffff; // @[src/main/scala/rv32i/DivUnit.scala 82:20]
  wire [31:0] _result_T_1 = isRem ? 32'h0 : 32'h80000000; // @[src/main/scala/rv32i/DivUnit.scala 85:20]
  wire [31:0] _GEN_0 = signed_ & io_req_bits_a == 32'h80000000 & io_req_bits_b == 32'hffffffff ? _result_T_1 : result; // @[src/main/scala/rv32i/DivUnit.scala 84:57 85:14 57:28]
  wire [1:0] _GEN_1 = signed_ & io_req_bits_a == 32'h80000000 & io_req_bits_b == 32'hffffffff ? 2'h2 : 2'h1; // @[src/main/scala/rv32i/DivUnit.scala 84:57 86:14 88:13]
  wire [31:0] _GEN_2 = io_req_bits_b == 32'h0 ? _result_T : _GEN_0; // @[src/main/scala/rv32i/DivUnit.scala 81:21 82:14]
  wire [1:0] _GEN_3 = io_req_bits_b == 32'h0 ? 2'h2 : _GEN_1; // @[src/main/scala/rv32i/DivUnit.scala 81:21 83:14]
  wire [31:0] _GEN_11 = _T ? _GEN_2 : result; // @[src/main/scala/rv32i/DivUnit.scala 65:21 57:28]
  wire [1:0] _GEN_12 = _T ? _GEN_3 : state; // @[src/main/scala/rv32i/DivUnit.scala 65:21 45:30]
  wire [32:0] shifted = {rem,quot[31]}; // @[src/main/scala/rv32i/DivUnit.scala 94:23]
  wire [32:0] _GEN_22 = {{1'd0}, divisor}; // @[src/main/scala/rv32i/DivUnit.scala 95:28]
  wire  fits = shifted >= _GEN_22; // @[src/main/scala/rv32i/DivUnit.scala 95:28]
  wire [32:0] _nextRem_T_1 = shifted - _GEN_22; // @[src/main/scala/rv32i/DivUnit.scala 96:38]
  wire [32:0] _nextRem_T_2 = fits ? _nextRem_T_1 : shifted; // @[src/main/scala/rv32i/DivUnit.scala 96:23]
  wire [31:0] nextRem = _nextRem_T_2[31:0]; // @[src/main/scala/rv32i/DivUnit.scala 96:57]
  wire [31:0] nextQuot = {quot[30:0],fits}; // @[src/main/scala/rv32i/DivUnit.scala 97:23]
  wire [4:0] _count_T_1 = count + 5'h1; // @[src/main/scala/rv32i/DivUnit.scala 101:20]
  wire [31:0] _q_T_1 = 32'h0 - nextQuot; // @[src/main/scala/rv32i/DivUnit.scala 104:37]
  wire [31:0] _r_T_1 = 32'h0 - nextRem; // @[src/main/scala/rv32i/DivUnit.scala 105:37]
  wire [1:0] _GEN_14 = count == 5'h1f ? 2'h2 : _GEN_12; // @[src/main/scala/rv32i/DivUnit.scala 103:34 107:14]
  assign io_req_ready = state == 2'h0; // @[src/main/scala/rv32i/DivUnit.scala 59:26]
  assign io_resp_valid = state == 2'h2; // @[src/main/scala/rv32i/DivUnit.scala 60:26]
  assign io_resp_bits = result; // @[src/main/scala/rv32i/DivUnit.scala 61:17]
  assign io_busy = state != 2'h0; // @[src/main/scala/rv32i/DivUnit.scala 62:26]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/DivUnit.scala 45:30]
      state <= 2'h0; // @[src/main/scala/rv32i/DivUnit.scala 45:30]
    end else if (io_kill) begin // @[src/main/scala/rv32i/DivUnit.scala 115:17]
      state <= 2'h0; // @[src/main/scala/rv32i/DivUnit.scala 116:11]
    end else if (_io_resp_valid_T) begin // @[src/main/scala/rv32i/DivUnit.scala 111:25]
      state <= 2'h0; // @[src/main/scala/rv32i/DivUnit.scala 112:11]
    end else if (state == 2'h1) begin // @[src/main/scala/rv32i/DivUnit.scala 93:25]
      state <= _GEN_14;
    end else begin
      state <= _GEN_12;
    end
    if (state == 2'h1) begin // @[src/main/scala/rv32i/DivUnit.scala 93:25]
      quot <= nextQuot; // @[src/main/scala/rv32i/DivUnit.scala 100:11]
    end else if (_T) begin // @[src/main/scala/rv32i/DivUnit.scala 65:21]
      if (negA) begin // @[src/main/scala/rv32i/DivUnit.scala 76:19]
        quot <= _quot_T_1;
      end else begin
        quot <= io_req_bits_a;
      end
    end
    if (state == 2'h1) begin // @[src/main/scala/rv32i/DivUnit.scala 93:25]
      rem <= nextRem; // @[src/main/scala/rv32i/DivUnit.scala 99:11]
    end else if (_T) begin // @[src/main/scala/rv32i/DivUnit.scala 65:21]
      rem <= 32'h0; // @[src/main/scala/rv32i/DivUnit.scala 78:13]
    end
    if (_T) begin // @[src/main/scala/rv32i/DivUnit.scala 65:21]
      if (negB) begin // @[src/main/scala/rv32i/DivUnit.scala 77:19]
        divisor <= _divisor_T_1;
      end else begin
        divisor <= io_req_bits_b;
      end
    end
    if (state == 2'h1) begin // @[src/main/scala/rv32i/DivUnit.scala 93:25]
      count <= _count_T_1; // @[src/main/scala/rv32i/DivUnit.scala 101:11]
    end else if (_T) begin // @[src/main/scala/rv32i/DivUnit.scala 65:21]
      count <= 5'h0; // @[src/main/scala/rv32i/DivUnit.scala 79:13]
    end
    if (_T) begin // @[src/main/scala/rv32i/DivUnit.scala 65:21]
      negQ <= negA != negB; // @[src/main/scala/rv32i/DivUnit.scala 74:13]
    end
    if (_T) begin // @[src/main/scala/rv32i/DivUnit.scala 65:21]
      negR <= negA; // @[src/main/scala/rv32i/DivUnit.scala 75:13]
    end
    if (_T) begin // @[src/main/scala/rv32i/DivUnit.scala 65:21]
      wantRem <= isRem; // @[src/main/scala/rv32i/DivUnit.scala 73:13]
    end
    if (state == 2'h1) begin // @[src/main/scala/rv32i/DivUnit.scala 93:25]
      if (count == 5'h1f) begin // @[src/main/scala/rv32i/DivUnit.scala 103:34]
        if (wantRem) begin // @[src/main/scala/rv32i/DivUnit.scala 106:20]
          if (negR) begin // @[src/main/scala/rv32i/DivUnit.scala 105:18]
            result <= _r_T_1;
          end else begin
            result <= nextRem;
          end
        end else if (negQ) begin // @[src/main/scala/rv32i/DivUnit.scala 104:18]
          result <= _q_T_1;
        end else begin
          result <= nextQuot;
        end
      end else begin
        result <= _GEN_11;
      end
    end else begin
      result <= _GEN_11;
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  state = _RAND_0[1:0];
  _RAND_1 = {1{`RANDOM}};
  quot = _RAND_1[31:0];
  _RAND_2 = {1{`RANDOM}};
  rem = _RAND_2[31:0];
  _RAND_3 = {1{`RANDOM}};
  divisor = _RAND_3[31:0];
  _RAND_4 = {1{`RANDOM}};
  count = _RAND_4[4:0];
  _RAND_5 = {1{`RANDOM}};
  negQ = _RAND_5[0:0];
  _RAND_6 = {1{`RANDOM}};
  negR = _RAND_6[0:0];
  _RAND_7 = {1{`RANDOM}};
  wantRem = _RAND_7[0:0];
  _RAND_8 = {1{`RANDOM}};
  result = _RAND_8[31:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module FDecoder(
  input  [31:0] io_inst, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  input  [2:0]  io_frm, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output        io_isF, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output        io_illegal, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output [2:0]  io_rm, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output        io_useFpu, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output [3:0]  io_fpuOp, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output        io_useMisc, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output [2:0]  io_miscOp, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output        io_mvXW, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output        io_mvWX, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output        io_intSrc, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output        io_writesX, // @[src/main/scala/rv32i/FDecoder.scala 25:14]
  output        io_writesF // @[src/main/scala/rv32i/FDecoder.scala 25:14]
);
  wire [6:0] opcode = io_inst[6:0]; // @[src/main/scala/rv32i/FDecoder.scala 45:20]
  wire [2:0] f3 = io_inst[14:12]; // @[src/main/scala/rv32i/FDecoder.scala 46:20]
  wire [4:0] rs2 = io_inst[24:20]; // @[src/main/scala/rv32i/FDecoder.scala 47:20]
  wire [6:0] f7 = io_inst[31:25]; // @[src/main/scala/rv32i/FDecoder.scala 48:20]
  wire  fmtS = io_inst[26:25] == 2'h0; // @[src/main/scala/rv32i/FDecoder.scala 49:29]
  wire  _rmOk_T_1 = f3 == 3'h7; // @[src/main/scala/rv32i/FDecoder.scala 52:41]
  wire  rmOk = f3 <= 3'h4 | f3 == 3'h7 & io_frm <= 3'h4; // @[src/main/scala/rv32i/FDecoder.scala 52:29]
  wire  isLoad = opcode == 7'h7; // @[src/main/scala/rv32i/FDecoder.scala 55:24]
  wire  isStore = opcode == 7'h27; // @[src/main/scala/rv32i/FDecoder.scala 56:24]
  wire  isFma = opcode == 7'h43 | opcode == 7'h47 | opcode == 7'h4b | opcode == 7'h4f; // @[src/main/scala/rv32i/FDecoder.scala 57:102]
  wire  isOpFp = opcode == 7'h53; // @[src/main/scala/rv32i/FDecoder.scala 58:24]
  wire  _T = f3 == 3'h2; // @[src/main/scala/rv32i/FDecoder.scala 72:21]
  wire  _T_1 = isLoad & f3 == 3'h2; // @[src/main/scala/rv32i/FDecoder.scala 72:15]
  wire  _GEN_1 = isStore & _T | _T_1; // @[src/main/scala/rv32i/FDecoder.scala 73:{31,39}]
  wire  _T_4 = isFma & fmtS; // @[src/main/scala/rv32i/FDecoder.scala 74:14]
  wire [2:0] _op_T_3 = 7'h47 == opcode ? 3'h6 : 3'h5; // @[src/main/scala/rv32i/FDecoder.scala 75:45]
  wire [2:0] _op_T_5 = 7'h4b == opcode ? 3'h7 : _op_T_3; // @[src/main/scala/rv32i/FDecoder.scala 75:45]
  wire [3:0] op = 7'h4f == opcode ? 4'h8 : {{1'd0}, _op_T_5}; // @[src/main/scala/rv32i/FDecoder.scala 75:45]
  wire  _GEN_3 = isFma & fmtS ? rmOk : _GEN_1; // @[src/main/scala/rv32i/FDecoder.scala 74:23 78:11]
  wire [3:0] _GEN_5 = isFma & fmtS ? op : 4'h0; // @[src/main/scala/rv32i/FDecoder.scala 74:23 61:34 78:50]
  wire  _GEN_6 = isFma & fmtS | _T_1; // @[src/main/scala/rv32i/FDecoder.scala 74:23 78:68]
  wire  _T_10 = rs2 == 5'h0; // @[src/main/scala/rv32i/FDecoder.scala 86:30]
  wire  _GEN_7 = rs2 == 5'h0 ? rmOk : _GEN_3; // @[src/main/scala/rv32i/FDecoder.scala 69:11 86:39]
  wire  _GEN_8 = rs2 == 5'h0 | _T_4; // @[src/main/scala/rv32i/FDecoder.scala 86:39 69:56]
  wire [3:0] _GEN_9 = rs2 == 5'h0 ? 4'h4 : _GEN_5; // @[src/main/scala/rv32i/FDecoder.scala 86:39 69:76]
  wire  _GEN_10 = rs2 == 5'h0 | _GEN_6; // @[src/main/scala/rv32i/FDecoder.scala 86:39 69:96]
  wire  _T_12 = f3 <= 3'h2; // @[src/main/scala/rv32i/FDecoder.scala 87:29]
  wire  _GEN_11 = f3 <= 3'h2 | _GEN_3; // @[src/main/scala/rv32i/FDecoder.scala 87:{37,45}]
  wire  _GEN_14 = f3 <= 3'h2 | _GEN_6; // @[src/main/scala/rv32i/FDecoder.scala 87:{119,37}]
  wire  _T_14 = f3 <= 3'h1; // @[src/main/scala/rv32i/FDecoder.scala 88:29]
  wire  _GEN_15 = f3 <= 3'h1 | _GEN_3; // @[src/main/scala/rv32i/FDecoder.scala 88:{37,45}]
  wire  _GEN_17 = f3 <= 3'h1 | _GEN_6; // @[src/main/scala/rv32i/FDecoder.scala 88:{121,37}]
  wire [1:0] _GEN_20 = _T_12 ? 2'h2 : 2'h0; // @[src/main/scala/rv32i/FDecoder.scala 62:36 89:{37,88}]
  wire  _T_18 = rs2 <= 5'h1; // @[src/main/scala/rv32i/FDecoder.scala 91:18]
  wire [3:0] _io_fpuOp_T_1 = rs2[0] ? 4'ha : 4'h9; // @[src/main/scala/rv32i/FDecoder.scala 91:63]
  wire  _GEN_21 = rs2 <= 5'h1 ? rmOk : _GEN_3; // @[src/main/scala/rv32i/FDecoder.scala 69:11 91:26]
  wire  _GEN_22 = rs2 <= 5'h1 | _T_4; // @[src/main/scala/rv32i/FDecoder.scala 91:26 69:56]
  wire [3:0] _GEN_23 = rs2 <= 5'h1 ? _io_fpuOp_T_1 : _GEN_5; // @[src/main/scala/rv32i/FDecoder.scala 91:{26,57}]
  wire  _GEN_24 = rs2 <= 5'h1 ? 1'h0 : _GEN_6; // @[src/main/scala/rv32i/FDecoder.scala 91:{119,26}]
  wire [3:0] _io_fpuOp_T_3 = rs2[0] ? 4'hc : 4'hb; // @[src/main/scala/rv32i/FDecoder.scala 94:63]
  wire [3:0] _GEN_28 = _T_18 ? _io_fpuOp_T_3 : _GEN_5; // @[src/main/scala/rv32i/FDecoder.scala 94:{26,57}]
  wire  _GEN_29 = _T_18 | _GEN_6; // @[src/main/scala/rv32i/FDecoder.scala 94:26 69:96]
  wire  _T_24 = _T_10 & f3 == 3'h0; // @[src/main/scala/rv32i/FDecoder.scala 97:26]
  wire  _GEN_31 = _T_10 & f3 == 3'h0 | _GEN_3; // @[src/main/scala/rv32i/FDecoder.scala 97:{41,49}]
  wire  _T_27 = _T_10 & f3 == 3'h1; // @[src/main/scala/rv32i/FDecoder.scala 98:26]
  wire  _GEN_33 = _T_10 & f3 == 3'h1 | _GEN_31; // @[src/main/scala/rv32i/FDecoder.scala 98:{41,49}]
  wire [1:0] _GEN_35 = _T_10 & f3 == 3'h1 ? 2'h3 : 2'h0; // @[src/main/scala/rv32i/FDecoder.scala 62:36 98:{41,92}]
  wire  _GEN_36 = _T_10 & f3 == 3'h1 | _T_24; // @[src/main/scala/rv32i/FDecoder.scala 98:{124,41}]
  wire  _GEN_39 = _T_24 | _GEN_6; // @[src/main/scala/rv32i/FDecoder.scala 100:{102,53}]
  wire  _GEN_40 = 7'h78 == f7 ? _GEN_31 : _GEN_3; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_42 = 7'h78 == f7 ? _GEN_39 : _GEN_6; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_43 = 7'h70 == f7 ? _GEN_33 : _GEN_40; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire [1:0] _GEN_47 = 7'h70 == f7 ? _GEN_35 : 2'h0; // @[src/main/scala/rv32i/FDecoder.scala 81:16 62:36]
  wire  _GEN_48 = 7'h70 == f7 ? 1'h0 : 7'h78 == f7 & _T_24; // @[src/main/scala/rv32i/FDecoder.scala 81:16 63:31]
  wire  _GEN_49 = 7'h70 == f7 ? _GEN_6 : _GEN_42; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_50 = 7'h68 == f7 ? _GEN_21 : _GEN_43; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_51 = 7'h68 == f7 ? _GEN_22 : _T_4; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire [3:0] _GEN_52 = 7'h68 == f7 ? _GEN_28 : _GEN_5; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_53 = 7'h68 == f7 ? _GEN_29 : _GEN_49; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_54 = 7'h68 == f7 ? _T_18 : _GEN_48; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_55 = 7'h68 == f7 ? 1'h0 : 7'h70 == f7 & _T_24; // @[src/main/scala/rv32i/FDecoder.scala 63:11 81:16]
  wire  _GEN_56 = 7'h68 == f7 ? 1'h0 : 7'h70 == f7 & _GEN_36; // @[src/main/scala/rv32i/FDecoder.scala 81:16 65:36]
  wire  _GEN_57 = 7'h68 == f7 ? 1'h0 : 7'h70 == f7 & _T_27; // @[src/main/scala/rv32i/FDecoder.scala 62:14 81:16]
  wire [1:0] _GEN_58 = 7'h68 == f7 ? 2'h0 : _GEN_47; // @[src/main/scala/rv32i/FDecoder.scala 81:16 62:36]
  wire  _GEN_59 = 7'h68 == f7 ? 1'h0 : _GEN_48; // @[src/main/scala/rv32i/FDecoder.scala 81:16 63:31]
  wire  _GEN_60 = 7'h60 == f7 ? _GEN_21 : _GEN_50; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_61 = 7'h60 == f7 ? _GEN_22 : _GEN_51; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire [3:0] _GEN_62 = 7'h60 == f7 ? _GEN_23 : _GEN_52; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_63 = 7'h60 == f7 ? _GEN_24 : _GEN_53; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_64 = 7'h60 == f7 ? _T_18 : _GEN_56; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_65 = 7'h60 == f7 ? 1'h0 : _GEN_54; // @[src/main/scala/rv32i/FDecoder.scala 65:13 81:16]
  wire  _GEN_66 = 7'h60 == f7 ? 1'h0 : _GEN_55; // @[src/main/scala/rv32i/FDecoder.scala 63:11 81:16]
  wire  _GEN_67 = 7'h60 == f7 ? 1'h0 : _GEN_57; // @[src/main/scala/rv32i/FDecoder.scala 62:14 81:16]
  wire [1:0] _GEN_68 = 7'h60 == f7 ? 2'h0 : _GEN_58; // @[src/main/scala/rv32i/FDecoder.scala 81:16 62:36]
  wire  _GEN_69 = 7'h60 == f7 ? 1'h0 : _GEN_59; // @[src/main/scala/rv32i/FDecoder.scala 81:16 63:31]
  wire  _GEN_70 = 7'h50 == f7 ? _GEN_11 : _GEN_60; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_71 = 7'h50 == f7 ? _T_12 : _GEN_67; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire [1:0] _GEN_72 = 7'h50 == f7 ? _GEN_20 : _GEN_68; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_73 = 7'h50 == f7 ? _T_12 : _GEN_64; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_74 = 7'h50 == f7 ? _T_4 : _GEN_61; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire [3:0] _GEN_75 = 7'h50 == f7 ? _GEN_5 : _GEN_62; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_76 = 7'h50 == f7 ? _GEN_6 : _GEN_63; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_77 = 7'h50 == f7 ? 1'h0 : _GEN_65; // @[src/main/scala/rv32i/FDecoder.scala 65:13 81:16]
  wire  _GEN_78 = 7'h50 == f7 ? 1'h0 : _GEN_66; // @[src/main/scala/rv32i/FDecoder.scala 63:11 81:16]
  wire  _GEN_79 = 7'h50 == f7 ? 1'h0 : _GEN_69; // @[src/main/scala/rv32i/FDecoder.scala 81:16 63:31]
  wire  _GEN_80 = 7'h14 == f7 ? _GEN_15 : _GEN_70; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_81 = 7'h14 == f7 ? _T_14 : _GEN_71; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire [1:0] _GEN_82 = 7'h14 == f7 ? {{1'd0}, _T_14} : _GEN_72; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_83 = 7'h14 == f7 ? _GEN_17 : _GEN_76; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_84 = 7'h14 == f7 ? 1'h0 : _GEN_73; // @[src/main/scala/rv32i/FDecoder.scala 81:16 65:36]
  wire  _GEN_85 = 7'h14 == f7 ? _T_4 : _GEN_74; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire [3:0] _GEN_86 = 7'h14 == f7 ? _GEN_5 : _GEN_75; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_87 = 7'h14 == f7 ? 1'h0 : _GEN_77; // @[src/main/scala/rv32i/FDecoder.scala 65:13 81:16]
  wire  _GEN_88 = 7'h14 == f7 ? 1'h0 : _GEN_78; // @[src/main/scala/rv32i/FDecoder.scala 63:11 81:16]
  wire  _GEN_89 = 7'h14 == f7 ? 1'h0 : _GEN_79; // @[src/main/scala/rv32i/FDecoder.scala 81:16 63:31]
  wire  _GEN_90 = 7'h10 == f7 ? _GEN_11 : _GEN_80; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_91 = 7'h10 == f7 ? _T_12 : _GEN_81; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire [1:0] _GEN_92 = 7'h10 == f7 ? 2'h0 : _GEN_82; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_93 = 7'h10 == f7 ? _GEN_14 : _GEN_83; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_94 = 7'h10 == f7 ? 1'h0 : _GEN_84; // @[src/main/scala/rv32i/FDecoder.scala 81:16 65:36]
  wire  _GEN_95 = 7'h10 == f7 ? _T_4 : _GEN_85; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire [3:0] _GEN_96 = 7'h10 == f7 ? _GEN_5 : _GEN_86; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_97 = 7'h10 == f7 ? 1'h0 : _GEN_87; // @[src/main/scala/rv32i/FDecoder.scala 65:13 81:16]
  wire  _GEN_98 = 7'h10 == f7 ? 1'h0 : _GEN_88; // @[src/main/scala/rv32i/FDecoder.scala 63:11 81:16]
  wire  _GEN_99 = 7'h10 == f7 ? 1'h0 : _GEN_89; // @[src/main/scala/rv32i/FDecoder.scala 81:16 63:31]
  wire  _GEN_100 = 7'h2c == f7 ? _GEN_7 : _GEN_90; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_101 = 7'h2c == f7 ? _GEN_8 : _GEN_95; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire [3:0] _GEN_102 = 7'h2c == f7 ? _GEN_9 : _GEN_96; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_103 = 7'h2c == f7 ? _GEN_10 : _GEN_93; // @[src/main/scala/rv32i/FDecoder.scala 81:16]
  wire  _GEN_104 = 7'h2c == f7 ? 1'h0 : _GEN_91; // @[src/main/scala/rv32i/FDecoder.scala 62:14 81:16]
  wire [1:0] _GEN_105 = 7'h2c == f7 ? 2'h0 : _GEN_92; // @[src/main/scala/rv32i/FDecoder.scala 81:16 62:36]
  wire  _GEN_106 = 7'h2c == f7 ? 1'h0 : _GEN_94; // @[src/main/scala/rv32i/FDecoder.scala 81:16 65:36]
  wire  _GEN_107 = 7'h2c == f7 ? 1'h0 : _GEN_97; // @[src/main/scala/rv32i/FDecoder.scala 65:13 81:16]
  wire  _GEN_108 = 7'h2c == f7 ? 1'h0 : _GEN_98; // @[src/main/scala/rv32i/FDecoder.scala 63:11 81:16]
  wire  _GEN_109 = 7'h2c == f7 ? 1'h0 : _GEN_99; // @[src/main/scala/rv32i/FDecoder.scala 81:16 63:31]
  wire  _GEN_110 = 7'hc == f7 ? rmOk : _GEN_100; // @[src/main/scala/rv32i/FDecoder.scala 69:11 81:16]
  wire [3:0] _GEN_112 = 7'hc == f7 ? 4'h3 : _GEN_102; // @[src/main/scala/rv32i/FDecoder.scala 81:16 69:76]
  wire  _GEN_114 = 7'hc == f7 ? 1'h0 : _GEN_104; // @[src/main/scala/rv32i/FDecoder.scala 62:14 81:16]
  wire [1:0] _GEN_115 = 7'hc == f7 ? 2'h0 : _GEN_105; // @[src/main/scala/rv32i/FDecoder.scala 81:16 62:36]
  wire  _GEN_116 = 7'hc == f7 ? 1'h0 : _GEN_106; // @[src/main/scala/rv32i/FDecoder.scala 81:16 65:36]
  wire  _GEN_117 = 7'hc == f7 ? 1'h0 : _GEN_107; // @[src/main/scala/rv32i/FDecoder.scala 65:13 81:16]
  wire  _GEN_118 = 7'hc == f7 ? 1'h0 : _GEN_108; // @[src/main/scala/rv32i/FDecoder.scala 63:11 81:16]
  wire  _GEN_119 = 7'hc == f7 ? 1'h0 : _GEN_109; // @[src/main/scala/rv32i/FDecoder.scala 81:16 63:31]
  wire  _GEN_120 = 7'h8 == f7 ? rmOk : _GEN_110; // @[src/main/scala/rv32i/FDecoder.scala 69:11 81:16]
  wire [3:0] _GEN_122 = 7'h8 == f7 ? 4'h2 : _GEN_112; // @[src/main/scala/rv32i/FDecoder.scala 81:16 69:76]
  wire  _GEN_124 = 7'h8 == f7 ? 1'h0 : _GEN_114; // @[src/main/scala/rv32i/FDecoder.scala 62:14 81:16]
  wire [1:0] _GEN_125 = 7'h8 == f7 ? 2'h0 : _GEN_115; // @[src/main/scala/rv32i/FDecoder.scala 81:16 62:36]
  wire  _GEN_126 = 7'h8 == f7 ? 1'h0 : _GEN_116; // @[src/main/scala/rv32i/FDecoder.scala 81:16 65:36]
  wire  _GEN_127 = 7'h8 == f7 ? 1'h0 : _GEN_117; // @[src/main/scala/rv32i/FDecoder.scala 65:13 81:16]
  wire  _GEN_128 = 7'h8 == f7 ? 1'h0 : _GEN_118; // @[src/main/scala/rv32i/FDecoder.scala 63:11 81:16]
  wire  _GEN_129 = 7'h8 == f7 ? 1'h0 : _GEN_119; // @[src/main/scala/rv32i/FDecoder.scala 81:16 63:31]
  wire  _GEN_130 = 7'h4 == f7 ? rmOk : _GEN_120; // @[src/main/scala/rv32i/FDecoder.scala 69:11 81:16]
  wire [3:0] _GEN_132 = 7'h4 == f7 ? 4'h1 : _GEN_122; // @[src/main/scala/rv32i/FDecoder.scala 81:16 69:76]
  wire  _GEN_134 = 7'h4 == f7 ? 1'h0 : _GEN_124; // @[src/main/scala/rv32i/FDecoder.scala 62:14 81:16]
  wire [1:0] _GEN_135 = 7'h4 == f7 ? 2'h0 : _GEN_125; // @[src/main/scala/rv32i/FDecoder.scala 81:16 62:36]
  wire  _GEN_136 = 7'h4 == f7 ? 1'h0 : _GEN_126; // @[src/main/scala/rv32i/FDecoder.scala 81:16 65:36]
  wire  _GEN_137 = 7'h4 == f7 ? 1'h0 : _GEN_127; // @[src/main/scala/rv32i/FDecoder.scala 65:13 81:16]
  wire  _GEN_138 = 7'h4 == f7 ? 1'h0 : _GEN_128; // @[src/main/scala/rv32i/FDecoder.scala 63:11 81:16]
  wire  _GEN_139 = 7'h4 == f7 ? 1'h0 : _GEN_129; // @[src/main/scala/rv32i/FDecoder.scala 81:16 63:31]
  wire  _GEN_140 = 7'h0 == f7 ? rmOk : _GEN_130; // @[src/main/scala/rv32i/FDecoder.scala 69:11 81:16]
  wire  _GEN_141 = 7'h0 == f7 | (7'h4 == f7 | (7'h8 == f7 | (7'hc == f7 | _GEN_101))); // @[src/main/scala/rv32i/FDecoder.scala 81:16 69:56]
  wire [3:0] _GEN_142 = 7'h0 == f7 ? 4'h0 : _GEN_132; // @[src/main/scala/rv32i/FDecoder.scala 81:16 69:76]
  wire  _GEN_143 = 7'h0 == f7 | (7'h4 == f7 | (7'h8 == f7 | (7'hc == f7 | _GEN_103))); // @[src/main/scala/rv32i/FDecoder.scala 81:16 69:96]
  wire  _GEN_144 = 7'h0 == f7 ? 1'h0 : _GEN_134; // @[src/main/scala/rv32i/FDecoder.scala 62:14 81:16]
  wire [1:0] _GEN_145 = 7'h0 == f7 ? 2'h0 : _GEN_135; // @[src/main/scala/rv32i/FDecoder.scala 81:16 62:36]
  wire  _GEN_146 = 7'h0 == f7 ? 1'h0 : _GEN_136; // @[src/main/scala/rv32i/FDecoder.scala 81:16 65:36]
  wire  _GEN_147 = 7'h0 == f7 ? 1'h0 : _GEN_137; // @[src/main/scala/rv32i/FDecoder.scala 65:13 81:16]
  wire  _GEN_148 = 7'h0 == f7 ? 1'h0 : _GEN_138; // @[src/main/scala/rv32i/FDecoder.scala 63:11 81:16]
  wire  _GEN_149 = 7'h0 == f7 ? 1'h0 : _GEN_139; // @[src/main/scala/rv32i/FDecoder.scala 81:16 63:31]
  wire  valid = isOpFp ? _GEN_140 : _GEN_3; // @[src/main/scala/rv32i/FDecoder.scala 80:16]
  wire [1:0] _GEN_155 = isOpFp ? _GEN_145 : 2'h0; // @[src/main/scala/rv32i/FDecoder.scala 80:16 62:36]
  assign io_isF = isLoad | isStore | isFma | isOpFp; // @[src/main/scala/rv32i/FDecoder.scala 59:40]
  assign io_illegal = io_isF & ~valid; // @[src/main/scala/rv32i/FDecoder.scala 103:24]
  assign io_rm = _rmOk_T_1 ? io_frm : f3; // @[src/main/scala/rv32i/FDecoder.scala 53:15]
  assign io_useFpu = isOpFp ? _GEN_141 : _T_4; // @[src/main/scala/rv32i/FDecoder.scala 80:16]
  assign io_fpuOp = isOpFp ? _GEN_142 : _GEN_5; // @[src/main/scala/rv32i/FDecoder.scala 80:16]
  assign io_useMisc = isOpFp & _GEN_144; // @[src/main/scala/rv32i/FDecoder.scala 62:14 80:16]
  assign io_miscOp = {{1'd0}, _GEN_155};
  assign io_mvXW = isOpFp & _GEN_148; // @[src/main/scala/rv32i/FDecoder.scala 63:11 80:16]
  assign io_mvWX = isOpFp & _GEN_149; // @[src/main/scala/rv32i/FDecoder.scala 80:16 63:31]
  assign io_intSrc = isOpFp & _GEN_147; // @[src/main/scala/rv32i/FDecoder.scala 65:13 80:16]
  assign io_writesX = isOpFp & _GEN_146; // @[src/main/scala/rv32i/FDecoder.scala 80:16 65:36]
  assign io_writesF = isOpFp ? _GEN_143 : _GEN_6; // @[src/main/scala/rv32i/FDecoder.scala 80:16]
endmodule
module FRegFile(
  input         clock,
  input         reset,
  input  [4:0]  io_rs1, // @[src/main/scala/rv32i/FRegFile.scala 9:14]
  input  [4:0]  io_rs2, // @[src/main/scala/rv32i/FRegFile.scala 9:14]
  input  [4:0]  io_rs3, // @[src/main/scala/rv32i/FRegFile.scala 9:14]
  output [31:0] io_rd1, // @[src/main/scala/rv32i/FRegFile.scala 9:14]
  output [31:0] io_rd2, // @[src/main/scala/rv32i/FRegFile.scala 9:14]
  output [31:0] io_rd3, // @[src/main/scala/rv32i/FRegFile.scala 9:14]
  input         io_we, // @[src/main/scala/rv32i/FRegFile.scala 9:14]
  input  [4:0]  io_waddr, // @[src/main/scala/rv32i/FRegFile.scala 9:14]
  input  [31:0] io_wdata // @[src/main/scala/rv32i/FRegFile.scala 9:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
  reg [31:0] _RAND_9;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
  reg [31:0] _RAND_12;
  reg [31:0] _RAND_13;
  reg [31:0] _RAND_14;
  reg [31:0] _RAND_15;
  reg [31:0] _RAND_16;
  reg [31:0] _RAND_17;
  reg [31:0] _RAND_18;
  reg [31:0] _RAND_19;
  reg [31:0] _RAND_20;
  reg [31:0] _RAND_21;
  reg [31:0] _RAND_22;
  reg [31:0] _RAND_23;
  reg [31:0] _RAND_24;
  reg [31:0] _RAND_25;
  reg [31:0] _RAND_26;
  reg [31:0] _RAND_27;
  reg [31:0] _RAND_28;
  reg [31:0] _RAND_29;
  reg [31:0] _RAND_30;
  reg [31:0] _RAND_31;
`endif // RANDOMIZE_REG_INIT
  reg [31:0] regs_0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_1; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_2; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_3; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_4; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_5; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_6; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_7; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_8; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_9; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_10; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_11; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_12; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_13; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_14; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_15; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_16; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_17; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_18; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_19; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_20; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_21; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_22; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_23; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_24; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_25; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_26; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_27; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_28; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_29; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_30; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  reg [31:0] regs_31; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
  wire [31:0] _GEN_1 = 5'h1 == io_rs1 ? regs_1 : regs_0; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_2 = 5'h2 == io_rs1 ? regs_2 : _GEN_1; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_3 = 5'h3 == io_rs1 ? regs_3 : _GEN_2; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_4 = 5'h4 == io_rs1 ? regs_4 : _GEN_3; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_5 = 5'h5 == io_rs1 ? regs_5 : _GEN_4; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_6 = 5'h6 == io_rs1 ? regs_6 : _GEN_5; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_7 = 5'h7 == io_rs1 ? regs_7 : _GEN_6; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_8 = 5'h8 == io_rs1 ? regs_8 : _GEN_7; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_9 = 5'h9 == io_rs1 ? regs_9 : _GEN_8; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_10 = 5'ha == io_rs1 ? regs_10 : _GEN_9; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_11 = 5'hb == io_rs1 ? regs_11 : _GEN_10; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_12 = 5'hc == io_rs1 ? regs_12 : _GEN_11; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_13 = 5'hd == io_rs1 ? regs_13 : _GEN_12; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_14 = 5'he == io_rs1 ? regs_14 : _GEN_13; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_15 = 5'hf == io_rs1 ? regs_15 : _GEN_14; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_16 = 5'h10 == io_rs1 ? regs_16 : _GEN_15; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_17 = 5'h11 == io_rs1 ? regs_17 : _GEN_16; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_18 = 5'h12 == io_rs1 ? regs_18 : _GEN_17; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_19 = 5'h13 == io_rs1 ? regs_19 : _GEN_18; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_20 = 5'h14 == io_rs1 ? regs_20 : _GEN_19; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_21 = 5'h15 == io_rs1 ? regs_21 : _GEN_20; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_22 = 5'h16 == io_rs1 ? regs_22 : _GEN_21; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_23 = 5'h17 == io_rs1 ? regs_23 : _GEN_22; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_24 = 5'h18 == io_rs1 ? regs_24 : _GEN_23; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_25 = 5'h19 == io_rs1 ? regs_25 : _GEN_24; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_26 = 5'h1a == io_rs1 ? regs_26 : _GEN_25; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_27 = 5'h1b == io_rs1 ? regs_27 : _GEN_26; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_28 = 5'h1c == io_rs1 ? regs_28 : _GEN_27; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_29 = 5'h1d == io_rs1 ? regs_29 : _GEN_28; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_30 = 5'h1e == io_rs1 ? regs_30 : _GEN_29; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  wire [31:0] _GEN_33 = 5'h1 == io_rs2 ? regs_1 : regs_0; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_34 = 5'h2 == io_rs2 ? regs_2 : _GEN_33; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_35 = 5'h3 == io_rs2 ? regs_3 : _GEN_34; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_36 = 5'h4 == io_rs2 ? regs_4 : _GEN_35; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_37 = 5'h5 == io_rs2 ? regs_5 : _GEN_36; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_38 = 5'h6 == io_rs2 ? regs_6 : _GEN_37; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_39 = 5'h7 == io_rs2 ? regs_7 : _GEN_38; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_40 = 5'h8 == io_rs2 ? regs_8 : _GEN_39; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_41 = 5'h9 == io_rs2 ? regs_9 : _GEN_40; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_42 = 5'ha == io_rs2 ? regs_10 : _GEN_41; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_43 = 5'hb == io_rs2 ? regs_11 : _GEN_42; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_44 = 5'hc == io_rs2 ? regs_12 : _GEN_43; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_45 = 5'hd == io_rs2 ? regs_13 : _GEN_44; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_46 = 5'he == io_rs2 ? regs_14 : _GEN_45; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_47 = 5'hf == io_rs2 ? regs_15 : _GEN_46; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_48 = 5'h10 == io_rs2 ? regs_16 : _GEN_47; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_49 = 5'h11 == io_rs2 ? regs_17 : _GEN_48; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_50 = 5'h12 == io_rs2 ? regs_18 : _GEN_49; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_51 = 5'h13 == io_rs2 ? regs_19 : _GEN_50; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_52 = 5'h14 == io_rs2 ? regs_20 : _GEN_51; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_53 = 5'h15 == io_rs2 ? regs_21 : _GEN_52; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_54 = 5'h16 == io_rs2 ? regs_22 : _GEN_53; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_55 = 5'h17 == io_rs2 ? regs_23 : _GEN_54; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_56 = 5'h18 == io_rs2 ? regs_24 : _GEN_55; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_57 = 5'h19 == io_rs2 ? regs_25 : _GEN_56; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_58 = 5'h1a == io_rs2 ? regs_26 : _GEN_57; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_59 = 5'h1b == io_rs2 ? regs_27 : _GEN_58; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_60 = 5'h1c == io_rs2 ? regs_28 : _GEN_59; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_61 = 5'h1d == io_rs2 ? regs_29 : _GEN_60; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_62 = 5'h1e == io_rs2 ? regs_30 : _GEN_61; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  wire [31:0] _GEN_65 = 5'h1 == io_rs3 ? regs_1 : regs_0; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_66 = 5'h2 == io_rs3 ? regs_2 : _GEN_65; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_67 = 5'h3 == io_rs3 ? regs_3 : _GEN_66; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_68 = 5'h4 == io_rs3 ? regs_4 : _GEN_67; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_69 = 5'h5 == io_rs3 ? regs_5 : _GEN_68; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_70 = 5'h6 == io_rs3 ? regs_6 : _GEN_69; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_71 = 5'h7 == io_rs3 ? regs_7 : _GEN_70; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_72 = 5'h8 == io_rs3 ? regs_8 : _GEN_71; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_73 = 5'h9 == io_rs3 ? regs_9 : _GEN_72; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_74 = 5'ha == io_rs3 ? regs_10 : _GEN_73; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_75 = 5'hb == io_rs3 ? regs_11 : _GEN_74; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_76 = 5'hc == io_rs3 ? regs_12 : _GEN_75; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_77 = 5'hd == io_rs3 ? regs_13 : _GEN_76; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_78 = 5'he == io_rs3 ? regs_14 : _GEN_77; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_79 = 5'hf == io_rs3 ? regs_15 : _GEN_78; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_80 = 5'h10 == io_rs3 ? regs_16 : _GEN_79; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_81 = 5'h11 == io_rs3 ? regs_17 : _GEN_80; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_82 = 5'h12 == io_rs3 ? regs_18 : _GEN_81; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_83 = 5'h13 == io_rs3 ? regs_19 : _GEN_82; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_84 = 5'h14 == io_rs3 ? regs_20 : _GEN_83; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_85 = 5'h15 == io_rs3 ? regs_21 : _GEN_84; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_86 = 5'h16 == io_rs3 ? regs_22 : _GEN_85; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_87 = 5'h17 == io_rs3 ? regs_23 : _GEN_86; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_88 = 5'h18 == io_rs3 ? regs_24 : _GEN_87; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_89 = 5'h19 == io_rs3 ? regs_25 : _GEN_88; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_90 = 5'h1a == io_rs3 ? regs_26 : _GEN_89; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_91 = 5'h1b == io_rs3 ? regs_27 : _GEN_90; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_92 = 5'h1c == io_rs3 ? regs_28 : _GEN_91; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_93 = 5'h1d == io_rs3 ? regs_29 : _GEN_92; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  wire [31:0] _GEN_94 = 5'h1e == io_rs3 ? regs_30 : _GEN_93; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  assign io_rd1 = 5'h1f == io_rs1 ? regs_31 : _GEN_30; // @[src/main/scala/rv32i/FRegFile.scala 21:{10,10}]
  assign io_rd2 = 5'h1f == io_rs2 ? regs_31 : _GEN_62; // @[src/main/scala/rv32i/FRegFile.scala 22:{10,10}]
  assign io_rd3 = 5'h1f == io_rs3 ? regs_31 : _GEN_94; // @[src/main/scala/rv32i/FRegFile.scala 23:{10,10}]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_0 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h0 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_0 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_1 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h1 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_1 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_2 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h2 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_2 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_3 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h3 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_3 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_4 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h4 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_4 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_5 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h5 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_5 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_6 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h6 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_6 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_7 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h7 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_7 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_8 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h8 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_8 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_9 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h9 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_9 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_10 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'ha == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_10 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_11 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'hb == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_11 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_12 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'hc == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_12 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_13 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'hd == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_13 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_14 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'he == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_14 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_15 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'hf == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_15 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_16 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h10 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_16 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_17 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h11 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_17 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_18 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h12 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_18 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_19 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h13 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_19 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_20 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h14 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_20 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_21 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h15 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_21 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_22 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h16 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_22 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_23 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h17 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_23 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_24 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h18 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_24 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_25 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h19 == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_25 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_26 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h1a == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_26 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_27 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h1b == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_27 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_28 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h1c == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_28 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_29 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h1d == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_29 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_30 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h1e == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_30 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/FRegFile.scala 20:21]
      regs_31 <= 32'h0; // @[src/main/scala/rv32i/FRegFile.scala 20:21]
    end else if (io_we) begin // @[src/main/scala/rv32i/FRegFile.scala 24:15]
      if (5'h1f == io_waddr) begin // @[src/main/scala/rv32i/FRegFile.scala 24:32]
        regs_31 <= io_wdata; // @[src/main/scala/rv32i/FRegFile.scala 24:32]
      end
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  regs_0 = _RAND_0[31:0];
  _RAND_1 = {1{`RANDOM}};
  regs_1 = _RAND_1[31:0];
  _RAND_2 = {1{`RANDOM}};
  regs_2 = _RAND_2[31:0];
  _RAND_3 = {1{`RANDOM}};
  regs_3 = _RAND_3[31:0];
  _RAND_4 = {1{`RANDOM}};
  regs_4 = _RAND_4[31:0];
  _RAND_5 = {1{`RANDOM}};
  regs_5 = _RAND_5[31:0];
  _RAND_6 = {1{`RANDOM}};
  regs_6 = _RAND_6[31:0];
  _RAND_7 = {1{`RANDOM}};
  regs_7 = _RAND_7[31:0];
  _RAND_8 = {1{`RANDOM}};
  regs_8 = _RAND_8[31:0];
  _RAND_9 = {1{`RANDOM}};
  regs_9 = _RAND_9[31:0];
  _RAND_10 = {1{`RANDOM}};
  regs_10 = _RAND_10[31:0];
  _RAND_11 = {1{`RANDOM}};
  regs_11 = _RAND_11[31:0];
  _RAND_12 = {1{`RANDOM}};
  regs_12 = _RAND_12[31:0];
  _RAND_13 = {1{`RANDOM}};
  regs_13 = _RAND_13[31:0];
  _RAND_14 = {1{`RANDOM}};
  regs_14 = _RAND_14[31:0];
  _RAND_15 = {1{`RANDOM}};
  regs_15 = _RAND_15[31:0];
  _RAND_16 = {1{`RANDOM}};
  regs_16 = _RAND_16[31:0];
  _RAND_17 = {1{`RANDOM}};
  regs_17 = _RAND_17[31:0];
  _RAND_18 = {1{`RANDOM}};
  regs_18 = _RAND_18[31:0];
  _RAND_19 = {1{`RANDOM}};
  regs_19 = _RAND_19[31:0];
  _RAND_20 = {1{`RANDOM}};
  regs_20 = _RAND_20[31:0];
  _RAND_21 = {1{`RANDOM}};
  regs_21 = _RAND_21[31:0];
  _RAND_22 = {1{`RANDOM}};
  regs_22 = _RAND_22[31:0];
  _RAND_23 = {1{`RANDOM}};
  regs_23 = _RAND_23[31:0];
  _RAND_24 = {1{`RANDOM}};
  regs_24 = _RAND_24[31:0];
  _RAND_25 = {1{`RANDOM}};
  regs_25 = _RAND_25[31:0];
  _RAND_26 = {1{`RANDOM}};
  regs_26 = _RAND_26[31:0];
  _RAND_27 = {1{`RANDOM}};
  regs_27 = _RAND_27[31:0];
  _RAND_28 = {1{`RANDOM}};
  regs_28 = _RAND_28[31:0];
  _RAND_29 = {1{`RANDOM}};
  regs_29 = _RAND_29[31:0];
  _RAND_30 = {1{`RANDOM}};
  regs_30 = _RAND_30[31:0];
  _RAND_31 = {1{`RANDOM}};
  regs_31 = _RAND_31[31:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module Fpu(
  input         clock,
  input         reset,
  output        io_req_ready, // @[src/main/scala/rv32i/Fpu.scala 101:14]
  input         io_req_valid, // @[src/main/scala/rv32i/Fpu.scala 101:14]
  input  [3:0]  io_req_bits_op, // @[src/main/scala/rv32i/Fpu.scala 101:14]
  input  [2:0]  io_req_bits_rm, // @[src/main/scala/rv32i/Fpu.scala 101:14]
  input  [31:0] io_req_bits_a, // @[src/main/scala/rv32i/Fpu.scala 101:14]
  input  [31:0] io_req_bits_b, // @[src/main/scala/rv32i/Fpu.scala 101:14]
  input  [31:0] io_req_bits_c, // @[src/main/scala/rv32i/Fpu.scala 101:14]
  output        io_resp_valid, // @[src/main/scala/rv32i/Fpu.scala 101:14]
  output [31:0] io_resp_bits_bits, // @[src/main/scala/rv32i/Fpu.scala 101:14]
  output [4:0]  io_resp_bits_flags, // @[src/main/scala/rv32i/Fpu.scala 101:14]
  input         io_kill, // @[src/main/scala/rv32i/Fpu.scala 101:14]
  output        io_busy // @[src/main/scala/rv32i/Fpu.scala 101:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [63:0] _RAND_8;
  reg [31:0] _RAND_9;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
  reg [63:0] _RAND_12;
  reg [31:0] _RAND_13;
  reg [63:0] _RAND_14;
  reg [63:0] _RAND_15;
  reg [31:0] _RAND_16;
  reg [31:0] _RAND_17;
  reg [31:0] _RAND_18;
  reg [31:0] _RAND_19;
  reg [31:0] _RAND_20;
  reg [63:0] _RAND_21;
  reg [63:0] _RAND_22;
  reg [31:0] _RAND_23;
  reg [31:0] _RAND_24;
  reg [31:0] _RAND_25;
  reg [63:0] _RAND_26;
  reg [31:0] _RAND_27;
  reg [31:0] _RAND_28;
  reg [31:0] _RAND_29;
`endif // RANDOMIZE_REG_INIT
  reg [3:0] state; // @[src/main/scala/rv32i/Fpu.scala 109:22]
  reg [3:0] op; // @[src/main/scala/rv32i/Fpu.scala 111:15]
  reg [2:0] rm; // @[src/main/scala/rv32i/Fpu.scala 112:15]
  reg [31:0] ra; // @[src/main/scala/rv32i/Fpu.scala 113:15]
  reg [31:0] rb; // @[src/main/scala/rv32i/Fpu.scala 114:15]
  reg [31:0] rc; // @[src/main/scala/rv32i/Fpu.scala 115:15]
  wire  _io_resp_valid_T = state == 4'h9; // @[src/main/scala/rv32i/Fpu.scala 119:26]
  wire  _T = io_req_ready & io_req_valid; // @[src/main/scala/chisel3/util/Decoupled.scala 57:35]
  wire [3:0] _GEN_5 = _T ? 4'h1 : state; // @[src/main/scala/rv32i/Fpu.scala 121:21 124:11 109:22]
  wire [7:0] A_ef = ra[30:23]; // @[src/main/scala/rv32i/Fpu.scala 65:15]
  wire [22:0] A_f = ra[22:0]; // @[src/main/scala/rv32i/Fpu.scala 66:15]
  wire  A_sign = ra[31]; // @[src/main/scala/rv32i/Fpu.scala 67:16]
  wire  _A_w_zero_T = A_ef == 8'h0; // @[src/main/scala/rv32i/Fpu.scala 68:18]
  wire  _A_w_zero_T_1 = A_f == 23'h0; // @[src/main/scala/rv32i/Fpu.scala 68:31]
  wire  A_zero = A_ef == 8'h0 & A_f == 23'h0; // @[src/main/scala/rv32i/Fpu.scala 68:26]
  wire  _A_w_inf_T = &A_ef; // @[src/main/scala/rv32i/Fpu.scala 69:18]
  wire  A_inf = &A_ef & _A_w_zero_T_1; // @[src/main/scala/rv32i/Fpu.scala 69:23]
  wire  A_nan = _A_w_inf_T & A_f != 23'h0; // @[src/main/scala/rv32i/Fpu.scala 70:23]
  wire  A_snan = A_nan & ~A_f[22]; // @[src/main/scala/rv32i/Fpu.scala 71:21]
  wire [23:0] A_raw = {A_ef != 8'h0,A_f}; // @[src/main/scala/rv32i/Fpu.scala 72:18]
  wire [15:0] _GEN_386 = {{8'd0}, A_raw[15:8]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_4 = _GEN_386 & 16'hff; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_6 = {A_raw[7:0], 8'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_8 = _A_lz_T_6 & 16'hff00; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_9 = _A_lz_T_4 | _A_lz_T_8; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _GEN_387 = {{4'd0}, _A_lz_T_9[15:4]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_14 = _GEN_387 & 16'hf0f; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_16 = {_A_lz_T_9[11:0], 4'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_18 = _A_lz_T_16 & 16'hf0f0; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_19 = _A_lz_T_14 | _A_lz_T_18; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _GEN_388 = {{2'd0}, _A_lz_T_19[15:2]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_24 = _GEN_388 & 16'h3333; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_26 = {_A_lz_T_19[13:0], 2'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_28 = _A_lz_T_26 & 16'hcccc; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_29 = _A_lz_T_24 | _A_lz_T_28; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _GEN_389 = {{1'd0}, _A_lz_T_29[15:1]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_34 = _GEN_389 & 16'h5555; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_36 = {_A_lz_T_29[14:0], 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_38 = _A_lz_T_36 & 16'haaaa; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _A_lz_T_39 = _A_lz_T_34 | _A_lz_T_38; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _GEN_390 = {{4'd0}, A_raw[23:20]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_44 = _GEN_390 & 8'hf; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_46 = {A_raw[19:16], 4'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_48 = _A_lz_T_46 & 8'hf0; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_49 = _A_lz_T_44 | _A_lz_T_48; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _GEN_391 = {{2'd0}, _A_lz_T_49[7:2]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_54 = _GEN_391 & 8'h33; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_56 = {_A_lz_T_49[5:0], 2'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_58 = _A_lz_T_56 & 8'hcc; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_59 = _A_lz_T_54 | _A_lz_T_58; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _GEN_392 = {{1'd0}, _A_lz_T_59[7:1]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_64 = _GEN_392 & 8'h55; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_66 = {_A_lz_T_59[6:0], 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_68 = _A_lz_T_66 & 8'haa; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _A_lz_T_69 = _A_lz_T_64 | _A_lz_T_68; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [23:0] _A_lz_T_70 = {_A_lz_T_39,_A_lz_T_69}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [4:0] _A_lz_T_95 = _A_lz_T_70[22] ? 5'h16 : 5'h17; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_96 = _A_lz_T_70[21] ? 5'h15 : _A_lz_T_95; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_97 = _A_lz_T_70[20] ? 5'h14 : _A_lz_T_96; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_98 = _A_lz_T_70[19] ? 5'h13 : _A_lz_T_97; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_99 = _A_lz_T_70[18] ? 5'h12 : _A_lz_T_98; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_100 = _A_lz_T_70[17] ? 5'h11 : _A_lz_T_99; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_101 = _A_lz_T_70[16] ? 5'h10 : _A_lz_T_100; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_102 = _A_lz_T_70[15] ? 5'hf : _A_lz_T_101; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_103 = _A_lz_T_70[14] ? 5'he : _A_lz_T_102; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_104 = _A_lz_T_70[13] ? 5'hd : _A_lz_T_103; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_105 = _A_lz_T_70[12] ? 5'hc : _A_lz_T_104; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_106 = _A_lz_T_70[11] ? 5'hb : _A_lz_T_105; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_107 = _A_lz_T_70[10] ? 5'ha : _A_lz_T_106; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_108 = _A_lz_T_70[9] ? 5'h9 : _A_lz_T_107; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_109 = _A_lz_T_70[8] ? 5'h8 : _A_lz_T_108; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_110 = _A_lz_T_70[7] ? 5'h7 : _A_lz_T_109; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_111 = _A_lz_T_70[6] ? 5'h6 : _A_lz_T_110; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_112 = _A_lz_T_70[5] ? 5'h5 : _A_lz_T_111; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_113 = _A_lz_T_70[4] ? 5'h4 : _A_lz_T_112; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_114 = _A_lz_T_70[3] ? 5'h3 : _A_lz_T_113; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_115 = _A_lz_T_70[2] ? 5'h2 : _A_lz_T_114; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _A_lz_T_116 = _A_lz_T_70[1] ? 5'h1 : _A_lz_T_115; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] A_lz = _A_lz_T_70[0] ? 5'h0 : _A_lz_T_116; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [54:0] _GEN_428 = {{31'd0}, A_raw}; // @[src/main/scala/rv32i/Fpu.scala 74:19]
  wire [54:0] _A_w_sig_T = _GEN_428 << A_lz; // @[src/main/scala/rv32i/Fpu.scala 74:19]
  wire [23:0] A_sig = _A_w_sig_T[23:0]; // @[src/main/scala/rv32i/Fpu.scala 74:25]
  wire [8:0] _A_eLsb_T_1 = {1'b0,$signed(A_ef)}; // @[src/main/scala/rv32i/Fpu.scala 75:51]
  wire [12:0] _A_eLsb_T_2 = {{4{_A_eLsb_T_1[8]}},_A_eLsb_T_1}; // @[src/main/scala/rv32i/Fpu.scala 75:59]
  wire [12:0] _A_eLsb_T_5 = $signed(_A_eLsb_T_2) - 13'sh96; // @[src/main/scala/rv32i/Fpu.scala 75:64]
  wire [12:0] A_eLsb = _A_w_zero_T ? $signed(-13'sh95) : $signed(_A_eLsb_T_5); // @[src/main/scala/rv32i/Fpu.scala 75:19]
  wire [12:0] _A_w_exp_T_2 = $signed(A_eLsb) + 13'sh17; // @[src/main/scala/rv32i/Fpu.scala 76:19]
  wire [5:0] _A_w_exp_T_3 = {1'b0,$signed(A_lz)}; // @[src/main/scala/rv32i/Fpu.scala 76:37]
  wire [12:0] _A_w_exp_T_4 = {{7{_A_w_exp_T_3[5]}},_A_w_exp_T_3}; // @[src/main/scala/rv32i/Fpu.scala 76:45]
  wire [12:0] A_exp = $signed(_A_w_exp_T_2) - $signed(_A_w_exp_T_4); // @[src/main/scala/rv32i/Fpu.scala 76:32]
  wire [7:0] B_ef = rb[30:23]; // @[src/main/scala/rv32i/Fpu.scala 65:15]
  wire [22:0] B_f = rb[22:0]; // @[src/main/scala/rv32i/Fpu.scala 66:15]
  wire  B_sign = rb[31]; // @[src/main/scala/rv32i/Fpu.scala 67:16]
  wire  _B_w_zero_T = B_ef == 8'h0; // @[src/main/scala/rv32i/Fpu.scala 68:18]
  wire  _B_w_zero_T_1 = B_f == 23'h0; // @[src/main/scala/rv32i/Fpu.scala 68:31]
  wire  B_zero = B_ef == 8'h0 & B_f == 23'h0; // @[src/main/scala/rv32i/Fpu.scala 68:26]
  wire  _B_w_inf_T = &B_ef; // @[src/main/scala/rv32i/Fpu.scala 69:18]
  wire  B_inf = &B_ef & _B_w_zero_T_1; // @[src/main/scala/rv32i/Fpu.scala 69:23]
  wire  B_nan = _B_w_inf_T & B_f != 23'h0; // @[src/main/scala/rv32i/Fpu.scala 70:23]
  wire  B_snan = B_nan & ~B_f[22]; // @[src/main/scala/rv32i/Fpu.scala 71:21]
  wire [23:0] B_raw = {B_ef != 8'h0,B_f}; // @[src/main/scala/rv32i/Fpu.scala 72:18]
  wire [15:0] _GEN_393 = {{8'd0}, B_raw[15:8]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_4 = _GEN_393 & 16'hff; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_6 = {B_raw[7:0], 8'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_8 = _B_lz_T_6 & 16'hff00; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_9 = _B_lz_T_4 | _B_lz_T_8; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _GEN_394 = {{4'd0}, _B_lz_T_9[15:4]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_14 = _GEN_394 & 16'hf0f; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_16 = {_B_lz_T_9[11:0], 4'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_18 = _B_lz_T_16 & 16'hf0f0; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_19 = _B_lz_T_14 | _B_lz_T_18; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _GEN_395 = {{2'd0}, _B_lz_T_19[15:2]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_24 = _GEN_395 & 16'h3333; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_26 = {_B_lz_T_19[13:0], 2'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_28 = _B_lz_T_26 & 16'hcccc; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_29 = _B_lz_T_24 | _B_lz_T_28; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _GEN_396 = {{1'd0}, _B_lz_T_29[15:1]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_34 = _GEN_396 & 16'h5555; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_36 = {_B_lz_T_29[14:0], 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_38 = _B_lz_T_36 & 16'haaaa; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _B_lz_T_39 = _B_lz_T_34 | _B_lz_T_38; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _GEN_397 = {{4'd0}, B_raw[23:20]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_44 = _GEN_397 & 8'hf; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_46 = {B_raw[19:16], 4'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_48 = _B_lz_T_46 & 8'hf0; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_49 = _B_lz_T_44 | _B_lz_T_48; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _GEN_398 = {{2'd0}, _B_lz_T_49[7:2]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_54 = _GEN_398 & 8'h33; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_56 = {_B_lz_T_49[5:0], 2'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_58 = _B_lz_T_56 & 8'hcc; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_59 = _B_lz_T_54 | _B_lz_T_58; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _GEN_399 = {{1'd0}, _B_lz_T_59[7:1]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_64 = _GEN_399 & 8'h55; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_66 = {_B_lz_T_59[6:0], 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_68 = _B_lz_T_66 & 8'haa; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _B_lz_T_69 = _B_lz_T_64 | _B_lz_T_68; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [23:0] _B_lz_T_70 = {_B_lz_T_39,_B_lz_T_69}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [4:0] _B_lz_T_95 = _B_lz_T_70[22] ? 5'h16 : 5'h17; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_96 = _B_lz_T_70[21] ? 5'h15 : _B_lz_T_95; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_97 = _B_lz_T_70[20] ? 5'h14 : _B_lz_T_96; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_98 = _B_lz_T_70[19] ? 5'h13 : _B_lz_T_97; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_99 = _B_lz_T_70[18] ? 5'h12 : _B_lz_T_98; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_100 = _B_lz_T_70[17] ? 5'h11 : _B_lz_T_99; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_101 = _B_lz_T_70[16] ? 5'h10 : _B_lz_T_100; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_102 = _B_lz_T_70[15] ? 5'hf : _B_lz_T_101; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_103 = _B_lz_T_70[14] ? 5'he : _B_lz_T_102; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_104 = _B_lz_T_70[13] ? 5'hd : _B_lz_T_103; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_105 = _B_lz_T_70[12] ? 5'hc : _B_lz_T_104; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_106 = _B_lz_T_70[11] ? 5'hb : _B_lz_T_105; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_107 = _B_lz_T_70[10] ? 5'ha : _B_lz_T_106; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_108 = _B_lz_T_70[9] ? 5'h9 : _B_lz_T_107; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_109 = _B_lz_T_70[8] ? 5'h8 : _B_lz_T_108; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_110 = _B_lz_T_70[7] ? 5'h7 : _B_lz_T_109; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_111 = _B_lz_T_70[6] ? 5'h6 : _B_lz_T_110; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_112 = _B_lz_T_70[5] ? 5'h5 : _B_lz_T_111; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_113 = _B_lz_T_70[4] ? 5'h4 : _B_lz_T_112; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_114 = _B_lz_T_70[3] ? 5'h3 : _B_lz_T_113; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_115 = _B_lz_T_70[2] ? 5'h2 : _B_lz_T_114; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _B_lz_T_116 = _B_lz_T_70[1] ? 5'h1 : _B_lz_T_115; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] B_lz = _B_lz_T_70[0] ? 5'h0 : _B_lz_T_116; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [54:0] _GEN_429 = {{31'd0}, B_raw}; // @[src/main/scala/rv32i/Fpu.scala 74:19]
  wire [54:0] _B_w_sig_T = _GEN_429 << B_lz; // @[src/main/scala/rv32i/Fpu.scala 74:19]
  wire [23:0] B_sig = _B_w_sig_T[23:0]; // @[src/main/scala/rv32i/Fpu.scala 74:25]
  wire [8:0] _B_eLsb_T_1 = {1'b0,$signed(B_ef)}; // @[src/main/scala/rv32i/Fpu.scala 75:51]
  wire [12:0] _B_eLsb_T_2 = {{4{_B_eLsb_T_1[8]}},_B_eLsb_T_1}; // @[src/main/scala/rv32i/Fpu.scala 75:59]
  wire [12:0] _B_eLsb_T_5 = $signed(_B_eLsb_T_2) - 13'sh96; // @[src/main/scala/rv32i/Fpu.scala 75:64]
  wire [12:0] B_eLsb = _B_w_zero_T ? $signed(-13'sh95) : $signed(_B_eLsb_T_5); // @[src/main/scala/rv32i/Fpu.scala 75:19]
  wire [12:0] _B_w_exp_T_2 = $signed(B_eLsb) + 13'sh17; // @[src/main/scala/rv32i/Fpu.scala 76:19]
  wire [5:0] _B_w_exp_T_3 = {1'b0,$signed(B_lz)}; // @[src/main/scala/rv32i/Fpu.scala 76:37]
  wire [12:0] _B_w_exp_T_4 = {{7{_B_w_exp_T_3[5]}},_B_w_exp_T_3}; // @[src/main/scala/rv32i/Fpu.scala 76:45]
  wire [12:0] B_exp = $signed(_B_w_exp_T_2) - $signed(_B_w_exp_T_4); // @[src/main/scala/rv32i/Fpu.scala 76:32]
  wire [7:0] C_ef = rc[30:23]; // @[src/main/scala/rv32i/Fpu.scala 65:15]
  wire [22:0] C_f = rc[22:0]; // @[src/main/scala/rv32i/Fpu.scala 66:15]
  wire  C_sign = rc[31]; // @[src/main/scala/rv32i/Fpu.scala 67:16]
  wire  _C_w_zero_T = C_ef == 8'h0; // @[src/main/scala/rv32i/Fpu.scala 68:18]
  wire  _C_w_zero_T_1 = C_f == 23'h0; // @[src/main/scala/rv32i/Fpu.scala 68:31]
  wire  C_zero = C_ef == 8'h0 & C_f == 23'h0; // @[src/main/scala/rv32i/Fpu.scala 68:26]
  wire  _C_w_inf_T = &C_ef; // @[src/main/scala/rv32i/Fpu.scala 69:18]
  wire  C_inf = &C_ef & _C_w_zero_T_1; // @[src/main/scala/rv32i/Fpu.scala 69:23]
  wire  C_nan = _C_w_inf_T & C_f != 23'h0; // @[src/main/scala/rv32i/Fpu.scala 70:23]
  wire  C_snan = C_nan & ~C_f[22]; // @[src/main/scala/rv32i/Fpu.scala 71:21]
  wire [23:0] C_raw = {C_ef != 8'h0,C_f}; // @[src/main/scala/rv32i/Fpu.scala 72:18]
  wire [15:0] _GEN_400 = {{8'd0}, C_raw[15:8]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_4 = _GEN_400 & 16'hff; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_6 = {C_raw[7:0], 8'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_8 = _C_lz_T_6 & 16'hff00; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_9 = _C_lz_T_4 | _C_lz_T_8; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _GEN_401 = {{4'd0}, _C_lz_T_9[15:4]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_14 = _GEN_401 & 16'hf0f; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_16 = {_C_lz_T_9[11:0], 4'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_18 = _C_lz_T_16 & 16'hf0f0; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_19 = _C_lz_T_14 | _C_lz_T_18; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _GEN_402 = {{2'd0}, _C_lz_T_19[15:2]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_24 = _GEN_402 & 16'h3333; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_26 = {_C_lz_T_19[13:0], 2'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_28 = _C_lz_T_26 & 16'hcccc; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_29 = _C_lz_T_24 | _C_lz_T_28; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _GEN_403 = {{1'd0}, _C_lz_T_29[15:1]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_34 = _GEN_403 & 16'h5555; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_36 = {_C_lz_T_29[14:0], 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_38 = _C_lz_T_36 & 16'haaaa; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [15:0] _C_lz_T_39 = _C_lz_T_34 | _C_lz_T_38; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _GEN_404 = {{4'd0}, C_raw[23:20]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_44 = _GEN_404 & 8'hf; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_46 = {C_raw[19:16], 4'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_48 = _C_lz_T_46 & 8'hf0; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_49 = _C_lz_T_44 | _C_lz_T_48; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _GEN_405 = {{2'd0}, _C_lz_T_49[7:2]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_54 = _GEN_405 & 8'h33; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_56 = {_C_lz_T_49[5:0], 2'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_58 = _C_lz_T_56 & 8'hcc; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_59 = _C_lz_T_54 | _C_lz_T_58; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _GEN_406 = {{1'd0}, _C_lz_T_59[7:1]}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_64 = _GEN_406 & 8'h55; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_66 = {_C_lz_T_59[6:0], 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_68 = _C_lz_T_66 & 8'haa; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [7:0] _C_lz_T_69 = _C_lz_T_64 | _C_lz_T_68; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [23:0] _C_lz_T_70 = {_C_lz_T_39,_C_lz_T_69}; // @[src/main/scala/rv32i/Fpu.scala 73:38]
  wire [4:0] _C_lz_T_95 = _C_lz_T_70[22] ? 5'h16 : 5'h17; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_96 = _C_lz_T_70[21] ? 5'h15 : _C_lz_T_95; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_97 = _C_lz_T_70[20] ? 5'h14 : _C_lz_T_96; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_98 = _C_lz_T_70[19] ? 5'h13 : _C_lz_T_97; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_99 = _C_lz_T_70[18] ? 5'h12 : _C_lz_T_98; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_100 = _C_lz_T_70[17] ? 5'h11 : _C_lz_T_99; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_101 = _C_lz_T_70[16] ? 5'h10 : _C_lz_T_100; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_102 = _C_lz_T_70[15] ? 5'hf : _C_lz_T_101; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_103 = _C_lz_T_70[14] ? 5'he : _C_lz_T_102; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_104 = _C_lz_T_70[13] ? 5'hd : _C_lz_T_103; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_105 = _C_lz_T_70[12] ? 5'hc : _C_lz_T_104; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_106 = _C_lz_T_70[11] ? 5'hb : _C_lz_T_105; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_107 = _C_lz_T_70[10] ? 5'ha : _C_lz_T_106; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_108 = _C_lz_T_70[9] ? 5'h9 : _C_lz_T_107; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_109 = _C_lz_T_70[8] ? 5'h8 : _C_lz_T_108; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_110 = _C_lz_T_70[7] ? 5'h7 : _C_lz_T_109; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_111 = _C_lz_T_70[6] ? 5'h6 : _C_lz_T_110; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_112 = _C_lz_T_70[5] ? 5'h5 : _C_lz_T_111; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_113 = _C_lz_T_70[4] ? 5'h4 : _C_lz_T_112; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_114 = _C_lz_T_70[3] ? 5'h3 : _C_lz_T_113; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_115 = _C_lz_T_70[2] ? 5'h2 : _C_lz_T_114; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] _C_lz_T_116 = _C_lz_T_70[1] ? 5'h1 : _C_lz_T_115; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [4:0] C_lz = _C_lz_T_70[0] ? 5'h0 : _C_lz_T_116; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [54:0] _GEN_430 = {{31'd0}, C_raw}; // @[src/main/scala/rv32i/Fpu.scala 74:19]
  wire [54:0] _C_w_sig_T = _GEN_430 << C_lz; // @[src/main/scala/rv32i/Fpu.scala 74:19]
  wire [23:0] C_sig = _C_w_sig_T[23:0]; // @[src/main/scala/rv32i/Fpu.scala 74:25]
  wire [8:0] _C_eLsb_T_1 = {1'b0,$signed(C_ef)}; // @[src/main/scala/rv32i/Fpu.scala 75:51]
  wire [12:0] _C_eLsb_T_2 = {{4{_C_eLsb_T_1[8]}},_C_eLsb_T_1}; // @[src/main/scala/rv32i/Fpu.scala 75:59]
  wire [12:0] _C_eLsb_T_5 = $signed(_C_eLsb_T_2) - 13'sh96; // @[src/main/scala/rv32i/Fpu.scala 75:64]
  wire [12:0] C_eLsb = _C_w_zero_T ? $signed(-13'sh95) : $signed(_C_eLsb_T_5); // @[src/main/scala/rv32i/Fpu.scala 75:19]
  wire [12:0] _C_w_exp_T_2 = $signed(C_eLsb) + 13'sh17; // @[src/main/scala/rv32i/Fpu.scala 76:19]
  wire [5:0] _C_w_exp_T_3 = {1'b0,$signed(C_lz)}; // @[src/main/scala/rv32i/Fpu.scala 76:37]
  wire [12:0] _C_w_exp_T_4 = {{7{_C_w_exp_T_3[5]}},_C_w_exp_T_3}; // @[src/main/scala/rv32i/Fpu.scala 76:45]
  wire [12:0] C_exp = $signed(_C_w_exp_T_2) - $signed(_C_w_exp_T_4); // @[src/main/scala/rv32i/Fpu.scala 76:32]
  wire  _isAddSub_T_1 = op == 4'h1; // @[src/main/scala/rv32i/Fpu.scala 131:44]
  wire  isAddSub = op == 4'h0 | op == 4'h1; // @[src/main/scala/rv32i/Fpu.scala 131:62]
  wire  isMul = op == 4'h2; // @[src/main/scala/rv32i/Fpu.scala 131:44]
  wire  isFma = op == 4'h5 | op == 4'h6 | op == 4'h7 | op == 4'h8; // @[src/main/scala/rv32i/Fpu.scala 131:62]
  wire  isDiv = op == 4'h3; // @[src/main/scala/rv32i/Fpu.scala 131:44]
  wire  isSqrt = op == 4'h4; // @[src/main/scala/rv32i/Fpu.scala 131:44]
  wire  _isToInt_T = op == 4'h9; // @[src/main/scala/rv32i/Fpu.scala 131:44]
  wire  isToInt = op == 4'h9 | op == 4'ha; // @[src/main/scala/rv32i/Fpu.scala 131:62]
  wire  negProd = op == 4'h7 | op == 4'h8; // @[src/main/scala/rv32i/Fpu.scala 131:62]
  wire  negC = op == 4'h6 | op == 4'h8; // @[src/main/scala/rv32i/Fpu.scala 131:62]
  reg  xSign; // @[src/main/scala/rv32i/Fpu.scala 155:18]
  reg  xZero; // @[src/main/scala/rv32i/Fpu.scala 155:43]
  reg [47:0] xSig; // @[src/main/scala/rv32i/Fpu.scala 155:67]
  reg [12:0] xExp; // @[src/main/scala/rv32i/Fpu.scala 155:95]
  reg  ySign; // @[src/main/scala/rv32i/Fpu.scala 156:18]
  reg  yZero; // @[src/main/scala/rv32i/Fpu.scala 156:43]
  reg [47:0] ySig; // @[src/main/scala/rv32i/Fpu.scala 156:67]
  reg [12:0] yExp; // @[src/main/scala/rv32i/Fpu.scala 156:95]
  reg [47:0] acc; // @[src/main/scala/rv32i/Fpu.scala 157:21]
  reg [47:0] mcand; // @[src/main/scala/rv32i/Fpu.scala 158:21]
  reg [23:0] mplier; // @[src/main/scala/rv32i/Fpu.scala 159:21]
  reg [4:0] count; // @[src/main/scala/rv32i/Fpu.scala 160:21]
  reg [30:0] rem; // @[src/main/scala/rv32i/Fpu.scala 161:21]
  reg [26:0] quo; // @[src/main/scala/rv32i/Fpu.scala 162:21]
  reg [23:0] divisor; // @[src/main/scala/rv32i/Fpu.scala 163:21]
  reg [53:0] radicand; // @[src/main/scala/rv32i/Fpu.scala 164:21]
  reg [55:0] raw; // @[src/main/scala/rv32i/Fpu.scala 165:21]
  reg [12:0] rawE; // @[src/main/scala/rv32i/Fpu.scala 166:21]
  reg  sticky; // @[src/main/scala/rv32i/Fpu.scala 167:21]
  reg  rSign; // @[src/main/scala/rv32i/Fpu.scala 168:21]
  reg [55:0] nSig; // @[src/main/scala/rv32i/Fpu.scala 169:21]
  reg [12:0] nExp; // @[src/main/scala/rv32i/Fpu.scala 170:21]
  reg [31:0] resBits; // @[src/main/scala/rv32i/Fpu.scala 171:21]
  reg [4:0] resFlags; // @[src/main/scala/rv32i/Fpu.scala 172:21]
  wire  sb = B_sign ^ _isAddSub_T_1; // @[src/main/scala/rv32i/Fpu.scala 181:23]
  wire  _T_2 = A_nan | B_nan; // @[src/main/scala/rv32i/Fpu.scala 182:18]
  wire  _T_3 = A_snan | B_snan; // @[src/main/scala/rv32i/Fpu.scala 182:53]
  wire [4:0] _T_4 = A_snan | B_snan ? 5'h10 : 5'h0; // @[src/main/scala/rv32i/Fpu.scala 182:45]
  wire  _T_5 = A_inf & B_inf; // @[src/main/scala/rv32i/Fpu.scala 183:25]
  wire  _T_6 = A_sign == sb; // @[src/main/scala/rv32i/Fpu.scala 183:55]
  wire [31:0] _T_7 = {A_sign,31'h7f800000}; // @[src/main/scala/rv32i/Fpu.scala 143:32]
  wire [31:0] _T_8 = A_sign == sb ? _T_7 : 32'h7fc00000; // @[src/main/scala/rv32i/Fpu.scala 183:47]
  wire [4:0] _T_10 = A_sign == sb ? 5'h0 : 5'h10; // @[src/main/scala/rv32i/Fpu.scala 183:85]
  wire [31:0] _T_12 = {sb,31'h7f800000}; // @[src/main/scala/rv32i/Fpu.scala 143:32]
  wire  _T_13 = A_zero & B_zero; // @[src/main/scala/rv32i/Fpu.scala 186:26]
  wire  _T_15 = rm == 3'h2; // @[src/main/scala/rv32i/Fpu.scala 186:81]
  wire  _T_16 = _T_6 ? A_sign : rm == 3'h2; // @[src/main/scala/rv32i/Fpu.scala 186:54]
  wire [31:0] _T_17 = {_T_16,31'h0}; // @[src/main/scala/rv32i/Fpu.scala 144:32]
  wire [47:0] _xSig_T = {A_sig,24'h0}; // @[src/main/scala/rv32i/Fpu.scala 188:56]
  wire [47:0] _ySig_T = {B_sig,24'h0}; // @[src/main/scala/rv32i/Fpu.scala 189:56]
  wire [31:0] _GEN_6 = A_zero & B_zero ? _T_17 : resBits; // @[src/main/scala/rv32i/Fpu.scala 171:21 186:37 174:57]
  wire [4:0] _GEN_7 = A_zero & B_zero ? 5'h0 : resFlags; // @[src/main/scala/rv32i/Fpu.scala 172:21 186:37 174:75]
  wire [3:0] _GEN_8 = A_zero & B_zero ? 4'h9 : 4'h3; // @[src/main/scala/rv32i/Fpu.scala 186:37 174:91 190:17]
  wire  _GEN_9 = A_zero & B_zero ? xSign : A_sign; // @[src/main/scala/rv32i/Fpu.scala 155:18 186:37 188:17]
  wire  _GEN_10 = A_zero & B_zero ? xZero : A_zero; // @[src/main/scala/rv32i/Fpu.scala 186:37 155:43 188:34]
  wire [47:0] _GEN_11 = A_zero & B_zero ? xSig : _xSig_T; // @[src/main/scala/rv32i/Fpu.scala 186:37 155:67 188:50]
  wire [12:0] _GEN_12 = A_zero & B_zero ? $signed(xExp) : $signed(A_exp); // @[src/main/scala/rv32i/Fpu.scala 186:37 155:95 188:81]
  wire  _GEN_13 = A_zero & B_zero ? ySign : sb; // @[src/main/scala/rv32i/Fpu.scala 156:18 186:37 189:17]
  wire  _GEN_14 = A_zero & B_zero ? yZero : B_zero; // @[src/main/scala/rv32i/Fpu.scala 186:37 156:43 189:34]
  wire [47:0] _GEN_15 = A_zero & B_zero ? ySig : _ySig_T; // @[src/main/scala/rv32i/Fpu.scala 186:37 156:67 189:50]
  wire [12:0] _GEN_16 = A_zero & B_zero ? $signed(yExp) : $signed(B_exp); // @[src/main/scala/rv32i/Fpu.scala 186:37 156:95 189:81]
  wire [31:0] _GEN_17 = B_inf ? _T_12 : _GEN_6; // @[src/main/scala/rv32i/Fpu.scala 185:26 174:57]
  wire [4:0] _GEN_18 = B_inf ? 5'h0 : _GEN_7; // @[src/main/scala/rv32i/Fpu.scala 185:26 174:75]
  wire [3:0] _GEN_19 = B_inf ? 4'h9 : _GEN_8; // @[src/main/scala/rv32i/Fpu.scala 185:26 174:91]
  wire  _GEN_20 = B_inf ? xSign : _GEN_9; // @[src/main/scala/rv32i/Fpu.scala 155:18 185:26]
  wire  _GEN_21 = B_inf ? xZero : _GEN_10; // @[src/main/scala/rv32i/Fpu.scala 185:26 155:43]
  wire [47:0] _GEN_22 = B_inf ? xSig : _GEN_11; // @[src/main/scala/rv32i/Fpu.scala 185:26 155:67]
  wire [12:0] _GEN_23 = B_inf ? $signed(xExp) : $signed(_GEN_12); // @[src/main/scala/rv32i/Fpu.scala 185:26 155:95]
  wire  _GEN_24 = B_inf ? ySign : _GEN_13; // @[src/main/scala/rv32i/Fpu.scala 156:18 185:26]
  wire  _GEN_25 = B_inf ? yZero : _GEN_14; // @[src/main/scala/rv32i/Fpu.scala 185:26 156:43]
  wire [47:0] _GEN_26 = B_inf ? ySig : _GEN_15; // @[src/main/scala/rv32i/Fpu.scala 185:26 156:67]
  wire [12:0] _GEN_27 = B_inf ? $signed(yExp) : $signed(_GEN_16); // @[src/main/scala/rv32i/Fpu.scala 185:26 156:95]
  wire [31:0] _GEN_28 = A_inf ? _T_7 : _GEN_17; // @[src/main/scala/rv32i/Fpu.scala 184:26 174:57]
  wire [4:0] _GEN_29 = A_inf ? 5'h0 : _GEN_18; // @[src/main/scala/rv32i/Fpu.scala 184:26 174:75]
  wire [3:0] _GEN_30 = A_inf ? 4'h9 : _GEN_19; // @[src/main/scala/rv32i/Fpu.scala 184:26 174:91]
  wire  _GEN_31 = A_inf ? xSign : _GEN_20; // @[src/main/scala/rv32i/Fpu.scala 155:18 184:26]
  wire  _GEN_32 = A_inf ? xZero : _GEN_21; // @[src/main/scala/rv32i/Fpu.scala 184:26 155:43]
  wire [47:0] _GEN_33 = A_inf ? xSig : _GEN_22; // @[src/main/scala/rv32i/Fpu.scala 184:26 155:67]
  wire [12:0] _GEN_34 = A_inf ? $signed(xExp) : $signed(_GEN_23); // @[src/main/scala/rv32i/Fpu.scala 184:26 155:95]
  wire  _GEN_35 = A_inf ? ySign : _GEN_24; // @[src/main/scala/rv32i/Fpu.scala 156:18 184:26]
  wire  _GEN_36 = A_inf ? yZero : _GEN_25; // @[src/main/scala/rv32i/Fpu.scala 184:26 156:43]
  wire [47:0] _GEN_37 = A_inf ? ySig : _GEN_26; // @[src/main/scala/rv32i/Fpu.scala 184:26 156:67]
  wire [12:0] _GEN_38 = A_inf ? $signed(yExp) : $signed(_GEN_27); // @[src/main/scala/rv32i/Fpu.scala 184:26 156:95]
  wire [31:0] _GEN_39 = A_inf & B_inf ? _T_8 : _GEN_28; // @[src/main/scala/rv32i/Fpu.scala 183:35 174:57]
  wire [4:0] _GEN_40 = A_inf & B_inf ? _T_10 : _GEN_29; // @[src/main/scala/rv32i/Fpu.scala 183:35 174:75]
  wire [3:0] _GEN_41 = A_inf & B_inf ? 4'h9 : _GEN_30; // @[src/main/scala/rv32i/Fpu.scala 183:35 174:91]
  wire [31:0] _GEN_50 = A_nan | B_nan ? 32'h7fc00000 : _GEN_39; // @[src/main/scala/rv32i/Fpu.scala 182:28 174:57]
  wire [4:0] _GEN_51 = A_nan | B_nan ? _T_4 : _GEN_40; // @[src/main/scala/rv32i/Fpu.scala 182:28 174:75]
  wire [3:0] _GEN_52 = A_nan | B_nan ? 4'h9 : _GEN_41; // @[src/main/scala/rv32i/Fpu.scala 182:28 174:91]
  wire  _ps_T = A_sign ^ B_sign; // @[src/main/scala/rv32i/Fpu.scala 193:23]
  wire  ps = A_sign ^ B_sign ^ negProd; // @[src/main/scala/rv32i/Fpu.scala 193:32]
  wire  cs = C_sign ^ negC; // @[src/main/scala/rv32i/Fpu.scala 194:23]
  wire  infTimesZero = A_inf & B_zero | A_zero & B_inf; // @[src/main/scala/rv32i/Fpu.scala 195:44]
  wire [4:0] _T_25 = _T_3 | isFma & C_snan ? 5'h10 : 5'h0; // @[src/main/scala/rv32i/Fpu.scala 198:26]
  wire  _T_27 = isFma & C_inf; // @[src/main/scala/rv32i/Fpu.scala 201:22]
  wire [31:0] _T_30 = {ps,31'h7f800000}; // @[src/main/scala/rv32i/Fpu.scala 143:32]
  wire [31:0] _GEN_61 = isFma & C_inf & cs != ps ? 32'h7fc00000 : _T_30; // @[src/main/scala/rv32i/Fpu.scala 201:45 174:{57,57}]
  wire [4:0] _GEN_62 = isFma & C_inf & cs != ps ? 5'h10 : 5'h0; // @[src/main/scala/rv32i/Fpu.scala 201:45 174:{75,75}]
  wire [31:0] _T_32 = {cs,31'h7f800000}; // @[src/main/scala/rv32i/Fpu.scala 143:32]
  wire  _T_39 = isMul | ps == cs ? ps : _T_15; // @[src/main/scala/rv32i/Fpu.scala 205:26]
  wire [31:0] _T_40 = {_T_39,31'h0}; // @[src/main/scala/rv32i/Fpu.scala 144:32]
  wire [12:0] _xExp_T_2 = $signed(A_exp) + $signed(B_exp); // @[src/main/scala/rv32i/Fpu.scala 209:65]
  wire [47:0] _ySig_T_1 = {C_sig,24'h0}; // @[src/main/scala/rv32i/Fpu.scala 210:61]
  wire [31:0] _GEN_64 = (A_zero | B_zero) & (isMul | C_zero) ? _T_40 : resBits; // @[src/main/scala/rv32i/Fpu.scala 171:21 174:57 204:60]
  wire [4:0] _GEN_65 = (A_zero | B_zero) & (isMul | C_zero) ? 5'h0 : resFlags; // @[src/main/scala/rv32i/Fpu.scala 172:21 204:60 174:75]
  wire [3:0] _GEN_66 = (A_zero | B_zero) & (isMul | C_zero) ? 4'h9 : 4'h2; // @[src/main/scala/rv32i/Fpu.scala 204:60 174:91 211:17]
  wire [47:0] _GEN_67 = (A_zero | B_zero) & (isMul | C_zero) ? acc : 48'h0; // @[src/main/scala/rv32i/Fpu.scala 157:21 204:60 208:15]
  wire [47:0] _GEN_68 = (A_zero | B_zero) & (isMul | C_zero) ? mcand : {{24'd0}, A_sig}; // @[src/main/scala/rv32i/Fpu.scala 158:21 204:60 208:29]
  wire [23:0] _GEN_69 = (A_zero | B_zero) & (isMul | C_zero) ? mplier : B_sig; // @[src/main/scala/rv32i/Fpu.scala 159:21 204:60 208:46]
  wire [4:0] _GEN_70 = (A_zero | B_zero) & (isMul | C_zero) ? count : 5'h0; // @[src/main/scala/rv32i/Fpu.scala 160:21 204:60 208:62]
  wire  _GEN_71 = (A_zero | B_zero) & (isMul | C_zero) ? xSign : ps; // @[src/main/scala/rv32i/Fpu.scala 155:18 204:60 209:17]
  wire  _GEN_72 = (A_zero | B_zero) & (isMul | C_zero) ? xZero : A_zero | B_zero; // @[src/main/scala/rv32i/Fpu.scala 155:43 204:60 209:30]
  wire [12:0] _GEN_73 = (A_zero | B_zero) & (isMul | C_zero) ? $signed(xExp) : $signed(_xExp_T_2); // @[src/main/scala/rv32i/Fpu.scala 204:60 155:95 209:56]
  wire  _GEN_74 = (A_zero | B_zero) & (isMul | C_zero) ? ySign : cs; // @[src/main/scala/rv32i/Fpu.scala 156:18 204:60 210:17]
  wire  _GEN_75 = (A_zero | B_zero) & (isMul | C_zero) ? yZero : isMul | C_zero; // @[src/main/scala/rv32i/Fpu.scala 156:43 204:60 210:30]
  wire [47:0] _GEN_76 = (A_zero | B_zero) & (isMul | C_zero) ? ySig : _ySig_T_1; // @[src/main/scala/rv32i/Fpu.scala 204:60 156:67 210:55]
  wire [12:0] _GEN_77 = (A_zero | B_zero) & (isMul | C_zero) ? $signed(yExp) : $signed(C_exp); // @[src/main/scala/rv32i/Fpu.scala 204:60 156:95 210:86]
  wire [31:0] _GEN_78 = _T_27 ? _T_32 : _GEN_64; // @[src/main/scala/rv32i/Fpu.scala 203:35 174:57]
  wire [4:0] _GEN_79 = _T_27 ? 5'h0 : _GEN_65; // @[src/main/scala/rv32i/Fpu.scala 203:35 174:75]
  wire [3:0] _GEN_80 = _T_27 ? 4'h9 : _GEN_66; // @[src/main/scala/rv32i/Fpu.scala 203:35 174:91]
  wire [47:0] _GEN_81 = _T_27 ? acc : _GEN_67; // @[src/main/scala/rv32i/Fpu.scala 157:21 203:35]
  wire [47:0] _GEN_82 = _T_27 ? mcand : _GEN_68; // @[src/main/scala/rv32i/Fpu.scala 158:21 203:35]
  wire [23:0] _GEN_83 = _T_27 ? mplier : _GEN_69; // @[src/main/scala/rv32i/Fpu.scala 159:21 203:35]
  wire [4:0] _GEN_84 = _T_27 ? count : _GEN_70; // @[src/main/scala/rv32i/Fpu.scala 160:21 203:35]
  wire  _GEN_85 = _T_27 ? xSign : _GEN_71; // @[src/main/scala/rv32i/Fpu.scala 155:18 203:35]
  wire  _GEN_86 = _T_27 ? xZero : _GEN_72; // @[src/main/scala/rv32i/Fpu.scala 203:35 155:43]
  wire [12:0] _GEN_87 = _T_27 ? $signed(xExp) : $signed(_GEN_73); // @[src/main/scala/rv32i/Fpu.scala 203:35 155:95]
  wire  _GEN_88 = _T_27 ? ySign : _GEN_74; // @[src/main/scala/rv32i/Fpu.scala 156:18 203:35]
  wire  _GEN_89 = _T_27 ? yZero : _GEN_75; // @[src/main/scala/rv32i/Fpu.scala 203:35 156:43]
  wire [47:0] _GEN_90 = _T_27 ? ySig : _GEN_76; // @[src/main/scala/rv32i/Fpu.scala 203:35 156:67]
  wire [12:0] _GEN_91 = _T_27 ? $signed(yExp) : $signed(_GEN_77); // @[src/main/scala/rv32i/Fpu.scala 203:35 156:95]
  wire [31:0] _GEN_92 = A_inf | B_inf ? _GEN_61 : _GEN_78; // @[src/main/scala/rv32i/Fpu.scala 200:35]
  wire [4:0] _GEN_93 = A_inf | B_inf ? _GEN_62 : _GEN_79; // @[src/main/scala/rv32i/Fpu.scala 200:35]
  wire [3:0] _GEN_94 = A_inf | B_inf ? 4'h9 : _GEN_80; // @[src/main/scala/rv32i/Fpu.scala 200:35]
  wire [47:0] _GEN_95 = A_inf | B_inf ? acc : _GEN_81; // @[src/main/scala/rv32i/Fpu.scala 157:21 200:35]
  wire [47:0] _GEN_96 = A_inf | B_inf ? mcand : _GEN_82; // @[src/main/scala/rv32i/Fpu.scala 158:21 200:35]
  wire [23:0] _GEN_97 = A_inf | B_inf ? mplier : _GEN_83; // @[src/main/scala/rv32i/Fpu.scala 159:21 200:35]
  wire [4:0] _GEN_98 = A_inf | B_inf ? count : _GEN_84; // @[src/main/scala/rv32i/Fpu.scala 160:21 200:35]
  wire  _GEN_99 = A_inf | B_inf ? xSign : _GEN_85; // @[src/main/scala/rv32i/Fpu.scala 155:18 200:35]
  wire  _GEN_100 = A_inf | B_inf ? xZero : _GEN_86; // @[src/main/scala/rv32i/Fpu.scala 200:35 155:43]
  wire [12:0] _GEN_101 = A_inf | B_inf ? $signed(xExp) : $signed(_GEN_87); // @[src/main/scala/rv32i/Fpu.scala 200:35 155:95]
  wire  _GEN_102 = A_inf | B_inf ? ySign : _GEN_88; // @[src/main/scala/rv32i/Fpu.scala 156:18 200:35]
  wire  _GEN_103 = A_inf | B_inf ? yZero : _GEN_89; // @[src/main/scala/rv32i/Fpu.scala 200:35 156:43]
  wire [47:0] _GEN_104 = A_inf | B_inf ? ySig : _GEN_90; // @[src/main/scala/rv32i/Fpu.scala 200:35 156:67]
  wire [12:0] _GEN_105 = A_inf | B_inf ? $signed(yExp) : $signed(_GEN_91); // @[src/main/scala/rv32i/Fpu.scala 200:35 156:95]
  wire [31:0] _GEN_106 = _T_2 | isFma & C_nan ? 32'h7fc00000 : _GEN_92; // @[src/main/scala/rv32i/Fpu.scala 197:55 174:57]
  wire [4:0] _GEN_107 = _T_2 | isFma & C_nan ? _T_25 : _GEN_93; // @[src/main/scala/rv32i/Fpu.scala 197:55 174:75]
  wire [3:0] _GEN_108 = _T_2 | isFma & C_nan ? 4'h9 : _GEN_94; // @[src/main/scala/rv32i/Fpu.scala 197:55 174:91]
  wire [47:0] _GEN_109 = _T_2 | isFma & C_nan ? acc : _GEN_95; // @[src/main/scala/rv32i/Fpu.scala 157:21 197:55]
  wire [47:0] _GEN_110 = _T_2 | isFma & C_nan ? mcand : _GEN_96; // @[src/main/scala/rv32i/Fpu.scala 158:21 197:55]
  wire [23:0] _GEN_111 = _T_2 | isFma & C_nan ? mplier : _GEN_97; // @[src/main/scala/rv32i/Fpu.scala 159:21 197:55]
  wire [4:0] _GEN_112 = _T_2 | isFma & C_nan ? count : _GEN_98; // @[src/main/scala/rv32i/Fpu.scala 160:21 197:55]
  wire  _GEN_113 = _T_2 | isFma & C_nan ? xSign : _GEN_99; // @[src/main/scala/rv32i/Fpu.scala 155:18 197:55]
  wire  _GEN_114 = _T_2 | isFma & C_nan ? xZero : _GEN_100; // @[src/main/scala/rv32i/Fpu.scala 155:43 197:55]
  wire [12:0] _GEN_115 = _T_2 | isFma & C_nan ? $signed(xExp) : $signed(_GEN_101); // @[src/main/scala/rv32i/Fpu.scala 197:55 155:95]
  wire  _GEN_116 = _T_2 | isFma & C_nan ? ySign : _GEN_102; // @[src/main/scala/rv32i/Fpu.scala 156:18 197:55]
  wire  _GEN_117 = _T_2 | isFma & C_nan ? yZero : _GEN_103; // @[src/main/scala/rv32i/Fpu.scala 156:43 197:55]
  wire [47:0] _GEN_118 = _T_2 | isFma & C_nan ? ySig : _GEN_104; // @[src/main/scala/rv32i/Fpu.scala 197:55 156:67]
  wire [12:0] _GEN_119 = _T_2 | isFma & C_nan ? $signed(yExp) : $signed(_GEN_105); // @[src/main/scala/rv32i/Fpu.scala 197:55 156:95]
  wire [31:0] _GEN_120 = infTimesZero ? 32'h7fc00000 : _GEN_106; // @[src/main/scala/rv32i/Fpu.scala 196:26 174:57]
  wire [4:0] _GEN_121 = infTimesZero ? 5'h10 : _GEN_107; // @[src/main/scala/rv32i/Fpu.scala 196:26 174:75]
  wire [3:0] _GEN_122 = infTimesZero ? 4'h9 : _GEN_108; // @[src/main/scala/rv32i/Fpu.scala 196:26 174:91]
  wire [47:0] _GEN_123 = infTimesZero ? acc : _GEN_109; // @[src/main/scala/rv32i/Fpu.scala 157:21 196:26]
  wire [47:0] _GEN_124 = infTimesZero ? mcand : _GEN_110; // @[src/main/scala/rv32i/Fpu.scala 158:21 196:26]
  wire [23:0] _GEN_125 = infTimesZero ? mplier : _GEN_111; // @[src/main/scala/rv32i/Fpu.scala 159:21 196:26]
  wire [4:0] _GEN_126 = infTimesZero ? count : _GEN_112; // @[src/main/scala/rv32i/Fpu.scala 160:21 196:26]
  wire [31:0] _T_47 = {_ps_T,31'h7f800000}; // @[src/main/scala/rv32i/Fpu.scala 143:32]
  wire [31:0] _T_48 = {_ps_T,31'h0}; // @[src/main/scala/rv32i/Fpu.scala 144:32]
  wire [12:0] _rawE_T_2 = $signed(A_exp) - $signed(B_exp); // @[src/main/scala/rv32i/Fpu.scala 223:37]
  wire [12:0] _rawE_T_5 = $signed(_rawE_T_2) - 13'sh1a; // @[src/main/scala/rv32i/Fpu.scala 223:45]
  wire [31:0] _GEN_134 = A_zero ? _T_48 : resBits; // @[src/main/scala/rv32i/Fpu.scala 171:21 220:27 174:57]
  wire [4:0] _GEN_135 = A_zero ? 5'h0 : resFlags; // @[src/main/scala/rv32i/Fpu.scala 172:21 220:27 174:75]
  wire [3:0] _GEN_136 = A_zero ? 4'h9 : 4'h4; // @[src/main/scala/rv32i/Fpu.scala 220:27 174:91 224:17]
  wire [30:0] _GEN_137 = A_zero ? rem : {{7'd0}, A_sig}; // @[src/main/scala/rv32i/Fpu.scala 161:21 220:27 222:15]
  wire [23:0] _GEN_138 = A_zero ? divisor : B_sig; // @[src/main/scala/rv32i/Fpu.scala 163:21 220:27 222:33]
  wire [26:0] _GEN_139 = A_zero ? quo : 27'h0; // @[src/main/scala/rv32i/Fpu.scala 162:21 220:27 222:47]
  wire [4:0] _GEN_140 = A_zero ? count : 5'h0; // @[src/main/scala/rv32i/Fpu.scala 160:21 220:27 222:61]
  wire  _GEN_141 = A_zero ? rSign : _ps_T; // @[src/main/scala/rv32i/Fpu.scala 168:21 220:27 223:17]
  wire [12:0] _GEN_142 = A_zero ? $signed(rawE) : $signed(_rawE_T_5); // @[src/main/scala/rv32i/Fpu.scala 166:21 220:27 223:28]
  wire [31:0] _GEN_143 = B_zero ? _T_47 : _GEN_134; // @[src/main/scala/rv32i/Fpu.scala 219:27 174:57]
  wire [4:0] _GEN_144 = B_zero ? 5'h8 : _GEN_135; // @[src/main/scala/rv32i/Fpu.scala 219:27 174:75]
  wire [3:0] _GEN_145 = B_zero ? 4'h9 : _GEN_136; // @[src/main/scala/rv32i/Fpu.scala 219:27 174:91]
  wire [30:0] _GEN_146 = B_zero ? rem : _GEN_137; // @[src/main/scala/rv32i/Fpu.scala 161:21 219:27]
  wire [23:0] _GEN_147 = B_zero ? divisor : _GEN_138; // @[src/main/scala/rv32i/Fpu.scala 163:21 219:27]
  wire [26:0] _GEN_148 = B_zero ? quo : _GEN_139; // @[src/main/scala/rv32i/Fpu.scala 162:21 219:27]
  wire [4:0] _GEN_149 = B_zero ? count : _GEN_140; // @[src/main/scala/rv32i/Fpu.scala 160:21 219:27]
  wire  _GEN_150 = B_zero ? rSign : _GEN_141; // @[src/main/scala/rv32i/Fpu.scala 168:21 219:27]
  wire [12:0] _GEN_151 = B_zero ? $signed(rawE) : $signed(_GEN_142); // @[src/main/scala/rv32i/Fpu.scala 166:21 219:27]
  wire [31:0] _GEN_152 = B_inf ? _T_48 : _GEN_143; // @[src/main/scala/rv32i/Fpu.scala 218:26 174:57]
  wire [4:0] _GEN_153 = B_inf ? 5'h0 : _GEN_144; // @[src/main/scala/rv32i/Fpu.scala 218:26 174:75]
  wire [3:0] _GEN_154 = B_inf ? 4'h9 : _GEN_145; // @[src/main/scala/rv32i/Fpu.scala 218:26 174:91]
  wire [30:0] _GEN_155 = B_inf ? rem : _GEN_146; // @[src/main/scala/rv32i/Fpu.scala 161:21 218:26]
  wire [23:0] _GEN_156 = B_inf ? divisor : _GEN_147; // @[src/main/scala/rv32i/Fpu.scala 163:21 218:26]
  wire [26:0] _GEN_157 = B_inf ? quo : _GEN_148; // @[src/main/scala/rv32i/Fpu.scala 162:21 218:26]
  wire [4:0] _GEN_158 = B_inf ? count : _GEN_149; // @[src/main/scala/rv32i/Fpu.scala 160:21 218:26]
  wire  _GEN_159 = B_inf ? rSign : _GEN_150; // @[src/main/scala/rv32i/Fpu.scala 168:21 218:26]
  wire [12:0] _GEN_160 = B_inf ? $signed(rawE) : $signed(_GEN_151); // @[src/main/scala/rv32i/Fpu.scala 166:21 218:26]
  wire [31:0] _GEN_161 = A_inf ? _T_47 : _GEN_152; // @[src/main/scala/rv32i/Fpu.scala 217:26 174:57]
  wire [4:0] _GEN_162 = A_inf ? 5'h0 : _GEN_153; // @[src/main/scala/rv32i/Fpu.scala 217:26 174:75]
  wire [3:0] _GEN_163 = A_inf ? 4'h9 : _GEN_154; // @[src/main/scala/rv32i/Fpu.scala 217:26 174:91]
  wire [30:0] _GEN_164 = A_inf ? rem : _GEN_155; // @[src/main/scala/rv32i/Fpu.scala 161:21 217:26]
  wire [23:0] _GEN_165 = A_inf ? divisor : _GEN_156; // @[src/main/scala/rv32i/Fpu.scala 163:21 217:26]
  wire [26:0] _GEN_166 = A_inf ? quo : _GEN_157; // @[src/main/scala/rv32i/Fpu.scala 162:21 217:26]
  wire [4:0] _GEN_167 = A_inf ? count : _GEN_158; // @[src/main/scala/rv32i/Fpu.scala 160:21 217:26]
  wire  _GEN_168 = A_inf ? rSign : _GEN_159; // @[src/main/scala/rv32i/Fpu.scala 168:21 217:26]
  wire [12:0] _GEN_169 = A_inf ? $signed(rawE) : $signed(_GEN_160); // @[src/main/scala/rv32i/Fpu.scala 166:21 217:26]
  wire [31:0] _GEN_170 = _T_13 | _T_5 ? 32'h7fc00000 : _GEN_161; // @[src/main/scala/rv32i/Fpu.scala 174:57 216:59]
  wire [4:0] _GEN_171 = _T_13 | _T_5 ? 5'h10 : _GEN_162; // @[src/main/scala/rv32i/Fpu.scala 216:59 174:75]
  wire [3:0] _GEN_172 = _T_13 | _T_5 ? 4'h9 : _GEN_163; // @[src/main/scala/rv32i/Fpu.scala 216:59 174:91]
  wire [30:0] _GEN_173 = _T_13 | _T_5 ? rem : _GEN_164; // @[src/main/scala/rv32i/Fpu.scala 161:21 216:59]
  wire [23:0] _GEN_174 = _T_13 | _T_5 ? divisor : _GEN_165; // @[src/main/scala/rv32i/Fpu.scala 163:21 216:59]
  wire [26:0] _GEN_175 = _T_13 | _T_5 ? quo : _GEN_166; // @[src/main/scala/rv32i/Fpu.scala 162:21 216:59]
  wire [4:0] _GEN_176 = _T_13 | _T_5 ? count : _GEN_167; // @[src/main/scala/rv32i/Fpu.scala 160:21 216:59]
  wire  _GEN_177 = _T_13 | _T_5 ? rSign : _GEN_168; // @[src/main/scala/rv32i/Fpu.scala 168:21 216:59]
  wire [12:0] _GEN_178 = _T_13 | _T_5 ? $signed(rawE) : $signed(_GEN_169); // @[src/main/scala/rv32i/Fpu.scala 166:21 216:59]
  wire [31:0] _GEN_179 = _T_2 ? 32'h7fc00000 : _GEN_170; // @[src/main/scala/rv32i/Fpu.scala 215:28 174:57]
  wire [4:0] _GEN_180 = _T_2 ? _T_4 : _GEN_171; // @[src/main/scala/rv32i/Fpu.scala 215:28 174:75]
  wire [3:0] _GEN_181 = _T_2 ? 4'h9 : _GEN_172; // @[src/main/scala/rv32i/Fpu.scala 215:28 174:91]
  wire [30:0] _GEN_182 = _T_2 ? rem : _GEN_173; // @[src/main/scala/rv32i/Fpu.scala 161:21 215:28]
  wire [23:0] _GEN_183 = _T_2 ? divisor : _GEN_174; // @[src/main/scala/rv32i/Fpu.scala 163:21 215:28]
  wire [26:0] _GEN_184 = _T_2 ? quo : _GEN_175; // @[src/main/scala/rv32i/Fpu.scala 162:21 215:28]
  wire [4:0] _GEN_185 = _T_2 ? count : _GEN_176; // @[src/main/scala/rv32i/Fpu.scala 160:21 215:28]
  wire  _GEN_186 = _T_2 ? rSign : _GEN_177; // @[src/main/scala/rv32i/Fpu.scala 168:21 215:28]
  wire [12:0] _GEN_187 = _T_2 ? $signed(rawE) : $signed(_GEN_178); // @[src/main/scala/rv32i/Fpu.scala 166:21 215:28]
  wire [4:0] _T_51 = A_snan ? 5'h10 : 5'h0; // @[src/main/scala/rv32i/Fpu.scala 227:36]
  wire [12:0] e0 = $signed(A_exp) - 13'sh17; // @[src/main/scala/rv32i/Fpu.scala 232:27]
  wire  odd = e0[0]; // @[src/main/scala/rv32i/Fpu.scala 233:23]
  wire [24:0] _m_T = {A_sig,1'h0}; // @[src/main/scala/rv32i/Fpu.scala 234:33]
  wire [24:0] _m_T_1 = {1'h0,A_sig}; // @[src/main/scala/rv32i/Fpu.scala 234:55]
  wire [24:0] m = odd ? _m_T : _m_T_1; // @[src/main/scala/rv32i/Fpu.scala 234:24]
  wire [12:0] _e1_T_2 = $signed(e0) - 13'sh1; // @[src/main/scala/rv32i/Fpu.scala 235:33]
  wire [12:0] e1 = odd ? $signed(_e1_T_2) : $signed(e0); // @[src/main/scala/rv32i/Fpu.scala 235:24]
  wire [53:0] _radicand_T = {1'h0,m,28'h0}; // @[src/main/scala/rv32i/Fpu.scala 236:26]
  wire [11:0] _rawE_T_6 = e1[12:1]; // @[src/main/scala/rv32i/Fpu.scala 238:41]
  wire [12:0] _GEN_407 = {{1{_rawE_T_6[11]}},_rawE_T_6}; // @[src/main/scala/rv32i/Fpu.scala 238:47]
  wire [12:0] _rawE_T_9 = $signed(_GEN_407) - 13'she; // @[src/main/scala/rv32i/Fpu.scala 238:47]
  wire [31:0] _GEN_188 = A_inf ? 32'h7f800000 : resBits; // @[src/main/scala/rv32i/Fpu.scala 171:21 230:26 174:57]
  wire [4:0] _GEN_189 = A_inf ? 5'h0 : resFlags; // @[src/main/scala/rv32i/Fpu.scala 172:21 230:26 174:75]
  wire [3:0] _GEN_190 = A_inf ? 4'h9 : 4'h5; // @[src/main/scala/rv32i/Fpu.scala 230:26 174:91 239:17]
  wire [53:0] _GEN_191 = A_inf ? radicand : _radicand_T; // @[src/main/scala/rv32i/Fpu.scala 164:21 230:26 236:20]
  wire [30:0] _GEN_192 = A_inf ? rem : 31'h0; // @[src/main/scala/rv32i/Fpu.scala 161:21 230:26 237:15]
  wire [26:0] _GEN_193 = A_inf ? quo : 27'h0; // @[src/main/scala/rv32i/Fpu.scala 162:21 230:26 237:27]
  wire [4:0] _GEN_194 = A_inf ? count : 5'h0; // @[src/main/scala/rv32i/Fpu.scala 160:21 230:26 237:41]
  wire  _GEN_195 = A_inf & rSign; // @[src/main/scala/rv32i/Fpu.scala 168:21 230:26 238:17]
  wire [12:0] _GEN_196 = A_inf ? $signed(rawE) : $signed(_rawE_T_9); // @[src/main/scala/rv32i/Fpu.scala 166:21 230:26 238:34]
  wire [31:0] _GEN_197 = A_sign ? 32'h7fc00000 : _GEN_188; // @[src/main/scala/rv32i/Fpu.scala 229:27 174:57]
  wire [4:0] _GEN_198 = A_sign ? 5'h10 : _GEN_189; // @[src/main/scala/rv32i/Fpu.scala 229:27 174:75]
  wire [3:0] _GEN_199 = A_sign ? 4'h9 : _GEN_190; // @[src/main/scala/rv32i/Fpu.scala 229:27 174:91]
  wire [53:0] _GEN_200 = A_sign ? radicand : _GEN_191; // @[src/main/scala/rv32i/Fpu.scala 164:21 229:27]
  wire [30:0] _GEN_201 = A_sign ? rem : _GEN_192; // @[src/main/scala/rv32i/Fpu.scala 161:21 229:27]
  wire [26:0] _GEN_202 = A_sign ? quo : _GEN_193; // @[src/main/scala/rv32i/Fpu.scala 162:21 229:27]
  wire [4:0] _GEN_203 = A_sign ? count : _GEN_194; // @[src/main/scala/rv32i/Fpu.scala 160:21 229:27]
  wire  _GEN_204 = A_sign ? rSign : _GEN_195; // @[src/main/scala/rv32i/Fpu.scala 168:21 229:27]
  wire [12:0] _GEN_205 = A_sign ? $signed(rawE) : $signed(_GEN_196); // @[src/main/scala/rv32i/Fpu.scala 166:21 229:27]
  wire [31:0] _GEN_206 = A_zero ? ra : _GEN_197; // @[src/main/scala/rv32i/Fpu.scala 228:27 174:57]
  wire [4:0] _GEN_207 = A_zero ? 5'h0 : _GEN_198; // @[src/main/scala/rv32i/Fpu.scala 228:27 174:75]
  wire [3:0] _GEN_208 = A_zero ? 4'h9 : _GEN_199; // @[src/main/scala/rv32i/Fpu.scala 228:27 174:91]
  wire [53:0] _GEN_209 = A_zero ? radicand : _GEN_200; // @[src/main/scala/rv32i/Fpu.scala 164:21 228:27]
  wire [30:0] _GEN_210 = A_zero ? rem : _GEN_201; // @[src/main/scala/rv32i/Fpu.scala 161:21 228:27]
  wire [26:0] _GEN_211 = A_zero ? quo : _GEN_202; // @[src/main/scala/rv32i/Fpu.scala 162:21 228:27]
  wire [4:0] _GEN_212 = A_zero ? count : _GEN_203; // @[src/main/scala/rv32i/Fpu.scala 160:21 228:27]
  wire  _GEN_213 = A_zero ? rSign : _GEN_204; // @[src/main/scala/rv32i/Fpu.scala 168:21 228:27]
  wire [12:0] _GEN_214 = A_zero ? $signed(rawE) : $signed(_GEN_205); // @[src/main/scala/rv32i/Fpu.scala 166:21 228:27]
  wire [31:0] _GEN_215 = A_nan ? 32'h7fc00000 : _GEN_206; // @[src/main/scala/rv32i/Fpu.scala 227:19 174:57]
  wire [4:0] _GEN_216 = A_nan ? _T_51 : _GEN_207; // @[src/main/scala/rv32i/Fpu.scala 227:19 174:75]
  wire [3:0] _GEN_217 = A_nan ? 4'h9 : _GEN_208; // @[src/main/scala/rv32i/Fpu.scala 227:19 174:91]
  wire [53:0] _GEN_218 = A_nan ? radicand : _GEN_209; // @[src/main/scala/rv32i/Fpu.scala 227:19 164:21]
  wire [30:0] _GEN_219 = A_nan ? rem : _GEN_210; // @[src/main/scala/rv32i/Fpu.scala 227:19 161:21]
  wire [26:0] _GEN_220 = A_nan ? quo : _GEN_211; // @[src/main/scala/rv32i/Fpu.scala 227:19 162:21]
  wire [4:0] _GEN_221 = A_nan ? count : _GEN_212; // @[src/main/scala/rv32i/Fpu.scala 227:19 160:21]
  wire  _GEN_222 = A_nan ? rSign : _GEN_213; // @[src/main/scala/rv32i/Fpu.scala 227:19 168:21]
  wire [12:0] _GEN_223 = A_nan ? $signed(rawE) : $signed(_GEN_214); // @[src/main/scala/rv32i/Fpu.scala 227:19 166:21]
  wire  _neg_T = op == 4'hb; // @[src/main/scala/rv32i/Fpu.scala 131:44]
  wire  neg = _neg_T & A_sign; // @[src/main/scala/rv32i/Fpu.scala 244:35]
  wire [31:0] _mag_T_1 = 32'h0 - ra; // @[src/main/scala/rv32i/Fpu.scala 245:36]
  wire [31:0] mag = neg ? _mag_T_1 : ra; // @[src/main/scala/rv32i/Fpu.scala 245:20]
  wire [31:0] _GEN_224 = mag == 32'h0 ? 32'h0 : resBits; // @[src/main/scala/rv32i/Fpu.scala 171:21 246:25 174:57]
  wire [4:0] _GEN_225 = mag == 32'h0 ? 5'h0 : resFlags; // @[src/main/scala/rv32i/Fpu.scala 172:21 246:25 174:75]
  wire [3:0] _GEN_226 = mag == 32'h0 ? 4'h9 : 4'h6; // @[src/main/scala/rv32i/Fpu.scala 246:25 174:91 248:15]
  wire [55:0] _GEN_227 = mag == 32'h0 ? raw : {{24'd0}, mag}; // @[src/main/scala/rv32i/Fpu.scala 165:21 246:25 247:13]
  wire [12:0] _GEN_228 = mag == 32'h0 ? $signed(rawE) : $signed(13'sh0); // @[src/main/scala/rv32i/Fpu.scala 166:21 246:25 247:26]
  wire  _GEN_229 = mag == 32'h0 ? rSign : neg; // @[src/main/scala/rv32i/Fpu.scala 168:21 246:25 247:41]
  wire [3:0] _GEN_230 = isToInt ? 4'h8 : _GEN_226; // @[src/main/scala/rv32i/Fpu.scala 241:25 242:13]
  wire [31:0] _GEN_231 = isToInt ? resBits : _GEN_224; // @[src/main/scala/rv32i/Fpu.scala 171:21 241:25]
  wire [4:0] _GEN_232 = isToInt ? resFlags : _GEN_225; // @[src/main/scala/rv32i/Fpu.scala 172:21 241:25]
  wire [55:0] _GEN_233 = isToInt ? raw : _GEN_227; // @[src/main/scala/rv32i/Fpu.scala 165:21 241:25]
  wire [12:0] _GEN_234 = isToInt ? $signed(rawE) : $signed(_GEN_228); // @[src/main/scala/rv32i/Fpu.scala 166:21 241:25]
  wire  _GEN_235 = isToInt ? rSign : _GEN_229; // @[src/main/scala/rv32i/Fpu.scala 168:21 241:25]
  wire [31:0] _GEN_236 = isSqrt ? _GEN_215 : _GEN_231; // @[src/main/scala/rv32i/Fpu.scala 226:24]
  wire [4:0] _GEN_237 = isSqrt ? _GEN_216 : _GEN_232; // @[src/main/scala/rv32i/Fpu.scala 226:24]
  wire [3:0] _GEN_238 = isSqrt ? _GEN_217 : _GEN_230; // @[src/main/scala/rv32i/Fpu.scala 226:24]
  wire [53:0] _GEN_239 = isSqrt ? _GEN_218 : radicand; // @[src/main/scala/rv32i/Fpu.scala 164:21 226:24]
  wire [30:0] _GEN_240 = isSqrt ? _GEN_219 : rem; // @[src/main/scala/rv32i/Fpu.scala 161:21 226:24]
  wire [26:0] _GEN_241 = isSqrt ? _GEN_220 : quo; // @[src/main/scala/rv32i/Fpu.scala 162:21 226:24]
  wire [4:0] _GEN_242 = isSqrt ? _GEN_221 : count; // @[src/main/scala/rv32i/Fpu.scala 160:21 226:24]
  wire  _GEN_243 = isSqrt ? _GEN_222 : _GEN_235; // @[src/main/scala/rv32i/Fpu.scala 226:24]
  wire [12:0] _GEN_244 = isSqrt ? $signed(_GEN_223) : $signed(_GEN_234); // @[src/main/scala/rv32i/Fpu.scala 226:24]
  wire [55:0] _GEN_245 = isSqrt ? raw : _GEN_233; // @[src/main/scala/rv32i/Fpu.scala 165:21 226:24]
  wire [31:0] _GEN_246 = isDiv ? _GEN_179 : _GEN_236; // @[src/main/scala/rv32i/Fpu.scala 213:23]
  wire [4:0] _GEN_247 = isDiv ? _GEN_180 : _GEN_237; // @[src/main/scala/rv32i/Fpu.scala 213:23]
  wire [3:0] _GEN_248 = isDiv ? _GEN_181 : _GEN_238; // @[src/main/scala/rv32i/Fpu.scala 213:23]
  wire [30:0] _GEN_249 = isDiv ? _GEN_182 : _GEN_240; // @[src/main/scala/rv32i/Fpu.scala 213:23]
  wire [26:0] _GEN_251 = isDiv ? _GEN_184 : _GEN_241; // @[src/main/scala/rv32i/Fpu.scala 213:23]
  wire [4:0] _GEN_252 = isDiv ? _GEN_185 : _GEN_242; // @[src/main/scala/rv32i/Fpu.scala 213:23]
  wire  _GEN_253 = isDiv ? _GEN_186 : _GEN_243; // @[src/main/scala/rv32i/Fpu.scala 213:23]
  wire [12:0] _GEN_254 = isDiv ? $signed(_GEN_187) : $signed(_GEN_244); // @[src/main/scala/rv32i/Fpu.scala 213:23]
  wire [53:0] _GEN_255 = isDiv ? radicand : _GEN_239; // @[src/main/scala/rv32i/Fpu.scala 164:21 213:23]
  wire [55:0] _GEN_256 = isDiv ? raw : _GEN_245; // @[src/main/scala/rv32i/Fpu.scala 165:21 213:23]
  wire [31:0] _GEN_257 = isMul | isFma ? _GEN_120 : _GEN_246; // @[src/main/scala/rv32i/Fpu.scala 192:32]
  wire [4:0] _GEN_258 = isMul | isFma ? _GEN_121 : _GEN_247; // @[src/main/scala/rv32i/Fpu.scala 192:32]
  wire [3:0] _GEN_259 = isMul | isFma ? _GEN_122 : _GEN_248; // @[src/main/scala/rv32i/Fpu.scala 192:32]
  wire [47:0] _GEN_261 = isMul | isFma ? _GEN_124 : mcand; // @[src/main/scala/rv32i/Fpu.scala 158:21 192:32]
  wire [4:0] _GEN_263 = isMul | isFma ? _GEN_126 : _GEN_252; // @[src/main/scala/rv32i/Fpu.scala 192:32]
  wire [30:0] _GEN_271 = isMul | isFma ? rem : _GEN_249; // @[src/main/scala/rv32i/Fpu.scala 161:21 192:32]
  wire [26:0] _GEN_273 = isMul | isFma ? quo : _GEN_251; // @[src/main/scala/rv32i/Fpu.scala 162:21 192:32]
  wire  _GEN_274 = isMul | isFma ? rSign : _GEN_253; // @[src/main/scala/rv32i/Fpu.scala 168:21 192:32]
  wire [12:0] _GEN_275 = isMul | isFma ? $signed(rawE) : $signed(_GEN_254); // @[src/main/scala/rv32i/Fpu.scala 166:21 192:32]
  wire [53:0] _GEN_276 = isMul | isFma ? radicand : _GEN_255; // @[src/main/scala/rv32i/Fpu.scala 164:21 192:32]
  wire [55:0] _GEN_277 = isMul | isFma ? raw : _GEN_256; // @[src/main/scala/rv32i/Fpu.scala 165:21 192:32]
  wire [31:0] _GEN_278 = isAddSub ? _GEN_50 : _GEN_257; // @[src/main/scala/rv32i/Fpu.scala 180:20]
  wire [4:0] _GEN_279 = isAddSub ? _GEN_51 : _GEN_258; // @[src/main/scala/rv32i/Fpu.scala 180:20]
  wire [3:0] _GEN_280 = isAddSub ? _GEN_52 : _GEN_259; // @[src/main/scala/rv32i/Fpu.scala 180:20]
  wire [47:0] _GEN_290 = isAddSub ? mcand : _GEN_261; // @[src/main/scala/rv32i/Fpu.scala 180:20 158:21]
  wire [4:0] _GEN_292 = isAddSub ? count : _GEN_263; // @[src/main/scala/rv32i/Fpu.scala 180:20 160:21]
  wire [30:0] _GEN_293 = isAddSub ? rem : _GEN_271; // @[src/main/scala/rv32i/Fpu.scala 180:20 161:21]
  wire  _GEN_296 = isAddSub ? rSign : _GEN_274; // @[src/main/scala/rv32i/Fpu.scala 180:20 168:21]
  wire [12:0] _GEN_297 = isAddSub ? $signed(rawE) : $signed(_GEN_275); // @[src/main/scala/rv32i/Fpu.scala 180:20 166:21]
  wire [53:0] _GEN_298 = isAddSub ? radicand : _GEN_276; // @[src/main/scala/rv32i/Fpu.scala 180:20 164:21]
  wire [55:0] _GEN_299 = isAddSub ? raw : _GEN_277; // @[src/main/scala/rv32i/Fpu.scala 180:20 165:21]
  wire  _GEN_300 = state == 4'h1 ? 1'h0 : sticky; // @[src/main/scala/rv32i/Fpu.scala 178:27 179:12 167:21]
  wire [31:0] _GEN_301 = state == 4'h1 ? _GEN_278 : resBits; // @[src/main/scala/rv32i/Fpu.scala 171:21 178:27]
  wire [4:0] _GEN_302 = state == 4'h1 ? _GEN_279 : resFlags; // @[src/main/scala/rv32i/Fpu.scala 172:21 178:27]
  wire [3:0] _GEN_303 = state == 4'h1 ? _GEN_280 : _GEN_5; // @[src/main/scala/rv32i/Fpu.scala 178:27]
  wire [47:0] _GEN_313 = state == 4'h1 ? _GEN_290 : mcand; // @[src/main/scala/rv32i/Fpu.scala 158:21 178:27]
  wire [30:0] _GEN_316 = state == 4'h1 ? _GEN_293 : rem; // @[src/main/scala/rv32i/Fpu.scala 161:21 178:27]
  wire  _GEN_319 = state == 4'h1 ? _GEN_296 : rSign; // @[src/main/scala/rv32i/Fpu.scala 168:21 178:27]
  wire [12:0] _GEN_320 = state == 4'h1 ? $signed(_GEN_297) : $signed(rawE); // @[src/main/scala/rv32i/Fpu.scala 166:21 178:27]
  wire [53:0] _GEN_321 = state == 4'h1 ? _GEN_298 : radicand; // @[src/main/scala/rv32i/Fpu.scala 164:21 178:27]
  wire [55:0] _GEN_322 = state == 4'h1 ? _GEN_299 : raw; // @[src/main/scala/rv32i/Fpu.scala 165:21 178:27]
  wire [47:0] _acc_T_1 = mplier[0] ? mcand : 48'h0; // @[src/main/scala/rv32i/Fpu.scala 255:24]
  wire [47:0] _acc_T_3 = acc + _acc_T_1; // @[src/main/scala/rv32i/Fpu.scala 255:19]
  wire [48:0] _mcand_T = {mcand, 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 256:21]
  wire [4:0] _count_T_1 = count + 5'h1; // @[src/main/scala/rv32i/Fpu.scala 258:21]
  wire [3:0] _GEN_323 = count == 5'h17 ? 4'h3 : _GEN_303; // @[src/main/scala/rv32i/Fpu.scala 259:{26,34}]
  wire [48:0] _GEN_325 = state == 4'h2 ? _mcand_T : {{1'd0}, _GEN_313}; // @[src/main/scala/rv32i/Fpu.scala 254:24 256:12]
  wire [3:0] _GEN_328 = state == 4'h2 ? _GEN_323 : _GEN_303; // @[src/main/scala/rv32i/Fpu.scala 254:24]
  wire  prodTop = acc[47]; // @[src/main/scala/rv32i/Fpu.scala 264:22]
  wire [48:0] _sigX_T = {acc, 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 265:58]
  wire [48:0] _sigX_T_1 = prodTop ? {{1'd0}, acc} : _sigX_T; // @[src/main/scala/rv32i/Fpu.scala 265:39]
  wire [47:0] sigX = isAddSub ? xSig : _sigX_T_1[47:0]; // @[src/main/scala/rv32i/Fpu.scala 265:19]
  wire [12:0] _expX_T_2 = $signed(xExp) + 13'sh1; // @[src/main/scala/rv32i/Fpu.scala 266:54]
  wire [12:0] _expX_T_3 = prodTop ? $signed(_expX_T_2) : $signed(xExp); // @[src/main/scala/rv32i/Fpu.scala 266:39]
  wire [12:0] expX = isAddSub ? $signed(xExp) : $signed(_expX_T_3); // @[src/main/scala/rv32i/Fpu.scala 266:19]
  wire  xBig = ~xZero & (yZero | $signed(expX) > $signed(yExp) | $signed(expX) == $signed(yExp) & sigX >= ySig); // @[src/main/scala/rv32i/Fpu.scala 267:23]
  wire [47:0] bigSig = xBig ? sigX : ySig; // @[src/main/scala/rv32i/Fpu.scala 268:23]
  wire [12:0] bigExp = xBig ? $signed(expX) : $signed(yExp); // @[src/main/scala/rv32i/Fpu.scala 269:23]
  wire  bigSign = xBig ? xSign : ySign; // @[src/main/scala/rv32i/Fpu.scala 270:23]
  wire [47:0] smallSig = xBig ? ySig : sigX; // @[src/main/scala/rv32i/Fpu.scala 271:23]
  wire [12:0] smallExp = xBig ? $signed(yExp) : $signed(expX); // @[src/main/scala/rv32i/Fpu.scala 272:23]
  wire  smallSign = xBig ? ySign : xSign; // @[src/main/scala/rv32i/Fpu.scala 273:24]
  wire  smallAbsent = xBig ? yZero : xZero; // @[src/main/scala/rv32i/Fpu.scala 274:26]
  wire [12:0] d = $signed(bigExp) - $signed(smallExp); // @[src/main/scala/rv32i/Fpu.scala 275:35]
  wire [5:0] dC = d > 13'h3f ? 6'h3f : d[5:0]; // @[src/main/scala/rv32i/Fpu.scala 276:18]
  wire [50:0] smallExt = {smallSig,3'h0}; // @[src/main/scala/rv32i/Fpu.scala 277:23]
  wire [126:0] _lost_T = 127'h1 << dC; // @[src/main/scala/rv32i/Fpu.scala 278:44]
  wire [126:0] _lost_T_2 = _lost_T - 127'h1; // @[src/main/scala/rv32i/Fpu.scala 278:51]
  wire [50:0] _lost_T_4 = smallExt & _lost_T_2[50:0]; // @[src/main/scala/rv32i/Fpu.scala 278:30]
  wire  lost = |_lost_T_4; // @[src/main/scala/rv32i/Fpu.scala 278:66]
  wire [50:0] _smallAl_T = smallExt >> dC; // @[src/main/scala/rv32i/Fpu.scala 279:52]
  wire [50:0] _GEN_408 = {{50'd0}, lost}; // @[src/main/scala/rv32i/Fpu.scala 279:59]
  wire [50:0] _smallAl_T_1 = _smallAl_T | _GEN_408; // @[src/main/scala/rv32i/Fpu.scala 279:59]
  wire [50:0] smallAl = smallAbsent ? 51'h0 : _smallAl_T_1; // @[src/main/scala/rv32i/Fpu.scala 279:23]
  wire [50:0] bigExt = {bigSig,3'h0}; // @[src/main/scala/rv32i/Fpu.scala 280:23]
  wire [50:0] _sum_T_2 = bigExt - smallAl; // @[src/main/scala/rv32i/Fpu.scala 281:49]
  wire [51:0] _sum_T_3 = bigExt + smallAl; // @[src/main/scala/rv32i/Fpu.scala 281:67]
  wire [51:0] sum = bigSign != smallSign ? {{1'd0}, _sum_T_2} : _sum_T_3; // @[src/main/scala/rv32i/Fpu.scala 281:18]
  wire [31:0] _T_59 = {_T_15,31'h0}; // @[src/main/scala/rv32i/Fpu.scala 144:32]
  wire [12:0] _rawE_T_12 = $signed(bigExp) - 13'sh32; // @[src/main/scala/rv32i/Fpu.scala 284:36]
  wire [3:0] _GEN_331 = sum == 52'h0 ? 4'h9 : 4'h6; // @[src/main/scala/rv32i/Fpu.scala 282:23 174:91 285:15]
  wire [55:0] _GEN_332 = sum == 52'h0 ? _GEN_322 : {{4'd0}, sum}; // @[src/main/scala/rv32i/Fpu.scala 282:23 284:13]
  wire [3:0] _GEN_337 = state == 4'h3 ? _GEN_331 : _GEN_328; // @[src/main/scala/rv32i/Fpu.scala 263:24]
  wire [55:0] _GEN_338 = state == 4'h3 ? _GEN_332 : _GEN_322; // @[src/main/scala/rv32i/Fpu.scala 263:24]
  wire [30:0] _GEN_409 = {{7'd0}, divisor}; // @[src/main/scala/rv32i/Fpu.scala 291:18]
  wire  ge = rem >= _GEN_409; // @[src/main/scala/rv32i/Fpu.scala 291:18]
  wire [30:0] _r1_T_1 = rem - _GEN_409; // @[src/main/scala/rv32i/Fpu.scala 292:26]
  wire [30:0] r1 = ge ? _r1_T_1 : rem; // @[src/main/scala/rv32i/Fpu.scala 292:17]
  wire [26:0] q = {quo[25:0],ge}; // @[src/main/scala/rv32i/Fpu.scala 293:17]
  wire [31:0] _rem_T = {r1, 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 295:17]
  wire  _T_61 = count == 5'h1a; // @[src/main/scala/rv32i/Fpu.scala 297:16]
  wire [55:0] _GEN_341 = count == 5'h1a ? {{29'd0}, q} : _GEN_338; // @[src/main/scala/rv32i/Fpu.scala 297:{26,32}]
  wire  _GEN_342 = count == 5'h1a ? r1 != 31'h0 : _GEN_300; // @[src/main/scala/rv32i/Fpu.scala 297:{26,45}]
  wire [3:0] _GEN_343 = count == 5'h1a ? 4'h6 : _GEN_337; // @[src/main/scala/rv32i/Fpu.scala 297:{26,66}]
  wire [31:0] _GEN_345 = state == 4'h4 ? _rem_T : {{1'd0}, _GEN_316}; // @[src/main/scala/rv32i/Fpu.scala 290:24 295:11]
  wire [55:0] _GEN_347 = state == 4'h4 ? _GEN_341 : _GEN_338; // @[src/main/scala/rv32i/Fpu.scala 290:24]
  wire  _GEN_348 = state == 4'h4 ? _GEN_342 : _GEN_300; // @[src/main/scala/rv32i/Fpu.scala 290:24]
  wire [3:0] _GEN_349 = state == 4'h4 ? _GEN_343 : _GEN_337; // @[src/main/scala/rv32i/Fpu.scala 290:24]
  wire [30:0] remN = {rem[28:0],radicand[53:52]}; // @[src/main/scala/rv32i/Fpu.scala 302:19]
  wire [28:0] t = {quo,2'h1}; // @[src/main/scala/rv32i/Fpu.scala 303:19]
  wire [30:0] _GEN_411 = {{2'd0}, t}; // @[src/main/scala/rv32i/Fpu.scala 304:21]
  wire  ge_1 = remN >= _GEN_411; // @[src/main/scala/rv32i/Fpu.scala 304:21]
  wire [30:0] _remNext_T_1 = remN - _GEN_411; // @[src/main/scala/rv32i/Fpu.scala 305:32]
  wire [30:0] remNext = ge_1 ? _remNext_T_1 : remN; // @[src/main/scala/rv32i/Fpu.scala 305:22]
  wire [26:0] q_1 = {quo[25:0],ge_1}; // @[src/main/scala/rv32i/Fpu.scala 306:19]
  wire [55:0] _radicand_T_1 = {radicand, 2'h0}; // @[src/main/scala/rv32i/Fpu.scala 309:26]
  wire [3:0] _GEN_352 = _T_61 ? 4'h6 : _GEN_349; // @[src/main/scala/rv32i/Fpu.scala 311:{26,71}]
  wire [31:0] _GEN_353 = state == 4'h5 ? {{1'd0}, remNext} : _GEN_345; // @[src/main/scala/rv32i/Fpu.scala 301:25 307:14]
  wire [55:0] _GEN_355 = state == 4'h5 ? _radicand_T_1 : {{2'd0}, _GEN_321}; // @[src/main/scala/rv32i/Fpu.scala 301:25 309:14]
  wire [3:0] _GEN_359 = state == 4'h5 ? _GEN_352 : _GEN_349; // @[src/main/scala/rv32i/Fpu.scala 301:25]
  wire [31:0] _GEN_413 = {{16'd0}, raw[31:16]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_4 = _GEN_413 & 32'hffff; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_6 = {raw[15:0], 16'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_8 = _lz_T_6 & 32'hffff0000; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_9 = _lz_T_4 | _lz_T_8; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _GEN_414 = {{8'd0}, _lz_T_9[31:8]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_14 = _GEN_414 & 32'hff00ff; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_16 = {_lz_T_9[23:0], 8'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_18 = _lz_T_16 & 32'hff00ff00; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_19 = _lz_T_14 | _lz_T_18; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _GEN_415 = {{4'd0}, _lz_T_19[31:4]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_24 = _GEN_415 & 32'hf0f0f0f; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_26 = {_lz_T_19[27:0], 4'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_28 = _lz_T_26 & 32'hf0f0f0f0; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_29 = _lz_T_24 | _lz_T_28; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _GEN_416 = {{2'd0}, _lz_T_29[31:2]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_34 = _GEN_416 & 32'h33333333; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_36 = {_lz_T_29[29:0], 2'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_38 = _lz_T_36 & 32'hcccccccc; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_39 = _lz_T_34 | _lz_T_38; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _GEN_417 = {{1'd0}, _lz_T_39[31:1]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_44 = _GEN_417 & 32'h55555555; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_46 = {_lz_T_39[30:0], 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_48 = _lz_T_46 & 32'haaaaaaaa; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [31:0] _lz_T_49 = _lz_T_44 | _lz_T_48; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _GEN_418 = {{8'd0}, raw[47:40]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_55 = _GEN_418 & 16'hff; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_57 = {raw[39:32], 8'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_59 = _lz_T_57 & 16'hff00; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_60 = _lz_T_55 | _lz_T_59; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _GEN_419 = {{4'd0}, _lz_T_60[15:4]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_65 = _GEN_419 & 16'hf0f; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_67 = {_lz_T_60[11:0], 4'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_69 = _lz_T_67 & 16'hf0f0; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_70 = _lz_T_65 | _lz_T_69; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _GEN_420 = {{2'd0}, _lz_T_70[15:2]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_75 = _GEN_420 & 16'h3333; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_77 = {_lz_T_70[13:0], 2'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_79 = _lz_T_77 & 16'hcccc; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_80 = _lz_T_75 | _lz_T_79; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _GEN_421 = {{1'd0}, _lz_T_80[15:1]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_85 = _GEN_421 & 16'h5555; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_87 = {_lz_T_80[14:0], 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_89 = _lz_T_87 & 16'haaaa; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [15:0] _lz_T_90 = _lz_T_85 | _lz_T_89; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _GEN_422 = {{4'd0}, raw[55:52]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_95 = _GEN_422 & 8'hf; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_97 = {raw[51:48], 4'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_99 = _lz_T_97 & 8'hf0; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_100 = _lz_T_95 | _lz_T_99; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _GEN_423 = {{2'd0}, _lz_T_100[7:2]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_105 = _GEN_423 & 8'h33; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_107 = {_lz_T_100[5:0], 2'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_109 = _lz_T_107 & 8'hcc; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_110 = _lz_T_105 | _lz_T_109; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _GEN_424 = {{1'd0}, _lz_T_110[7:1]}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_115 = _GEN_424 & 8'h55; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_117 = {_lz_T_110[6:0], 1'h0}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_119 = _lz_T_117 & 8'haa; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [7:0] _lz_T_120 = _lz_T_115 | _lz_T_119; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [55:0] _lz_T_122 = {_lz_T_49,_lz_T_90,_lz_T_120}; // @[src/main/scala/rv32i/Fpu.scala 316:37]
  wire [5:0] _lz_T_179 = _lz_T_122[54] ? 6'h36 : 6'h37; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_180 = _lz_T_122[53] ? 6'h35 : _lz_T_179; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_181 = _lz_T_122[52] ? 6'h34 : _lz_T_180; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_182 = _lz_T_122[51] ? 6'h33 : _lz_T_181; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_183 = _lz_T_122[50] ? 6'h32 : _lz_T_182; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_184 = _lz_T_122[49] ? 6'h31 : _lz_T_183; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_185 = _lz_T_122[48] ? 6'h30 : _lz_T_184; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_186 = _lz_T_122[47] ? 6'h2f : _lz_T_185; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_187 = _lz_T_122[46] ? 6'h2e : _lz_T_186; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_188 = _lz_T_122[45] ? 6'h2d : _lz_T_187; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_189 = _lz_T_122[44] ? 6'h2c : _lz_T_188; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_190 = _lz_T_122[43] ? 6'h2b : _lz_T_189; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_191 = _lz_T_122[42] ? 6'h2a : _lz_T_190; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_192 = _lz_T_122[41] ? 6'h29 : _lz_T_191; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_193 = _lz_T_122[40] ? 6'h28 : _lz_T_192; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_194 = _lz_T_122[39] ? 6'h27 : _lz_T_193; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_195 = _lz_T_122[38] ? 6'h26 : _lz_T_194; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_196 = _lz_T_122[37] ? 6'h25 : _lz_T_195; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_197 = _lz_T_122[36] ? 6'h24 : _lz_T_196; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_198 = _lz_T_122[35] ? 6'h23 : _lz_T_197; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_199 = _lz_T_122[34] ? 6'h22 : _lz_T_198; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_200 = _lz_T_122[33] ? 6'h21 : _lz_T_199; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_201 = _lz_T_122[32] ? 6'h20 : _lz_T_200; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_202 = _lz_T_122[31] ? 6'h1f : _lz_T_201; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_203 = _lz_T_122[30] ? 6'h1e : _lz_T_202; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_204 = _lz_T_122[29] ? 6'h1d : _lz_T_203; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_205 = _lz_T_122[28] ? 6'h1c : _lz_T_204; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_206 = _lz_T_122[27] ? 6'h1b : _lz_T_205; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_207 = _lz_T_122[26] ? 6'h1a : _lz_T_206; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_208 = _lz_T_122[25] ? 6'h19 : _lz_T_207; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_209 = _lz_T_122[24] ? 6'h18 : _lz_T_208; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_210 = _lz_T_122[23] ? 6'h17 : _lz_T_209; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_211 = _lz_T_122[22] ? 6'h16 : _lz_T_210; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_212 = _lz_T_122[21] ? 6'h15 : _lz_T_211; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_213 = _lz_T_122[20] ? 6'h14 : _lz_T_212; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_214 = _lz_T_122[19] ? 6'h13 : _lz_T_213; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_215 = _lz_T_122[18] ? 6'h12 : _lz_T_214; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_216 = _lz_T_122[17] ? 6'h11 : _lz_T_215; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_217 = _lz_T_122[16] ? 6'h10 : _lz_T_216; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_218 = _lz_T_122[15] ? 6'hf : _lz_T_217; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_219 = _lz_T_122[14] ? 6'he : _lz_T_218; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_220 = _lz_T_122[13] ? 6'hd : _lz_T_219; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_221 = _lz_T_122[12] ? 6'hc : _lz_T_220; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_222 = _lz_T_122[11] ? 6'hb : _lz_T_221; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_223 = _lz_T_122[10] ? 6'ha : _lz_T_222; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_224 = _lz_T_122[9] ? 6'h9 : _lz_T_223; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_225 = _lz_T_122[8] ? 6'h8 : _lz_T_224; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_226 = _lz_T_122[7] ? 6'h7 : _lz_T_225; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_227 = _lz_T_122[6] ? 6'h6 : _lz_T_226; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_228 = _lz_T_122[5] ? 6'h5 : _lz_T_227; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_229 = _lz_T_122[4] ? 6'h4 : _lz_T_228; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_230 = _lz_T_122[3] ? 6'h3 : _lz_T_229; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_231 = _lz_T_122[2] ? 6'h2 : _lz_T_230; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] _lz_T_232 = _lz_T_122[1] ? 6'h1 : _lz_T_231; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [5:0] lz = _lz_T_122[0] ? 6'h0 : _lz_T_232; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [118:0] _GEN_431 = {{63'd0}, raw}; // @[src/main/scala/rv32i/Fpu.scala 317:19]
  wire [118:0] _nSig_T = _GEN_431 << lz; // @[src/main/scala/rv32i/Fpu.scala 317:19]
  wire [12:0] _nExp_T_2 = $signed(rawE) + 13'sh37; // @[src/main/scala/rv32i/Fpu.scala 318:19]
  wire [6:0] _nExp_T_3 = {1'b0,$signed(lz)}; // @[src/main/scala/rv32i/Fpu.scala 318:32]
  wire [12:0] _nExp_T_4 = {{6{_nExp_T_3[6]}},_nExp_T_3}; // @[src/main/scala/rv32i/Fpu.scala 318:40]
  wire [12:0] _nExp_T_7 = $signed(_nExp_T_2) - $signed(_nExp_T_4); // @[src/main/scala/rv32i/Fpu.scala 318:27]
  wire [3:0] _GEN_362 = state == 4'h6 ? 4'h7 : _GEN_359; // @[src/main/scala/rv32i/Fpu.scala 315:25 319:11]
  wire [23:0] keep = nSig[55:32]; // @[src/main/scala/rv32i/Fpu.scala 325:20]
  wire  rb_1 = nSig[31]; // @[src/main/scala/rv32i/Fpu.scala 326:20]
  wire  st = |nSig[30:0] | sticky; // @[src/main/scala/rv32i/Fpu.scala 327:32]
  wire  _k25_T_2 = rb_1 & (st | keep[0]); // @[src/main/scala/rv32i/Fpu.scala 147:20]
  wire  _k25_T_3 = rb_1 | st; // @[src/main/scala/rv32i/Fpu.scala 149:29]
  wire  _k25_T_4 = rSign & (rb_1 | st); // @[src/main/scala/rv32i/Fpu.scala 149:23]
  wire  _k25_T_5 = ~rSign; // @[src/main/scala/rv32i/Fpu.scala 150:18]
  wire  _k25_T_7 = ~rSign & _k25_T_3; // @[src/main/scala/rv32i/Fpu.scala 150:24]
  wire  _k25_T_10 = 3'h1 == rm; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _k25_T_11 = 3'h1 == rm ? 1'h0 : 3'h0 == rm & _k25_T_2; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _k25_T_12 = 3'h2 == rm; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _k25_T_13 = 3'h2 == rm ? _k25_T_4 : _k25_T_11; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _k25_T_14 = 3'h3 == rm; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _k25_T_15 = 3'h3 == rm ? _k25_T_7 : _k25_T_13; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _k25_T_17 = 3'h4 == rm ? rb_1 : _k25_T_15; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire [23:0] _GEN_425 = {{23'd0}, _k25_T_17}; // @[src/main/scala/rv32i/Fpu.scala 328:21]
  wire [24:0] k25 = keep + _GEN_425; // @[src/main/scala/rv32i/Fpu.scala 328:21]
  wire  carry = k25[24]; // @[src/main/scala/rv32i/Fpu.scala 329:20]
  wire [12:0] _eU_T = carry ? $signed(13'sh1) : $signed(13'sh0); // @[src/main/scala/rv32i/Fpu.scala 330:26]
  wire [12:0] eU = $signed(nExp) + $signed(_eU_T); // @[src/main/scala/rv32i/Fpu.scala 330:21]
  wire  tiny = $signed(eU) < -13'sh7e; // @[src/main/scala/rv32i/Fpu.scala 331:19]
  wire  _toInf_T_2 = _k25_T_10 ? 1'h0 : 1'h1; // @[src/main/scala/rv32i/Fpu.scala 333:38]
  wire  _toInf_T_4 = _k25_T_12 ? rSign : _toInf_T_2; // @[src/main/scala/rv32i/Fpu.scala 333:38]
  wire  toInf = _k25_T_14 ? _k25_T_5 : _toInf_T_4; // @[src/main/scala/rv32i/Fpu.scala 333:38]
  wire [30:0] _ovBits_T = toInf ? 31'h7f800000 : 31'h7f7fffff; // @[src/main/scala/rv32i/Fpu.scala 334:32]
  wire [31:0] ovBits = {rSign,_ovBits_T}; // @[src/main/scala/rv32i/Fpu.scala 334:21]
  wire [12:0] biased = $signed(eU) + 13'sh7f; // @[src/main/scala/rv32i/Fpu.scala 336:23]
  wire [12:0] _T_68 = $signed(eU) + 13'sh7f; // @[src/main/scala/rv32i/Fpu.scala 340:36]
  wire [22:0] _T_71 = carry ? 23'h0 : k25[22:0]; // @[src/main/scala/rv32i/Fpu.scala 340:53]
  wire [31:0] _T_72 = {rSign,_T_68[7:0],_T_71}; // @[src/main/scala/rv32i/Fpu.scala 340:21]
  wire [4:0] _T_73 = _k25_T_3 ? 5'h1 : 5'h0; // @[src/main/scala/rv32i/Fpu.scala 340:89]
  wire [12:0] sh = -13'sh7e - $signed(nExp); // @[src/main/scala/rv32i/Fpu.scala 344:34]
  wire [4:0] shC = sh > 13'h1f ? 5'h1f : sh[4:0]; // @[src/main/scala/rv32i/Fpu.scala 345:20]
  wire [87:0] _lostS_T = 88'h1 << shC; // @[src/main/scala/rv32i/Fpu.scala 346:39]
  wire [87:0] _lostS_T_2 = _lostS_T - 88'h1; // @[src/main/scala/rv32i/Fpu.scala 346:47]
  wire [55:0] _lostS_T_4 = nSig & _lostS_T_2[55:0]; // @[src/main/scala/rv32i/Fpu.scala 346:25]
  wire  lostS = |_lostS_T_4; // @[src/main/scala/rv32i/Fpu.scala 346:62]
  wire [55:0] shifted = nSig >> shC; // @[src/main/scala/rv32i/Fpu.scala 347:26]
  wire [23:0] sKeep = shifted[55:32]; // @[src/main/scala/rv32i/Fpu.scala 348:26]
  wire  sRb = shifted[31]; // @[src/main/scala/rv32i/Fpu.scala 349:26]
  wire  sSt = |shifted[30:0] | lostS | sticky; // @[src/main/scala/rv32i/Fpu.scala 350:47]
  wire  _q_T_4 = sRb & (sSt | sKeep[0]); // @[src/main/scala/rv32i/Fpu.scala 147:20]
  wire  _q_T_5 = sRb | sSt; // @[src/main/scala/rv32i/Fpu.scala 149:29]
  wire  _q_T_6 = rSign & (sRb | sSt); // @[src/main/scala/rv32i/Fpu.scala 149:23]
  wire  _q_T_9 = ~rSign & _q_T_5; // @[src/main/scala/rv32i/Fpu.scala 150:24]
  wire  _q_T_13 = 3'h1 == rm ? 1'h0 : 3'h0 == rm & _q_T_4; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _q_T_15 = 3'h2 == rm ? _q_T_6 : _q_T_13; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _q_T_17 = 3'h3 == rm ? _q_T_9 : _q_T_15; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _q_T_19 = 3'h4 == rm ? sRb : _q_T_17; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire [23:0] _GEN_426 = {{23'd0}, _q_T_19}; // @[src/main/scala/rv32i/Fpu.scala 351:25]
  wire [24:0] q_2 = sKeep + _GEN_426; // @[src/main/scala/rv32i/Fpu.scala 351:25]
  wire [30:0] _T_74 = {{6'd0}, q_2}; // @[src/main/scala/rv32i/Fpu.scala 353:30]
  wire [31:0] _T_76 = {rSign,_T_74}; // @[src/main/scala/rv32i/Fpu.scala 353:17]
  wire [4:0] _T_77 = _q_T_5 ? 5'h1 : 5'h0; // @[src/main/scala/rv32i/Fpu.scala 354:12]
  wire [4:0] _T_79 = tiny & _q_T_5 ? 5'h2 : 5'h0; // @[src/main/scala/rv32i/Fpu.scala 354:49]
  wire [4:0] _T_80 = _T_77 | _T_79; // @[src/main/scala/rv32i/Fpu.scala 354:44]
  wire [3:0] _GEN_371 = state == 4'h7 ? 4'h9 : _GEN_362; // @[src/main/scala/rv32i/Fpu.scala 323:26]
  wire [31:0] _T_82 = _isToInt_T ? 32'h7fffffff : 32'hffffffff; // @[src/main/scala/rv32i/Fpu.scala 363:29]
  wire [31:0] _T_83 = _isToInt_T ? 32'h80000000 : 32'h0; // @[src/main/scala/rv32i/Fpu.scala 364:43]
  wire  huge = $signed(A_exp) >= 13'sh21; // @[src/main/scala/rv32i/Fpu.scala 368:22]
  wire  left = $signed(A_exp) >= 13'sh17; // @[src/main/scala/rv32i/Fpu.scala 369:22]
  wire [12:0] _magL_T_3 = $signed(A_exp) - 13'sh17; // @[src/main/scala/rv32i/Fpu.scala 370:42]
  wire [38:0] _GEN_432 = {{15'd0}, A_sig}; // @[src/main/scala/rv32i/Fpu.scala 370:27]
  wire [38:0] _magL_T_5 = _GEN_432 << _magL_T_3[3:0]; // @[src/main/scala/rv32i/Fpu.scala 370:27]
  wire [33:0] magL = _magL_T_5[33:0]; // @[src/main/scala/rv32i/Fpu.scala 370:55]
  wire [12:0] rsh = 13'sh17 - $signed(A_exp); // @[src/main/scala/rv32i/Fpu.scala 371:32]
  wire [4:0] rshC = rsh > 13'h19 ? 5'h19 : rsh[4:0]; // @[src/main/scala/rv32i/Fpu.scala 372:23]
  wire [49:0] _ext_T = {A_sig,26'h0}; // @[src/main/scala/rv32i/Fpu.scala 373:23]
  wire [49:0] ext = _ext_T >> rshC; // @[src/main/scala/rv32i/Fpu.scala 373:42]
  wire [23:0] kept = ext[49:26]; // @[src/main/scala/rv32i/Fpu.scala 374:23]
  wire  rbit = ext[25]; // @[src/main/scala/rv32i/Fpu.scala 375:23]
  wire  stl = |ext[24:0]; // @[src/main/scala/rv32i/Fpu.scala 376:31]
  wire  _magR_T_2 = rbit & (stl | kept[0]); // @[src/main/scala/rv32i/Fpu.scala 147:20]
  wire  _magR_T_3 = rbit | stl; // @[src/main/scala/rv32i/Fpu.scala 149:29]
  wire  _magR_T_4 = A_sign & (rbit | stl); // @[src/main/scala/rv32i/Fpu.scala 149:23]
  wire  _magR_T_7 = ~A_sign & _magR_T_3; // @[src/main/scala/rv32i/Fpu.scala 150:24]
  wire  _magR_T_11 = 3'h1 == rm ? 1'h0 : 3'h0 == rm & _magR_T_2; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _magR_T_13 = 3'h2 == rm ? _magR_T_4 : _magR_T_11; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _magR_T_15 = 3'h3 == rm ? _magR_T_7 : _magR_T_13; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire  _magR_T_17 = 3'h4 == rm ? rbit : _magR_T_15; // @[src/main/scala/rv32i/Fpu.scala 146:88]
  wire [23:0] _GEN_427 = {{23'd0}, _magR_T_17}; // @[src/main/scala/rv32i/Fpu.scala 377:25]
  wire [24:0] magR = kept + _GEN_427; // @[src/main/scala/rv32i/Fpu.scala 377:25]
  wire [33:0] _mag_T_2 = {{9'd0}, magR}; // @[src/main/scala/rv32i/Fpu.scala 378:44]
  wire [33:0] mag_1 = left ? magL : _mag_T_2; // @[src/main/scala/rv32i/Fpu.scala 378:23]
  wire  inexact_2 = ~left & _magR_T_3; // @[src/main/scala/rv32i/Fpu.scala 379:29]
  wire  _nv_T_2 = A_sign ? mag_1 > 34'h80000000 : mag_1 > 34'h7fffffff; // @[src/main/scala/rv32i/Fpu.scala 380:41]
  wire  _nv_T_5 = A_sign ? mag_1 != 34'h0 : mag_1 > 34'hffffffff; // @[src/main/scala/rv32i/Fpu.scala 381:41]
  wire  _nv_T_6 = _isToInt_T ? _nv_T_2 : _nv_T_5; // @[src/main/scala/rv32i/Fpu.scala 380:29]
  wire  nv = huge | _nv_T_6; // @[src/main/scala/rv32i/Fpu.scala 380:23]
  wire [31:0] _sat_T = A_sign ? 32'h80000000 : 32'h7fffffff; // @[src/main/scala/rv32i/Fpu.scala 382:34]
  wire [31:0] _sat_T_1 = A_sign ? 32'h0 : 32'hffffffff; // @[src/main/scala/rv32i/Fpu.scala 382:54]
  wire [31:0] sat = _isToInt_T ? _sat_T : _sat_T_1; // @[src/main/scala/rv32i/Fpu.scala 382:22]
  wire [33:0] _value_T_1 = 34'h0 - mag_1; // @[src/main/scala/rv32i/Fpu.scala 383:39]
  wire [31:0] value = A_sign ? _value_T_1[31:0] : mag_1[31:0]; // @[src/main/scala/rv32i/Fpu.scala 383:24]
  wire [31:0] _T_86 = nv ? sat : value; // @[src/main/scala/rv32i/Fpu.scala 384:19]
  wire [4:0] _T_87 = inexact_2 ? 5'h1 : 5'h0; // @[src/main/scala/rv32i/Fpu.scala 384:65]
  wire [4:0] _T_88 = nv ? 5'h10 : _T_87; // @[src/main/scala/rv32i/Fpu.scala 384:40]
  assign io_req_ready = state == 4'h0; // @[src/main/scala/rv32i/Fpu.scala 117:26]
  assign io_resp_valid = state == 4'h9; // @[src/main/scala/rv32i/Fpu.scala 119:26]
  assign io_resp_bits_bits = resBits; // @[src/main/scala/rv32i/Fpu.scala 391:22]
  assign io_resp_bits_flags = resFlags; // @[src/main/scala/rv32i/Fpu.scala 392:22]
  assign io_busy = state != 4'h0; // @[src/main/scala/rv32i/Fpu.scala 118:26]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/Fpu.scala 109:22]
      state <= 4'h0; // @[src/main/scala/rv32i/Fpu.scala 109:22]
    end else if (io_kill) begin // @[src/main/scala/rv32i/Fpu.scala 389:17]
      state <= 4'h0; // @[src/main/scala/rv32i/Fpu.scala 389:25]
    end else if (_io_resp_valid_T) begin // @[src/main/scala/rv32i/Fpu.scala 388:25]
      state <= 4'h0; // @[src/main/scala/rv32i/Fpu.scala 388:33]
    end else if (state == 4'h8) begin // @[src/main/scala/rv32i/Fpu.scala 359:26]
      state <= 4'h9;
    end else begin
      state <= _GEN_371;
    end
    if (_T) begin // @[src/main/scala/rv32i/Fpu.scala 121:21]
      op <= io_req_bits_op; // @[src/main/scala/rv32i/Fpu.scala 122:8]
    end
    if (_T) begin // @[src/main/scala/rv32i/Fpu.scala 121:21]
      rm <= io_req_bits_rm; // @[src/main/scala/rv32i/Fpu.scala 122:30]
    end
    if (_T) begin // @[src/main/scala/rv32i/Fpu.scala 121:21]
      ra <= io_req_bits_a; // @[src/main/scala/rv32i/Fpu.scala 123:8]
    end
    if (_T) begin // @[src/main/scala/rv32i/Fpu.scala 121:21]
      rb <= io_req_bits_b; // @[src/main/scala/rv32i/Fpu.scala 123:29]
    end
    if (_T) begin // @[src/main/scala/rv32i/Fpu.scala 121:21]
      rc <= io_req_bits_c; // @[src/main/scala/rv32i/Fpu.scala 123:50]
    end
    if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (isAddSub) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        if (!(A_nan | B_nan)) begin // @[src/main/scala/rv32i/Fpu.scala 182:28]
          if (!(A_inf & B_inf)) begin // @[src/main/scala/rv32i/Fpu.scala 183:35]
            xSign <= _GEN_31;
          end
        end
      end else if (isMul | isFma) begin // @[src/main/scala/rv32i/Fpu.scala 192:32]
        if (!(infTimesZero)) begin // @[src/main/scala/rv32i/Fpu.scala 196:26]
          xSign <= _GEN_113;
        end
      end
    end
    if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (isAddSub) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        if (!(A_nan | B_nan)) begin // @[src/main/scala/rv32i/Fpu.scala 182:28]
          if (!(A_inf & B_inf)) begin // @[src/main/scala/rv32i/Fpu.scala 183:35]
            xZero <= _GEN_32;
          end
        end
      end else if (isMul | isFma) begin // @[src/main/scala/rv32i/Fpu.scala 192:32]
        if (!(infTimesZero)) begin // @[src/main/scala/rv32i/Fpu.scala 196:26]
          xZero <= _GEN_114;
        end
      end
    end
    if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (isAddSub) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        if (!(A_nan | B_nan)) begin // @[src/main/scala/rv32i/Fpu.scala 182:28]
          if (!(A_inf & B_inf)) begin // @[src/main/scala/rv32i/Fpu.scala 183:35]
            xSig <= _GEN_33;
          end
        end
      end
    end
    if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (isAddSub) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        if (!(A_nan | B_nan)) begin // @[src/main/scala/rv32i/Fpu.scala 182:28]
          if (!(A_inf & B_inf)) begin // @[src/main/scala/rv32i/Fpu.scala 183:35]
            xExp <= _GEN_34;
          end
        end
      end else if (isMul | isFma) begin // @[src/main/scala/rv32i/Fpu.scala 192:32]
        if (!(infTimesZero)) begin // @[src/main/scala/rv32i/Fpu.scala 196:26]
          xExp <= _GEN_115;
        end
      end
    end
    if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (isAddSub) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        if (!(A_nan | B_nan)) begin // @[src/main/scala/rv32i/Fpu.scala 182:28]
          if (!(A_inf & B_inf)) begin // @[src/main/scala/rv32i/Fpu.scala 183:35]
            ySign <= _GEN_35;
          end
        end
      end else if (isMul | isFma) begin // @[src/main/scala/rv32i/Fpu.scala 192:32]
        if (!(infTimesZero)) begin // @[src/main/scala/rv32i/Fpu.scala 196:26]
          ySign <= _GEN_116;
        end
      end
    end
    if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (isAddSub) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        if (!(A_nan | B_nan)) begin // @[src/main/scala/rv32i/Fpu.scala 182:28]
          if (!(A_inf & B_inf)) begin // @[src/main/scala/rv32i/Fpu.scala 183:35]
            yZero <= _GEN_36;
          end
        end
      end else if (isMul | isFma) begin // @[src/main/scala/rv32i/Fpu.scala 192:32]
        if (!(infTimesZero)) begin // @[src/main/scala/rv32i/Fpu.scala 196:26]
          yZero <= _GEN_117;
        end
      end
    end
    if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (isAddSub) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        if (!(A_nan | B_nan)) begin // @[src/main/scala/rv32i/Fpu.scala 182:28]
          if (!(A_inf & B_inf)) begin // @[src/main/scala/rv32i/Fpu.scala 183:35]
            ySig <= _GEN_37;
          end
        end
      end else if (isMul | isFma) begin // @[src/main/scala/rv32i/Fpu.scala 192:32]
        if (!(infTimesZero)) begin // @[src/main/scala/rv32i/Fpu.scala 196:26]
          ySig <= _GEN_118;
        end
      end
    end
    if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (isAddSub) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        if (!(A_nan | B_nan)) begin // @[src/main/scala/rv32i/Fpu.scala 182:28]
          if (!(A_inf & B_inf)) begin // @[src/main/scala/rv32i/Fpu.scala 183:35]
            yExp <= _GEN_38;
          end
        end
      end else if (isMul | isFma) begin // @[src/main/scala/rv32i/Fpu.scala 192:32]
        if (!(infTimesZero)) begin // @[src/main/scala/rv32i/Fpu.scala 196:26]
          yExp <= _GEN_119;
        end
      end
    end
    if (state == 4'h2) begin // @[src/main/scala/rv32i/Fpu.scala 254:24]
      acc <= _acc_T_3; // @[src/main/scala/rv32i/Fpu.scala 255:12]
    end else if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (!(isAddSub)) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        if (isMul | isFma) begin // @[src/main/scala/rv32i/Fpu.scala 192:32]
          acc <= _GEN_123;
        end
      end
    end
    mcand <= _GEN_325[47:0];
    if (state == 4'h2) begin // @[src/main/scala/rv32i/Fpu.scala 254:24]
      mplier <= {{1'd0}, mplier[23:1]}; // @[src/main/scala/rv32i/Fpu.scala 257:12]
    end else if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (!(isAddSub)) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        if (isMul | isFma) begin // @[src/main/scala/rv32i/Fpu.scala 192:32]
          mplier <= _GEN_125;
        end
      end
    end
    if (state == 4'h5) begin // @[src/main/scala/rv32i/Fpu.scala 301:25]
      count <= _count_T_1; // @[src/main/scala/rv32i/Fpu.scala 310:14]
    end else if (state == 4'h4) begin // @[src/main/scala/rv32i/Fpu.scala 290:24]
      count <= _count_T_1; // @[src/main/scala/rv32i/Fpu.scala 296:11]
    end else if (state == 4'h2) begin // @[src/main/scala/rv32i/Fpu.scala 254:24]
      count <= _count_T_1; // @[src/main/scala/rv32i/Fpu.scala 258:12]
    end else if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      count <= _GEN_292;
    end
    rem <= _GEN_353[30:0];
    if (state == 4'h5) begin // @[src/main/scala/rv32i/Fpu.scala 301:25]
      quo <= q_1; // @[src/main/scala/rv32i/Fpu.scala 308:14]
    end else if (state == 4'h4) begin // @[src/main/scala/rv32i/Fpu.scala 290:24]
      quo <= q; // @[src/main/scala/rv32i/Fpu.scala 294:11]
    end else if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (!(isAddSub)) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        quo <= _GEN_273;
      end
    end
    if (state == 4'h1) begin // @[src/main/scala/rv32i/Fpu.scala 178:27]
      if (!(isAddSub)) begin // @[src/main/scala/rv32i/Fpu.scala 180:20]
        if (!(isMul | isFma)) begin // @[src/main/scala/rv32i/Fpu.scala 192:32]
          if (isDiv) begin // @[src/main/scala/rv32i/Fpu.scala 213:23]
            divisor <= _GEN_183;
          end
        end
      end
    end
    radicand <= _GEN_355[53:0];
    if (state == 4'h5) begin // @[src/main/scala/rv32i/Fpu.scala 301:25]
      if (_T_61) begin // @[src/main/scala/rv32i/Fpu.scala 311:26]
        raw <= {{29'd0}, q_1}; // @[src/main/scala/rv32i/Fpu.scala 311:32]
      end else begin
        raw <= _GEN_347;
      end
    end else begin
      raw <= _GEN_347;
    end
    if (state == 4'h3) begin // @[src/main/scala/rv32i/Fpu.scala 263:24]
      if (sum == 52'h0) begin // @[src/main/scala/rv32i/Fpu.scala 282:23]
        rawE <= _GEN_320;
      end else begin
        rawE <= _rawE_T_12; // @[src/main/scala/rv32i/Fpu.scala 284:26]
      end
    end else begin
      rawE <= _GEN_320;
    end
    if (state == 4'h5) begin // @[src/main/scala/rv32i/Fpu.scala 301:25]
      if (_T_61) begin // @[src/main/scala/rv32i/Fpu.scala 311:26]
        sticky <= remNext != 31'h0; // @[src/main/scala/rv32i/Fpu.scala 311:45]
      end else begin
        sticky <= _GEN_348;
      end
    end else begin
      sticky <= _GEN_348;
    end
    if (state == 4'h3) begin // @[src/main/scala/rv32i/Fpu.scala 263:24]
      if (sum == 52'h0) begin // @[src/main/scala/rv32i/Fpu.scala 282:23]
        rSign <= _GEN_319;
      end else if (xBig) begin // @[src/main/scala/rv32i/Fpu.scala 270:23]
        rSign <= xSign;
      end else begin
        rSign <= ySign;
      end
    end else begin
      rSign <= _GEN_319;
    end
    if (state == 4'h6) begin // @[src/main/scala/rv32i/Fpu.scala 315:25]
      nSig <= _nSig_T[55:0]; // @[src/main/scala/rv32i/Fpu.scala 317:11]
    end
    if (state == 4'h6) begin // @[src/main/scala/rv32i/Fpu.scala 315:25]
      nExp <= _nExp_T_7; // @[src/main/scala/rv32i/Fpu.scala 318:11]
    end
    if (state == 4'h8) begin // @[src/main/scala/rv32i/Fpu.scala 359:26]
      if (A_nan) begin // @[src/main/scala/rv32i/Fpu.scala 363:17]
        resBits <= _T_82; // @[src/main/scala/rv32i/Fpu.scala 174:57]
      end else if (A_inf) begin // @[src/main/scala/rv32i/Fpu.scala 364:24]
        if (A_sign) begin // @[src/main/scala/rv32i/Fpu.scala 364:36]
          resBits <= _T_83;
        end else begin
          resBits <= _T_82;
        end
      end else if (A_zero) begin // @[src/main/scala/rv32i/Fpu.scala 365:25]
        resBits <= 32'h0; // @[src/main/scala/rv32i/Fpu.scala 174:57]
      end else begin
        resBits <= _T_86; // @[src/main/scala/rv32i/Fpu.scala 174:57]
      end
    end else if (state == 4'h7) begin // @[src/main/scala/rv32i/Fpu.scala 323:26]
      if ($signed(nExp) >= -13'sh7e) begin // @[src/main/scala/rv32i/Fpu.scala 335:27]
        if ($signed(biased) >= 13'shff) begin // @[src/main/scala/rv32i/Fpu.scala 338:30]
          resBits <= ovBits; // @[src/main/scala/rv32i/Fpu.scala 174:57]
        end else begin
          resBits <= _T_72; // @[src/main/scala/rv32i/Fpu.scala 174:57]
        end
      end else begin
        resBits <= _T_76; // @[src/main/scala/rv32i/Fpu.scala 174:57]
      end
    end else if (state == 4'h3) begin // @[src/main/scala/rv32i/Fpu.scala 263:24]
      if (sum == 52'h0) begin // @[src/main/scala/rv32i/Fpu.scala 282:23]
        resBits <= _T_59; // @[src/main/scala/rv32i/Fpu.scala 174:57]
      end else begin
        resBits <= _GEN_301;
      end
    end else begin
      resBits <= _GEN_301;
    end
    if (state == 4'h8) begin // @[src/main/scala/rv32i/Fpu.scala 359:26]
      if (A_nan) begin // @[src/main/scala/rv32i/Fpu.scala 363:17]
        resFlags <= 5'h10; // @[src/main/scala/rv32i/Fpu.scala 174:75]
      end else if (A_inf) begin // @[src/main/scala/rv32i/Fpu.scala 364:24]
        resFlags <= 5'h10; // @[src/main/scala/rv32i/Fpu.scala 174:75]
      end else if (A_zero) begin // @[src/main/scala/rv32i/Fpu.scala 365:25]
        resFlags <= 5'h0; // @[src/main/scala/rv32i/Fpu.scala 174:75]
      end else begin
        resFlags <= _T_88; // @[src/main/scala/rv32i/Fpu.scala 174:75]
      end
    end else if (state == 4'h7) begin // @[src/main/scala/rv32i/Fpu.scala 323:26]
      if ($signed(nExp) >= -13'sh7e) begin // @[src/main/scala/rv32i/Fpu.scala 335:27]
        if ($signed(biased) >= 13'shff) begin // @[src/main/scala/rv32i/Fpu.scala 338:30]
          resFlags <= 5'h5; // @[src/main/scala/rv32i/Fpu.scala 174:75]
        end else begin
          resFlags <= _T_73; // @[src/main/scala/rv32i/Fpu.scala 174:75]
        end
      end else begin
        resFlags <= _T_80; // @[src/main/scala/rv32i/Fpu.scala 174:75]
      end
    end else if (state == 4'h3) begin // @[src/main/scala/rv32i/Fpu.scala 263:24]
      if (sum == 52'h0) begin // @[src/main/scala/rv32i/Fpu.scala 282:23]
        resFlags <= 5'h0; // @[src/main/scala/rv32i/Fpu.scala 174:75]
      end else begin
        resFlags <= _GEN_302;
      end
    end else begin
      resFlags <= _GEN_302;
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  state = _RAND_0[3:0];
  _RAND_1 = {1{`RANDOM}};
  op = _RAND_1[3:0];
  _RAND_2 = {1{`RANDOM}};
  rm = _RAND_2[2:0];
  _RAND_3 = {1{`RANDOM}};
  ra = _RAND_3[31:0];
  _RAND_4 = {1{`RANDOM}};
  rb = _RAND_4[31:0];
  _RAND_5 = {1{`RANDOM}};
  rc = _RAND_5[31:0];
  _RAND_6 = {1{`RANDOM}};
  xSign = _RAND_6[0:0];
  _RAND_7 = {1{`RANDOM}};
  xZero = _RAND_7[0:0];
  _RAND_8 = {2{`RANDOM}};
  xSig = _RAND_8[47:0];
  _RAND_9 = {1{`RANDOM}};
  xExp = _RAND_9[12:0];
  _RAND_10 = {1{`RANDOM}};
  ySign = _RAND_10[0:0];
  _RAND_11 = {1{`RANDOM}};
  yZero = _RAND_11[0:0];
  _RAND_12 = {2{`RANDOM}};
  ySig = _RAND_12[47:0];
  _RAND_13 = {1{`RANDOM}};
  yExp = _RAND_13[12:0];
  _RAND_14 = {2{`RANDOM}};
  acc = _RAND_14[47:0];
  _RAND_15 = {2{`RANDOM}};
  mcand = _RAND_15[47:0];
  _RAND_16 = {1{`RANDOM}};
  mplier = _RAND_16[23:0];
  _RAND_17 = {1{`RANDOM}};
  count = _RAND_17[4:0];
  _RAND_18 = {1{`RANDOM}};
  rem = _RAND_18[30:0];
  _RAND_19 = {1{`RANDOM}};
  quo = _RAND_19[26:0];
  _RAND_20 = {1{`RANDOM}};
  divisor = _RAND_20[23:0];
  _RAND_21 = {2{`RANDOM}};
  radicand = _RAND_21[53:0];
  _RAND_22 = {2{`RANDOM}};
  raw = _RAND_22[55:0];
  _RAND_23 = {1{`RANDOM}};
  rawE = _RAND_23[12:0];
  _RAND_24 = {1{`RANDOM}};
  sticky = _RAND_24[0:0];
  _RAND_25 = {1{`RANDOM}};
  rSign = _RAND_25[0:0];
  _RAND_26 = {2{`RANDOM}};
  nSig = _RAND_26[55:0];
  _RAND_27 = {1{`RANDOM}};
  nExp = _RAND_27[12:0];
  _RAND_28 = {1{`RANDOM}};
  resBits = _RAND_28[31:0];
  _RAND_29 = {1{`RANDOM}};
  resFlags = _RAND_29[4:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module FpMisc(
  input  [2:0]  io_op, // @[src/main/scala/rv32i/FpMisc.scala 23:14]
  input  [2:0]  io_funct3, // @[src/main/scala/rv32i/FpMisc.scala 23:14]
  input  [31:0] io_a, // @[src/main/scala/rv32i/FpMisc.scala 23:14]
  input  [31:0] io_b, // @[src/main/scala/rv32i/FpMisc.scala 23:14]
  output [31:0] io_result, // @[src/main/scala/rv32i/FpMisc.scala 23:14]
  output [4:0]  io_flags // @[src/main/scala/rv32i/FpMisc.scala 23:14]
);
  wire [7:0] A_ef = io_a[30:23]; // @[src/main/scala/rv32i/Fpu.scala 65:15]
  wire [22:0] A_f = io_a[22:0]; // @[src/main/scala/rv32i/Fpu.scala 66:15]
  wire  _A_w_zero_T = A_ef == 8'h0; // @[src/main/scala/rv32i/Fpu.scala 68:18]
  wire  _A_w_zero_T_1 = A_f == 23'h0; // @[src/main/scala/rv32i/Fpu.scala 68:31]
  wire  A_zero = A_ef == 8'h0 & A_f == 23'h0; // @[src/main/scala/rv32i/Fpu.scala 68:26]
  wire  _A_w_inf_T = &A_ef; // @[src/main/scala/rv32i/Fpu.scala 69:18]
  wire  A_inf = &A_ef & _A_w_zero_T_1; // @[src/main/scala/rv32i/Fpu.scala 69:23]
  wire  A_nan = _A_w_inf_T & A_f != 23'h0; // @[src/main/scala/rv32i/Fpu.scala 70:23]
  wire  A_snan = A_nan & ~A_f[22]; // @[src/main/scala/rv32i/Fpu.scala 71:21]
  wire [7:0] B_ef = io_b[30:23]; // @[src/main/scala/rv32i/Fpu.scala 65:15]
  wire [22:0] B_f = io_b[22:0]; // @[src/main/scala/rv32i/Fpu.scala 66:15]
  wire  B_zero = B_ef == 8'h0 & B_f == 23'h0; // @[src/main/scala/rv32i/Fpu.scala 68:26]
  wire  B_nan = &B_ef & B_f != 23'h0; // @[src/main/scala/rv32i/Fpu.scala 70:23]
  wire  B_snan = B_nan & ~B_f[22]; // @[src/main/scala/rv32i/Fpu.scala 71:21]
  wire  sa = io_a[31]; // @[src/main/scala/rv32i/FpMisc.scala 34:16]
  wire  sb = io_b[31]; // @[src/main/scala/rv32i/FpMisc.scala 34:35]
  wire [30:0] magA = io_a[30:0]; // @[src/main/scala/rv32i/FpMisc.scala 35:18]
  wire [30:0] magB = io_b[30:0]; // @[src/main/scala/rv32i/FpMisc.scala 35:42]
  wire  bothZero = A_zero & B_zero; // @[src/main/scala/rv32i/FpMisc.scala 36:25]
  wire  anyNaN = A_nan | B_nan; // @[src/main/scala/rv32i/FpMisc.scala 37:24]
  wire  anySNaN = A_snan | B_snan; // @[src/main/scala/rv32i/FpMisc.scala 38:25]
  wire  _ltOrdered_T_3 = sa ? magA > magB : magA < magB; // @[src/main/scala/rv32i/FpMisc.scala 41:41]
  wire  ltOrdered = sa != sb ? sa : _ltOrdered_T_3; // @[src/main/scala/rv32i/FpMisc.scala 41:22]
  wire  eqBits = io_a == io_b; // @[src/main/scala/rv32i/FpMisc.scala 42:24]
  wire  _s_T_2 = 3'h0 == io_funct3; // @[src/main/scala/rv32i/FpMisc.scala 48:39]
  wire  _s_T_4 = 3'h1 == io_funct3; // @[src/main/scala/rv32i/FpMisc.scala 48:39]
  wire  _s_T_5 = 3'h1 == io_funct3 ? ~sb : sb; // @[src/main/scala/rv32i/FpMisc.scala 48:39]
  wire  _s_T_6 = 3'h2 == io_funct3; // @[src/main/scala/rv32i/FpMisc.scala 48:39]
  wire  s = 3'h2 == io_funct3 ? sa ^ sb : _s_T_5; // @[src/main/scala/rv32i/FpMisc.scala 48:39]
  wire [31:0] _io_result_T = {s,magA}; // @[src/main/scala/rv32i/FpMisc.scala 49:23]
  wire  isMax = io_funct3[0]; // @[src/main/scala/rv32i/FpMisc.scala 52:28]
  wire  _pickA_T_1 = isMax ? ~ltOrdered : ltOrdered; // @[src/main/scala/rv32i/FpMisc.scala 53:22]
  wire  pickA = _pickA_T_1 | eqBits; // @[src/main/scala/rv32i/FpMisc.scala 53:53]
  wire [31:0] _io_result_T_2 = pickA ? io_a : io_b; // @[src/main/scala/rv32i/FpMisc.scala 54:92]
  wire [31:0] _io_result_T_3 = B_nan ? io_a : _io_result_T_2; // @[src/main/scala/rv32i/FpMisc.scala 54:75]
  wire [31:0] _io_result_T_4 = A_nan ? io_b : _io_result_T_3; // @[src/main/scala/rv32i/FpMisc.scala 54:58]
  wire [31:0] _io_result_T_5 = A_nan & B_nan ? 32'h7fc00000 : _io_result_T_4; // @[src/main/scala/rv32i/FpMisc.scala 54:23]
  wire  _eq_T = ~anyNaN; // @[src/main/scala/rv32i/FpMisc.scala 58:16]
  wire  eq = ~anyNaN & (eqBits | bothZero); // @[src/main/scala/rv32i/FpMisc.scala 58:24]
  wire  lt = _eq_T & ~bothZero & ltOrdered; // @[src/main/scala/rv32i/FpMisc.scala 59:37]
  wire  _io_result_T_10 = _s_T_4 ? lt : _s_T_6 & eq; // @[src/main/scala/rv32i/FpMisc.scala 60:45]
  wire  _io_result_T_12 = _s_T_2 ? lt | eq : _io_result_T_10; // @[src/main/scala/rv32i/FpMisc.scala 60:45]
  wire  _nv_T_1 = io_funct3 == 3'h2 ? anySNaN : anyNaN; // @[src/main/scala/rv32i/FpMisc.scala 61:16]
  wire  _sub_T_2 = ~A_zero; // @[src/main/scala/rv32i/FpMisc.scala 64:41]
  wire  sub = _A_w_zero_T & ~A_zero; // @[src/main/scala/rv32i/FpMisc.scala 64:38]
  wire  normal = _sub_T_2 & ~sub & ~A_inf & ~A_nan; // @[src/main/scala/rv32i/FpMisc.scala 65:46]
  wire  _io_result_T_14 = A_nan & ~A_snan; // @[src/main/scala/rv32i/FpMisc.scala 66:30]
  wire  _io_result_T_16 = A_inf & ~sa; // @[src/main/scala/rv32i/FpMisc.scala 66:56]
  wire  _io_result_T_18 = normal & ~sa; // @[src/main/scala/rv32i/FpMisc.scala 66:71]
  wire  _io_result_T_20 = sub & ~sa; // @[src/main/scala/rv32i/FpMisc.scala 66:83]
  wire  _io_result_T_22 = A_zero & ~sa; // @[src/main/scala/rv32i/FpMisc.scala 66:98]
  wire  _io_result_T_23 = A_zero & sa; // @[src/main/scala/rv32i/FpMisc.scala 67:31]
  wire  _io_result_T_24 = sub & sa; // @[src/main/scala/rv32i/FpMisc.scala 67:42]
  wire  _io_result_T_25 = normal & sa; // @[src/main/scala/rv32i/FpMisc.scala 67:56]
  wire  _io_result_T_26 = A_inf & sa; // @[src/main/scala/rv32i/FpMisc.scala 67:69]
  wire [9:0] _io_result_T_27 = {_io_result_T_14,A_snan,_io_result_T_16,_io_result_T_18,_io_result_T_20,_io_result_T_22,
    _io_result_T_23,_io_result_T_24,_io_result_T_25,_io_result_T_26}; // @[src/main/scala/rv32i/FpMisc.scala 66:23]
  wire [9:0] _GEN_0 = 3'h3 == io_op ? _io_result_T_27 : 10'h0; // @[src/main/scala/rv32i/FpMisc.scala 45:13 46:17 66:17]
  wire [9:0] _GEN_1 = 3'h2 == io_op ? {{9'd0}, _io_result_T_12} : _GEN_0; // @[src/main/scala/rv32i/FpMisc.scala 46:17 60:17]
  wire  _GEN_2 = 3'h2 == io_op & _nv_T_1; // @[src/main/scala/rv32i/FpMisc.scala 46:17 61:10 44:23]
  wire [31:0] _GEN_3 = 3'h1 == io_op ? _io_result_T_5 : {{22'd0}, _GEN_1}; // @[src/main/scala/rv32i/FpMisc.scala 46:17 54:17]
  wire  _GEN_4 = 3'h1 == io_op ? anySNaN : _GEN_2; // @[src/main/scala/rv32i/FpMisc.scala 46:17 55:10]
  wire  nv = 3'h0 == io_op ? 1'h0 : _GEN_4; // @[src/main/scala/rv32i/FpMisc.scala 46:17 44:23]
  assign io_result = 3'h0 == io_op ? _io_result_T : _GEN_3; // @[src/main/scala/rv32i/FpMisc.scala 46:17 49:17]
  assign io_flags = nv ? 5'h10 : 5'h0; // @[src/main/scala/rv32i/FpMisc.scala 70:18]
endmodule
module Core(
  input         clock,
  input         reset,
  output [31:0] io_imem_addr, // @[src/main/scala/rv32i/Core.scala 50:14]
  input  [31:0] io_imem_data, // @[src/main/scala/rv32i/Core.scala 50:14]
  input         io_imem_ready, // @[src/main/scala/rv32i/Core.scala 50:14]
  output [31:0] io_imem_nextAddr, // @[src/main/scala/rv32i/Core.scala 50:14]
  output [31:0] io_dmem_nextAddr, // @[src/main/scala/rv32i/Core.scala 50:14]
  input         io_dmem_ready, // @[src/main/scala/rv32i/Core.scala 50:14]
  output [31:0] io_dmem_addr, // @[src/main/scala/rv32i/Core.scala 50:14]
  output        io_dmem_re, // @[src/main/scala/rv32i/Core.scala 50:14]
  output        io_dmem_we, // @[src/main/scala/rv32i/Core.scala 50:14]
  output [31:0] io_dmem_wdata, // @[src/main/scala/rv32i/Core.scala 50:14]
  output [3:0]  io_dmem_wstrb, // @[src/main/scala/rv32i/Core.scala 50:14]
  input  [31:0] io_dmem_rdata, // @[src/main/scala/rv32i/Core.scala 50:14]
  input         io_timerIrq // @[src/main/scala/rv32i/Core.scala 50:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
  reg [31:0] _RAND_9;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
  reg [31:0] _RAND_12;
  reg [31:0] _RAND_13;
  reg [31:0] _RAND_14;
  reg [31:0] _RAND_15;
  reg [31:0] _RAND_16;
  reg [31:0] _RAND_17;
  reg [31:0] _RAND_18;
  reg [31:0] _RAND_19;
  reg [31:0] _RAND_20;
  reg [31:0] _RAND_21;
  reg [31:0] _RAND_22;
  reg [31:0] _RAND_23;
  reg [31:0] _RAND_24;
  reg [31:0] _RAND_25;
  reg [31:0] _RAND_26;
  reg [31:0] _RAND_27;
  reg [31:0] _RAND_28;
  reg [31:0] _RAND_29;
  reg [31:0] _RAND_30;
  reg [31:0] _RAND_31;
  reg [31:0] _RAND_32;
  reg [31:0] _RAND_33;
  reg [31:0] _RAND_34;
  reg [31:0] _RAND_35;
  reg [31:0] _RAND_36;
  reg [31:0] _RAND_37;
  reg [31:0] _RAND_38;
  reg [31:0] _RAND_39;
  reg [31:0] _RAND_40;
  reg [31:0] _RAND_41;
  reg [31:0] _RAND_42;
  reg [31:0] _RAND_43;
  reg [31:0] _RAND_44;
  reg [31:0] _RAND_45;
  reg [31:0] _RAND_46;
  reg [31:0] _RAND_47;
  reg [31:0] _RAND_48;
  reg [31:0] _RAND_49;
  reg [31:0] _RAND_50;
  reg [31:0] _RAND_51;
  reg [31:0] _RAND_52;
  reg [31:0] _RAND_53;
  reg [31:0] _RAND_54;
  reg [31:0] _RAND_55;
  reg [31:0] _RAND_56;
  reg [31:0] _RAND_57;
  reg [31:0] _RAND_58;
  reg [31:0] _RAND_59;
  reg [31:0] _RAND_60;
`endif // RANDOMIZE_REG_INIT
  wire [31:0] dec_io_inst; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire [2:0] dec_io_immSel; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire [1:0] dec_io_aluSrcA; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_aluSrcImm; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire [3:0] dec_io_aluOp; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_branch; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_jal; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_jalr; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_memRead; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_memWrite; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire [1:0] dec_io_memSize; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_memUnsigned; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire [1:0] dec_io_wbSel; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_regWrite; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_csr; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_ecall; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_ebreak; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_mret; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire  dec_io_illegal; // @[src/main/scala/rv32i/Core.scala 59:20]
  wire [31:0] immg_io_inst; // @[src/main/scala/rv32i/Core.scala 60:20]
  wire [2:0] immg_io_sel; // @[src/main/scala/rv32i/Core.scala 60:20]
  wire [31:0] immg_io_imm; // @[src/main/scala/rv32i/Core.scala 60:20]
  wire  rf_clock; // @[src/main/scala/rv32i/Core.scala 61:20]
  wire  rf_reset; // @[src/main/scala/rv32i/Core.scala 61:20]
  wire [4:0] rf_io_rs1; // @[src/main/scala/rv32i/Core.scala 61:20]
  wire [4:0] rf_io_rs2; // @[src/main/scala/rv32i/Core.scala 61:20]
  wire [31:0] rf_io_rd1; // @[src/main/scala/rv32i/Core.scala 61:20]
  wire [31:0] rf_io_rd2; // @[src/main/scala/rv32i/Core.scala 61:20]
  wire  rf_io_we; // @[src/main/scala/rv32i/Core.scala 61:20]
  wire [4:0] rf_io_waddr; // @[src/main/scala/rv32i/Core.scala 61:20]
  wire [31:0] rf_io_wdata; // @[src/main/scala/rv32i/Core.scala 61:20]
  wire [3:0] alu_io_op; // @[src/main/scala/rv32i/Core.scala 62:20]
  wire [31:0] alu_io_a; // @[src/main/scala/rv32i/Core.scala 62:20]
  wire [31:0] alu_io_b; // @[src/main/scala/rv32i/Core.scala 62:20]
  wire [31:0] alu_io_y; // @[src/main/scala/rv32i/Core.scala 62:20]
  wire  csr_clock; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire  csr_reset; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [11:0] csr_io_addr; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire  csr_io_en; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [1:0] csr_io_op; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [31:0] csr_io_src; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire  csr_io_wrEn; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [31:0] csr_io_rdata; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire  csr_io_illegal; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire  csr_io_commit; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire  csr_io_trapEnter; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [31:0] csr_io_trapCause; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [31:0] csr_io_trapPc; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [31:0] csr_io_trapVal; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire  csr_io_mretEnter; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [31:0] csr_io_mtvecBase; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [31:0] csr_io_mepc; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire  csr_io_mtip; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire  csr_io_irqPending; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [4:0] csr_io_fflagsSet; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [2:0] csr_io_frm; // @[src/main/scala/rv32i/Core.scala 63:20]
  wire [1:0] mul_io_fn; // @[src/main/scala/rv32i/Core.scala 64:20]
  wire [31:0] mul_io_a; // @[src/main/scala/rv32i/Core.scala 64:20]
  wire [31:0] mul_io_b; // @[src/main/scala/rv32i/Core.scala 64:20]
  wire [31:0] mul_io_result; // @[src/main/scala/rv32i/Core.scala 64:20]
  wire  div_clock; // @[src/main/scala/rv32i/Core.scala 65:20]
  wire  div_reset; // @[src/main/scala/rv32i/Core.scala 65:20]
  wire  div_io_req_ready; // @[src/main/scala/rv32i/Core.scala 65:20]
  wire  div_io_req_valid; // @[src/main/scala/rv32i/Core.scala 65:20]
  wire [1:0] div_io_req_bits_op; // @[src/main/scala/rv32i/Core.scala 65:20]
  wire [31:0] div_io_req_bits_a; // @[src/main/scala/rv32i/Core.scala 65:20]
  wire [31:0] div_io_req_bits_b; // @[src/main/scala/rv32i/Core.scala 65:20]
  wire  div_io_resp_valid; // @[src/main/scala/rv32i/Core.scala 65:20]
  wire [31:0] div_io_resp_bits; // @[src/main/scala/rv32i/Core.scala 65:20]
  wire  div_io_kill; // @[src/main/scala/rv32i/Core.scala 65:20]
  wire  div_io_busy; // @[src/main/scala/rv32i/Core.scala 65:20]
  wire [31:0] fdecId_io_inst; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire [2:0] fdecId_io_frm; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire  fdecId_io_isF; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire  fdecId_io_illegal; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire [2:0] fdecId_io_rm; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire  fdecId_io_useFpu; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire [3:0] fdecId_io_fpuOp; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire  fdecId_io_useMisc; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire [2:0] fdecId_io_miscOp; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire  fdecId_io_mvXW; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire  fdecId_io_mvWX; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire  fdecId_io_intSrc; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire  fdecId_io_writesX; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire  fdecId_io_writesF; // @[src/main/scala/rv32i/Core.scala 66:22]
  wire [31:0] fdecEx_io_inst; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire [2:0] fdecEx_io_frm; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire  fdecEx_io_isF; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire  fdecEx_io_illegal; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire [2:0] fdecEx_io_rm; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire  fdecEx_io_useFpu; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire [3:0] fdecEx_io_fpuOp; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire  fdecEx_io_useMisc; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire [2:0] fdecEx_io_miscOp; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire  fdecEx_io_mvXW; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire  fdecEx_io_mvWX; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire  fdecEx_io_intSrc; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire  fdecEx_io_writesX; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire  fdecEx_io_writesF; // @[src/main/scala/rv32i/Core.scala 67:22]
  wire  frf_clock; // @[src/main/scala/rv32i/Core.scala 68:22]
  wire  frf_reset; // @[src/main/scala/rv32i/Core.scala 68:22]
  wire [4:0] frf_io_rs1; // @[src/main/scala/rv32i/Core.scala 68:22]
  wire [4:0] frf_io_rs2; // @[src/main/scala/rv32i/Core.scala 68:22]
  wire [4:0] frf_io_rs3; // @[src/main/scala/rv32i/Core.scala 68:22]
  wire [31:0] frf_io_rd1; // @[src/main/scala/rv32i/Core.scala 68:22]
  wire [31:0] frf_io_rd2; // @[src/main/scala/rv32i/Core.scala 68:22]
  wire [31:0] frf_io_rd3; // @[src/main/scala/rv32i/Core.scala 68:22]
  wire  frf_io_we; // @[src/main/scala/rv32i/Core.scala 68:22]
  wire [4:0] frf_io_waddr; // @[src/main/scala/rv32i/Core.scala 68:22]
  wire [31:0] frf_io_wdata; // @[src/main/scala/rv32i/Core.scala 68:22]
  wire  fpu_clock; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire  fpu_reset; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire  fpu_io_req_ready; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire  fpu_io_req_valid; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire [3:0] fpu_io_req_bits_op; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire [2:0] fpu_io_req_bits_rm; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire [31:0] fpu_io_req_bits_a; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire [31:0] fpu_io_req_bits_b; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire [31:0] fpu_io_req_bits_c; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire  fpu_io_resp_valid; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire [31:0] fpu_io_resp_bits_bits; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire [4:0] fpu_io_resp_bits_flags; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire  fpu_io_kill; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire  fpu_io_busy; // @[src/main/scala/rv32i/Core.scala 69:22]
  wire [2:0] fmisc_io_op; // @[src/main/scala/rv32i/Core.scala 70:22]
  wire [2:0] fmisc_io_funct3; // @[src/main/scala/rv32i/Core.scala 70:22]
  wire [31:0] fmisc_io_a; // @[src/main/scala/rv32i/Core.scala 70:22]
  wire [31:0] fmisc_io_b; // @[src/main/scala/rv32i/Core.scala 70:22]
  wire [31:0] fmisc_io_result; // @[src/main/scala/rv32i/Core.scala 70:22]
  wire [4:0] fmisc_io_flags; // @[src/main/scala/rv32i/Core.scala 70:22]
  reg  ifid_valid; // @[src/main/scala/rv32i/Core.scala 73:22]
  reg [31:0] ifid_pc; // @[src/main/scala/rv32i/Core.scala 73:22]
  reg [31:0] ifid_inst; // @[src/main/scala/rv32i/Core.scala 73:22]
  reg  idex_valid; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [31:0] idex_pc; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [31:0] idex_inst; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [4:0] idex_rs1; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [4:0] idex_rs2; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [4:0] idex_rs3; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [4:0] idex_rd; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [31:0] idex_rs1Val; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [31:0] idex_rs2Val; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [31:0] idex_frs1Val; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [31:0] idex_frs2Val; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [31:0] idex_frs3Val; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [31:0] idex_imm; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [1:0] idex_ctrl_aluSrcA; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_aluSrcImm; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [3:0] idex_ctrl_aluOp; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_branch; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_jal; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_jalr; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_memRead; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_memWrite; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [1:0] idex_ctrl_memSize; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_memUnsigned; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg [1:0] idex_ctrl_wbSel; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_regWrite; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_csr; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_ecall; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_ebreak; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_mret; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_illegal; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_isMul; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_isDiv; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_usesRs1; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_usesRs2; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_isF; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_fWrite; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_usesFrs1; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_usesFrs2; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  idex_ctrl_usesFrs3; // @[src/main/scala/rv32i/Core.scala 74:22]
  reg  exmem_valid; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg  exmem_trap; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg [4:0] exmem_rd; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg  exmem_regWrite; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg  exmem_fWrite; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg [31:0] exmem_result; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg  exmem_memRead; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg  exmem_memWrite; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg [1:0] exmem_memSize; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg  exmem_memUnsigned; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg [31:0] exmem_addr; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg [31:0] exmem_storeData; // @[src/main/scala/rv32i/Core.scala 75:22]
  reg  memwb_valid; // @[src/main/scala/rv32i/Core.scala 76:22]
  reg  memwb_trap; // @[src/main/scala/rv32i/Core.scala 76:22]
  reg [4:0] memwb_rd; // @[src/main/scala/rv32i/Core.scala 76:22]
  reg  memwb_regWrite; // @[src/main/scala/rv32i/Core.scala 76:22]
  reg  memwb_fWrite; // @[src/main/scala/rv32i/Core.scala 76:22]
  reg [31:0] memwb_wdata; // @[src/main/scala/rv32i/Core.scala 76:22]
  reg [31:0] fetchPc; // @[src/main/scala/rv32i/Core.scala 81:24]
  wire  _memWait_T = exmem_memRead | exmem_memWrite; // @[src/main/scala/rv32i/Core.scala 86:47]
  wire  memWait = exmem_valid & (exmem_memRead | exmem_memWrite) & ~io_dmem_ready; // @[src/main/scala/rv32i/Core.scala 86:66]
  wire [31:0] idInst = ifid_valid ? ifid_inst : 32'h13; // @[src/main/scala/rv32i/Core.scala 91:21]
  wire [6:0] idOpcode = idInst[6:0]; // @[src/main/scala/rv32i/Core.scala 92:24]
  wire [2:0] idF3 = idInst[14:12]; // @[src/main/scala/rv32i/Core.scala 93:24]
  wire  _idMulDiv_T = idOpcode == 7'h33; // @[src/main/scala/rv32i/Core.scala 94:27]
  wire  idMulDiv = idOpcode == 7'h33 & idInst[31:25] == 7'h1; // @[src/main/scala/rv32i/Core.scala 94:43]
  wire [4:0] rs1 = idInst[19:15]; // @[src/main/scala/rv32i/Core.scala 95:24]
  wire [4:0] rs2 = idInst[24:20]; // @[src/main/scala/rv32i/Core.scala 96:24]
  wire [4:0] rs3 = idInst[31:27]; // @[src/main/scala/rv32i/Core.scala 97:24]
  wire  idFLoad = fdecId_io_isF & idOpcode == 7'h7; // @[src/main/scala/rv32i/Core.scala 103:24]
  wire  idFStore = fdecId_io_isF & idOpcode == 7'h27; // @[src/main/scala/rv32i/Core.scala 104:24]
  wire  _idFma_T_3 = idOpcode == 7'h4b; // @[src/main/scala/rv32i/Core.scala 106:37]
  wire  _idFma_T_4 = idOpcode == 7'h43 | idOpcode == 7'h47 | _idFma_T_3; // @[src/main/scala/rv32i/Core.scala 105:87]
  wire  _idFma_T_6 = _idFma_T_4 | idOpcode == 7'h4f; // @[src/main/scala/rv32i/Core.scala 106:57]
  wire  idFma = fdecId_io_isF & _idFma_T_6; // @[src/main/scala/rv32i/Core.scala 105:24]
  wire  _idFBinary_T_13 = idInst[31:25] == 7'h0 | idInst[31:25] == 7'h4 | idInst[31:25] == 7'h8 | idInst[31:25] == 7'hc
     | idInst[31:25] == 7'h10 | idInst[31:25] == 7'h14 | idInst[31:25] == 7'h50; // @[src/main/scala/rv32i/Core.scala 109:90]
  wire  idFBinary = idOpcode == 7'h53 & _idFBinary_T_13; // @[src/main/scala/rv32i/Core.scala 108:48]
  wire  _idXSrc_T = idFLoad | idFStore; // @[src/main/scala/rv32i/Core.scala 110:36]
  wire  idXSrc = fdecId_io_isF & (idFLoad | idFStore | fdecId_io_intSrc); // @[src/main/scala/rv32i/Core.scala 110:24]
  wire  _wbWrites_T_1 = memwb_valid & ~memwb_trap; // @[src/main/scala/rv32i/Core.scala 122:30]
  wire  _wbWrites_T_2 = memwb_valid & ~memwb_trap & memwb_regWrite; // @[src/main/scala/rv32i/Core.scala 122:45]
  wire  wbWrites = memwb_valid & ~memwb_trap & memwb_regWrite & memwb_rd != 5'h0; // @[src/main/scala/rv32i/Core.scala 122:63]
  wire  _rs1Val_T = memwb_rd == rs1; // @[src/main/scala/rv32i/Core.scala 123:43]
  wire [31:0] rs1Val = wbWrites & memwb_rd == rs1 ? memwb_wdata : rf_io_rd1; // @[src/main/scala/rv32i/Core.scala 123:21]
  wire  _rs2Val_T = memwb_rd == rs2; // @[src/main/scala/rv32i/Core.scala 124:43]
  wire [31:0] rs2Val = wbWrites & memwb_rd == rs2 ? memwb_wdata : rf_io_rd2; // @[src/main/scala/rv32i/Core.scala 124:21]
  wire  fWbWrites = _wbWrites_T_1 & memwb_fWrite; // @[src/main/scala/rv32i/Core.scala 125:46]
  wire [31:0] frs1Val = fWbWrites & _rs1Val_T ? memwb_wdata : frf_io_rd1; // @[src/main/scala/rv32i/Core.scala 126:21]
  wire [31:0] frs2Val = fWbWrites & _rs2Val_T ? memwb_wdata : frf_io_rd2; // @[src/main/scala/rv32i/Core.scala 127:21]
  wire [31:0] frs3Val = fWbWrites & memwb_rd == rs3 ? memwb_wdata : frf_io_rd3; // @[src/main/scala/rv32i/Core.scala 128:21]
  wire  idCtrl_aluSrcImm = dec_io_aluSrcImm | idFLoad | idFStore; // @[src/main/scala/rv32i/Core.scala 132:53]
  wire  idCtrl_memRead = dec_io_memRead | idFLoad; // @[src/main/scala/rv32i/Core.scala 137:40]
  wire  idCtrl_memWrite = dec_io_memWrite | idFStore; // @[src/main/scala/rv32i/Core.scala 138:41]
  wire [1:0] idCtrl_memSize = _idXSrc_T ? 2'h2 : dec_io_memSize; // @[src/main/scala/rv32i/Core.scala 139:28]
  wire  idCtrl_regWrite = dec_io_regWrite | idMulDiv | fdecId_io_isF & fdecId_io_writesX; // @[src/main/scala/rv32i/Core.scala 142:53]
  wire  idCtrl_illegal = dec_io_illegal & ~idMulDiv & ~fdecId_io_isF; // @[src/main/scala/rv32i/Core.scala 148:53]
  wire  _idCtrl_isMul_T_1 = ~idF3[2]; // @[src/main/scala/rv32i/Core.scala 149:37]
  wire  idCtrl_isMul = idMulDiv & ~idF3[2]; // @[src/main/scala/rv32i/Core.scala 149:34]
  wire  idCtrl_isDiv = idMulDiv & idF3[2]; // @[src/main/scala/rv32i/Core.scala 150:34]
  wire  _idCtrl_usesRs1_T = ~idCtrl_illegal; // @[src/main/scala/rv32i/Core.scala 152:26]
  wire  _idCtrl_usesRs1_T_4 = idOpcode == 7'h13; // @[src/main/scala/rv32i/Core.scala 153:34]
  wire  _idCtrl_usesRs1_T_5 = dec_io_jalr | dec_io_branch | dec_io_memRead | dec_io_memWrite | _idCtrl_usesRs1_T_4; // @[src/main/scala/rv32i/Core.scala 152:112]
  wire  _idCtrl_usesRs1_T_11 = _idCtrl_usesRs1_T_5 | _idMulDiv_T | dec_io_csr & _idCtrl_isMul_T_1; // @[src/main/scala/rv32i/Core.scala 153:82]
  wire  _idCtrl_usesRs1_T_12 = ~idCtrl_illegal & _idCtrl_usesRs1_T_11; // @[src/main/scala/rv32i/Core.scala 152:42]
  wire  idCtrl_usesRs1 = _idCtrl_usesRs1_T_12 | idXSrc; // @[src/main/scala/rv32i/Core.scala 153:112]
  wire  idCtrl_usesRs2 = _idCtrl_usesRs1_T & (dec_io_branch | dec_io_memWrite | _idMulDiv_T); // @[src/main/scala/rv32i/Core.scala 154:41]
  wire  idCtrl_fWrite = fdecId_io_isF & fdecId_io_writesF; // @[src/main/scala/rv32i/Core.scala 156:31]
  wire  idCtrl_usesFrs1 = fdecId_io_isF & ~idXSrc; // @[src/main/scala/rv32i/Core.scala 157:31]
  wire  idCtrl_usesFrs2 = idFStore | idFma | idFBinary; // @[src/main/scala/rv32i/Core.scala 158:43]
  wire  _xLoadUse_T_2 = rs1 == idex_rd; // @[src/main/scala/rv32i/Core.scala 164:29]
  wire  _xLoadUse_T_4 = rs2 == idex_rd; // @[src/main/scala/rv32i/Core.scala 164:68]
  wire  _xLoadUse_T_6 = idCtrl_usesRs1 & rs1 == idex_rd | idCtrl_usesRs2 & rs2 == idex_rd; // @[src/main/scala/rv32i/Core.scala 164:42]
  wire  xLoadUse = idex_ctrl_regWrite & idex_rd != 5'h0 & _xLoadUse_T_6; // @[src/main/scala/rv32i/Core.scala 163:56]
  wire  _fLoadUse_T_7 = idCtrl_usesFrs1 & _xLoadUse_T_2 | idCtrl_usesFrs2 & _xLoadUse_T_4 | idFma & rs3 == idex_rd; // @[src/main/scala/rv32i/Core.scala 166:83]
  wire  fLoadUse = idex_ctrl_fWrite & _fLoadUse_T_7; // @[src/main/scala/rv32i/Core.scala 165:35]
  wire  loadUse = ifid_valid & idex_valid & idex_ctrl_memRead & (xLoadUse | fLoadUse); // @[src/main/scala/rv32i/Core.scala 167:63]
  wire [2:0] exF3 = idex_inst[14:12]; // @[src/main/scala/rv32i/Core.scala 176:23]
  wire  _a_fromMem_T_1 = exmem_valid & ~exmem_trap; // @[src/main/scala/rv32i/Core.scala 180:31]
  wire  _a_fromMem_T_3 = ~exmem_memRead; // @[src/main/scala/rv32i/Core.scala 180:67]
  wire  _a_fromMem_T_5 = exmem_rd == idex_rs1; // @[src/main/scala/rv32i/Core.scala 180:94]
  wire  _a_fromMem_T_7 = idex_rs1 != 5'h0; // @[src/main/scala/rv32i/Core.scala 180:109]
  wire  a_fromMem = exmem_valid & ~exmem_trap & exmem_regWrite & ~exmem_memRead & exmem_rd == idex_rs1 & idex_rs1 != 5'h0
    ; // @[src/main/scala/rv32i/Core.scala 180:102]
  wire  _a_fromWb_T_3 = memwb_rd == idex_rs1; // @[src/main/scala/rv32i/Core.scala 181:76]
  wire  a_fromWb = _wbWrites_T_2 & memwb_rd == idex_rs1 & _a_fromMem_T_7; // @[src/main/scala/rv32i/Core.scala 181:84]
  wire [31:0] _a_T = a_fromWb ? memwb_wdata : idex_rs1Val; // @[src/main/scala/rv32i/Core.scala 182:35]
  wire [31:0] a = a_fromMem ? exmem_result : _a_T; // @[src/main/scala/rv32i/Core.scala 182:8]
  wire  _b_fromMem_T_5 = exmem_rd == idex_rs2; // @[src/main/scala/rv32i/Core.scala 180:94]
  wire  _b_fromMem_T_7 = idex_rs2 != 5'h0; // @[src/main/scala/rv32i/Core.scala 180:109]
  wire  b_fromMem = exmem_valid & ~exmem_trap & exmem_regWrite & ~exmem_memRead & exmem_rd == idex_rs2 & idex_rs2 != 5'h0
    ; // @[src/main/scala/rv32i/Core.scala 180:102]
  wire  _b_fromWb_T_3 = memwb_rd == idex_rs2; // @[src/main/scala/rv32i/Core.scala 181:76]
  wire  b_fromWb = _wbWrites_T_2 & memwb_rd == idex_rs2 & _b_fromMem_T_7; // @[src/main/scala/rv32i/Core.scala 181:84]
  wire [31:0] _b_T = b_fromWb ? memwb_wdata : idex_rs2Val; // @[src/main/scala/rv32i/Core.scala 182:35]
  wire [31:0] b = b_fromMem ? exmem_result : _b_T; // @[src/main/scala/rv32i/Core.scala 182:8]
  wire  fa_fromMem = _a_fromMem_T_1 & exmem_fWrite & _a_fromMem_T_3 & _a_fromMem_T_5; // @[src/main/scala/rv32i/Core.scala 188:80]
  wire  fa_fromWb = fWbWrites & _a_fromWb_T_3; // @[src/main/scala/rv32i/Core.scala 189:62]
  wire [31:0] _fa_T = fa_fromWb ? memwb_wdata : idex_frs1Val; // @[src/main/scala/rv32i/Core.scala 190:35]
  wire [31:0] fa = fa_fromMem ? exmem_result : _fa_T; // @[src/main/scala/rv32i/Core.scala 190:8]
  wire  fb_fromMem = _a_fromMem_T_1 & exmem_fWrite & _a_fromMem_T_3 & _b_fromMem_T_5; // @[src/main/scala/rv32i/Core.scala 188:80]
  wire  fb_fromWb = fWbWrites & _b_fromWb_T_3; // @[src/main/scala/rv32i/Core.scala 189:62]
  wire [31:0] _fb_T = fb_fromWb ? memwb_wdata : idex_frs2Val; // @[src/main/scala/rv32i/Core.scala 190:35]
  wire  fc_fromMem = _a_fromMem_T_1 & exmem_fWrite & _a_fromMem_T_3 & exmem_rd == idex_rs3; // @[src/main/scala/rv32i/Core.scala 188:80]
  wire  fc_fromWb = fWbWrites & memwb_rd == idex_rs3; // @[src/main/scala/rv32i/Core.scala 189:62]
  wire [31:0] _fc_T = fc_fromWb ? memwb_wdata : idex_frs3Val; // @[src/main/scala/rv32i/Core.scala 190:35]
  wire [31:0] _GEN_0 = 2'h2 == idex_ctrl_aluSrcA ? 32'h0 : a; // @[src/main/scala/rv32i/Core.scala 198:21 197:25 201:26]
  wire [31:0] _GEN_1 = 2'h1 == idex_ctrl_aluSrcA ? idex_pc : _GEN_0; // @[src/main/scala/rv32i/Core.scala 198:21 200:26]
  wire  fOk = idex_valid & idex_ctrl_isF & ~fdecEx_io_illegal; // @[src/main/scala/rv32i/Core.scala 215:33]
  wire  useFpu = fOk & fdecEx_io_useFpu; // @[src/main/scala/rv32i/Core.scala 216:20]
  wire  _irqTake_T = ~memWait; // @[src/main/scala/rv32i/Core.scala 221:28]
  wire  _irqTake_T_1 = idex_valid & ~memWait; // @[src/main/scala/rv32i/Core.scala 221:25]
  wire  irqTake = idex_valid & ~memWait & csr_io_irqPending & ~(idex_ctrl_isDiv & div_io_busy) & ~(useFpu & fpu_io_busy)
    ; // @[src/main/scala/rv32i/Core.scala 221:87]
  wire  _div_io_req_valid_T = idex_valid & idex_ctrl_isDiv; // @[src/main/scala/rv32i/Core.scala 223:33]
  wire  _div_io_req_valid_T_3 = ~irqTake; // @[src/main/scala/rv32i/Core.scala 223:63]
  wire  divStall = _div_io_req_valid_T & ~div_io_resp_valid & _div_io_req_valid_T_3; // @[src/main/scala/rv32i/Core.scala 227:59]
  wire  fpuStall = useFpu & ~fpu_io_resp_valid & _div_io_req_valid_T_3; // @[src/main/scala/rv32i/Core.scala 236:47]
  wire  exStall = divStall | fpuStall; // @[src/main/scala/rv32i/Core.scala 237:27]
  wire [31:0] _fXval_T = fdecEx_io_mvXW ? fa : fmisc_io_result; // @[src/main/scala/rv32i/Core.scala 242:55]
  wire [31:0] fXval = useFpu ? fpu_io_resp_bits_bits : _fXval_T; // @[src/main/scala/rv32i/Core.scala 242:20]
  wire [31:0] _fVal_T = fdecEx_io_mvWX ? a : fmisc_io_result; // @[src/main/scala/rv32i/Core.scala 243:55]
  wire [4:0] _fRaised_T = fdecEx_io_useMisc ? fmisc_io_flags : 5'h0; // @[src/main/scala/rv32i/Core.scala 244:65]
  wire [4:0] _fRaised_T_1 = useFpu ? fpu_io_resp_bits_flags : _fRaised_T; // @[src/main/scala/rv32i/Core.scala 244:29]
  wire [4:0] fRaised = fOk ? _fRaised_T_1 : 5'h0; // @[src/main/scala/rv32i/Core.scala 244:20]
  wire  eq = a == b; // @[src/main/scala/rv32i/Core.scala 247:15]
  wire [31:0] _lt_T = a_fromMem ? exmem_result : _a_T; // @[src/main/scala/rv32i/Core.scala 248:15]
  wire [31:0] _lt_T_1 = b_fromMem ? exmem_result : _b_T; // @[src/main/scala/rv32i/Core.scala 248:26]
  wire  lt = $signed(_lt_T) < $signed(_lt_T_1); // @[src/main/scala/rv32i/Core.scala 248:22]
  wire  ltu = a < b; // @[src/main/scala/rv32i/Core.scala 249:15]
  wire  _GEN_3 = 3'h7 == exF3 & ~ltu; // @[src/main/scala/rv32i/Core.scala 251:16 250:27 257:27]
  wire  _GEN_4 = 3'h6 == exF3 ? ltu : _GEN_3; // @[src/main/scala/rv32i/Core.scala 251:16 256:27]
  wire  _GEN_5 = 3'h5 == exF3 ? ~lt : _GEN_4; // @[src/main/scala/rv32i/Core.scala 251:16 255:27]
  wire  _GEN_6 = 3'h4 == exF3 ? lt : _GEN_5; // @[src/main/scala/rv32i/Core.scala 251:16 254:27]
  wire  _GEN_7 = 3'h1 == exF3 ? ~eq : _GEN_6; // @[src/main/scala/rv32i/Core.scala 251:16 253:27]
  wire  brCond = 3'h0 == exF3 ? eq : _GEN_7; // @[src/main/scala/rv32i/Core.scala 251:16 252:27]
  wire [31:0] pcPlus4 = idex_pc + 32'h4; // @[src/main/scala/rv32i/Core.scala 259:25]
  wire [31:0] brTarget = idex_pc + idex_imm; // @[src/main/scala/rv32i/Core.scala 260:25]
  wire [31:0] jalrTarget = {alu_io_y[31:1],1'h0}; // @[src/main/scala/rv32i/Core.scala 261:23]
  wire  ctlTaken = idex_ctrl_branch & brCond | idex_ctrl_jal | idex_ctrl_jalr; // @[src/main/scala/rv32i/Core.scala 262:50]
  wire [31:0] ctlTarget = idex_ctrl_jalr ? jalrTarget : brTarget; // @[src/main/scala/rv32i/Core.scala 263:23]
  wire  misalignedAccess = idex_ctrl_memSize == 2'h2 & alu_io_y[1:0] != 2'h0 | idex_ctrl_memSize == 2'h1 & alu_io_y[0]; // @[src/main/scala/rv32i/Core.scala 266:68]
  wire  loadMis = idex_ctrl_memRead & misalignedAccess; // @[src/main/scala/rv32i/Core.scala 267:28]
  wire  storeMis = idex_ctrl_memWrite & misalignedAccess; // @[src/main/scala/rv32i/Core.scala 268:29]
  wire  fetchMis = ctlTaken & ctlTarget[1]; // @[src/main/scala/rv32i/Core.scala 269:27]
  wire [4:0] rs1Field = idex_inst[19:15]; // @[src/main/scala/rv32i/Core.scala 272:24]
  wire [31:0] _csr_io_src_T_1 = {27'h0,rs1Field}; // @[src/main/scala/rv32i/Core.scala 276:34]
  wire  illegal = idex_ctrl_illegal | idex_ctrl_isF & fdecEx_io_illegal | csr_io_illegal; // @[src/main/scala/rv32i/Core.scala 280:59]
  wire  trapNow = _irqTake_T_1 & (irqTake | illegal | idex_ctrl_ecall | idex_ctrl_ebreak | loadMis | storeMis | fetchMis
    ); // @[src/main/scala/rv32i/Core.scala 281:37]
  wire [3:0] _cause_T = storeMis ? 4'h6 : 4'h0; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] _cause_T_1 = loadMis ? 4'h4 : _cause_T; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] _cause_T_2 = idex_ctrl_ebreak ? 4'h3 : _cause_T_1; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] _cause_T_3 = idex_ctrl_ecall ? 4'hb : _cause_T_2; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] _cause_T_4 = illegal ? 4'h2 : _cause_T_3; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] cause = irqTake ? 4'h7 : _cause_T_4; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire  _tval_T = loadMis | storeMis; // @[src/main/scala/rv32i/Core.scala 299:14]
  wire [31:0] _tval_T_1 = _tval_T ? alu_io_y : ctlTarget; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [31:0] _tval_T_2 = idex_ctrl_ebreak ? idex_pc : _tval_T_1; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [31:0] _tval_T_3 = idex_ctrl_ecall ? 32'h0 : _tval_T_2; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [31:0] _tval_T_4 = illegal ? idex_inst : _tval_T_3; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire  _exCommit_T = ~trapNow; // @[src/main/scala/rv32i/Core.scala 304:29]
  wire  _exCommit_T_2 = ~exStall; // @[src/main/scala/rv32i/Core.scala 304:41]
  wire  exCommit = idex_valid & ~trapNow & ~exStall & _irqTake_T; // @[src/main/scala/rv32i/Core.scala 304:50]
  wire [27:0] csr_io_trapCause_hi = {irqTake,27'h0}; // @[src/main/scala/rv32i/Core.scala 308:26]
  wire [31:0] _nextPc_T = ctlTaken ? ctlTarget : pcPlus4; // @[src/main/scala/rv32i/Core.scala 315:19]
  wire [31:0] _nextPc_T_1 = idex_ctrl_mret ? csr_io_mepc : _nextPc_T; // @[src/main/scala/rv32i/Core.scala 314:19]
  wire [31:0] nextPc = trapNow ? csr_io_mtvecBase : _nextPc_T_1; // @[src/main/scala/rv32i/Core.scala 313:19]
  wire  _redirect_T_1 = idex_valid & _exCommit_T_2; // @[src/main/scala/rv32i/Core.scala 316:26]
  wire  redirect = idex_valid & _exCommit_T_2 & _irqTake_T & (trapNow | idex_ctrl_mret | ctlTaken); // @[src/main/scala/rv32i/Core.scala 316:50]
  wire [31:0] _GEN_9 = alu_io_y; // @[src/main/scala/rv32i/Core.scala 319:19 318:29 323:30]
  wire [31:0] _GEN_10 = 2'h3 == idex_ctrl_wbSel ? csr_io_rdata : _GEN_9; // @[src/main/scala/rv32i/Core.scala 319:19 322:30]
  wire [31:0] _GEN_11 = 2'h2 == idex_ctrl_wbSel ? pcPlus4 : _GEN_10; // @[src/main/scala/rv32i/Core.scala 319:19 321:30]
  wire [31:0] _GEN_12 = 2'h0 == idex_ctrl_wbSel ? alu_io_y : _GEN_11; // @[src/main/scala/rv32i/Core.scala 319:19 320:30]
  wire [31:0] _GEN_13 = idex_ctrl_isMul ? mul_io_result : _GEN_12; // @[src/main/scala/rv32i/Core.scala 325:{17,28}]
  wire [31:0] _GEN_14 = idex_ctrl_isDiv ? div_io_resp_bits : _GEN_13; // @[src/main/scala/rv32i/Core.scala 326:{17,28}]
  wire  _T_31 = exStall | memWait; // @[src/main/scala/rv32i/Core.scala 333:16]
  wire [31:0] _fetchPc_T_1 = fetchPc + 32'h4; // @[src/main/scala/rv32i/Core.scala 350:30]
  wire [31:0] _GEN_17 = io_imem_ready ? _fetchPc_T_1 : fetchPc; // @[src/main/scala/rv32i/Core.scala 349:25 350:19 81:24]
  wire [31:0] _GEN_19 = io_imem_ready ? fetchPc : ifid_pc; // @[src/main/scala/rv32i/Core.scala 349:25 352:19 73:22]
  wire [31:0] _GEN_20 = io_imem_ready ? io_imem_data : ifid_inst; // @[src/main/scala/rv32i/Core.scala 349:25 353:19 73:22]
  wire [1:0] idCtrl_aluSrcA = dec_io_aluSrcA; // @[src/main/scala/rv32i/Core.scala 130:20 131:22]
  wire [3:0] idCtrl_aluOp = dec_io_aluOp; // @[src/main/scala/rv32i/Core.scala 130:20 133:22]
  wire  idCtrl_branch = dec_io_branch; // @[src/main/scala/rv32i/Core.scala 130:20 134:22]
  wire  idCtrl_jal = dec_io_jal; // @[src/main/scala/rv32i/Core.scala 130:20 135:22]
  wire  idCtrl_jalr = dec_io_jalr; // @[src/main/scala/rv32i/Core.scala 130:20 136:22]
  wire  idCtrl_memUnsigned = dec_io_memUnsigned; // @[src/main/scala/rv32i/Core.scala 130:20 140:22]
  wire [1:0] idCtrl_wbSel = dec_io_wbSel; // @[src/main/scala/rv32i/Core.scala 130:20 141:22]
  wire  idCtrl_csr = dec_io_csr; // @[src/main/scala/rv32i/Core.scala 130:20 143:22]
  wire  idCtrl_ecall = dec_io_ecall; // @[src/main/scala/rv32i/Core.scala 130:20 144:22]
  wire  idCtrl_ebreak = dec_io_ebreak; // @[src/main/scala/rv32i/Core.scala 130:20 145:22]
  wire  idCtrl_mret = dec_io_mret; // @[src/main/scala/rv32i/Core.scala 130:20 146:22]
  wire  idCtrl_isF = fdecId_io_isF; // @[src/main/scala/rv32i/Core.scala 130:20 155:22]
  wire [31:0] _io_imem_nextAddr_T_5 = loadUse | ~io_imem_ready ? fetchPc : _fetchPc_T_1; // @[src/main/scala/rv32i/Core.scala 375:26]
  wire [31:0] _io_imem_nextAddr_T_6 = redirect ? nextPc : _io_imem_nextAddr_T_5; // @[src/main/scala/rv32i/Core.scala 374:26]
  wire  _T_35 = _exCommit_T_2 & _irqTake_T; // @[src/main/scala/rv32i/Core.scala 380:17]
  wire [7:0] sbyte = exmem_storeData[7:0]; // @[src/main/scala/rv32i/Core.scala 410:30]
  wire [15:0] shalf = exmem_storeData[15:0]; // @[src/main/scala/rv32i/Core.scala 411:30]
  wire  _T_36 = 2'h0 == exmem_memSize; // @[src/main/scala/rv32i/Core.scala 414:16]
  wire [31:0] _wdata_T_1 = {sbyte,sbyte,sbyte,sbyte}; // @[src/main/scala/rv32i/Core.scala 415:28]
  wire [6:0] _wstrb_T_1 = 7'h1 << exmem_addr[1:0]; // @[src/main/scala/rv32i/Core.scala 415:59]
  wire  _T_37 = 2'h1 == exmem_memSize; // @[src/main/scala/rv32i/Core.scala 414:16]
  wire [31:0] _wdata_T_2 = {shalf,shalf}; // @[src/main/scala/rv32i/Core.scala 416:28]
  wire [3:0] _wstrb_T_4 = exmem_addr[1] ? 4'hc : 4'h3; // @[src/main/scala/rv32i/Core.scala 416:52]
  wire [31:0] _GEN_168 = 2'h1 == exmem_memSize ? _wdata_T_2 : exmem_storeData; // @[src/main/scala/rv32i/Core.scala 414:16 416:21 412:26]
  wire [3:0] _GEN_169 = 2'h1 == exmem_memSize ? _wstrb_T_4 : 4'hf; // @[src/main/scala/rv32i/Core.scala 414:16 413:26 416:46]
  wire [3:0] wstrb = 2'h0 == exmem_memSize ? _wstrb_T_1[3:0] : _GEN_169; // @[src/main/scala/rv32i/Core.scala 414:16 415:46]
  wire [7:0] bytes_0 = io_dmem_rdata[7:0]; // @[src/main/scala/rv32i/Core.scala 422:49]
  wire [7:0] bytes_1 = io_dmem_rdata[15:8]; // @[src/main/scala/rv32i/Core.scala 422:49]
  wire [7:0] bytes_2 = io_dmem_rdata[23:16]; // @[src/main/scala/rv32i/Core.scala 422:49]
  wire [7:0] bytes_3 = io_dmem_rdata[31:24]; // @[src/main/scala/rv32i/Core.scala 422:49]
  wire [15:0] lh = exmem_addr[1] ? io_dmem_rdata[31:16] : io_dmem_rdata[15:0]; // @[src/main/scala/rv32i/Core.scala 424:18]
  wire [7:0] _GEN_173 = 2'h1 == exmem_addr[1:0] ? bytes_1 : bytes_0; // @[src/main/scala/rv32i/Core.scala 428:{39,39}]
  wire [7:0] _GEN_174 = 2'h2 == exmem_addr[1:0] ? bytes_2 : _GEN_173; // @[src/main/scala/rv32i/Core.scala 428:{39,39}]
  wire [7:0] _GEN_175 = 2'h3 == exmem_addr[1:0] ? bytes_3 : _GEN_174; // @[src/main/scala/rv32i/Core.scala 428:{39,39}]
  wire [31:0] _loadData_T = {24'h0,_GEN_175}; // @[src/main/scala/rv32i/Core.scala 428:39]
  wire [23:0] _loadData_T_2 = _GEN_175[7] ? 24'hffffff : 24'h0; // @[src/main/scala/rv32i/Core.scala 428:64]
  wire [31:0] _loadData_T_3 = {_loadData_T_2,_GEN_175}; // @[src/main/scala/rv32i/Core.scala 428:59]
  wire [31:0] _loadData_T_5 = {16'h0,lh}; // @[src/main/scala/rv32i/Core.scala 429:39]
  wire [15:0] _loadData_T_7 = lh[15] ? 16'hffff : 16'h0; // @[src/main/scala/rv32i/Core.scala 429:64]
  wire [31:0] _loadData_T_8 = {_loadData_T_7,lh}; // @[src/main/scala/rv32i/Core.scala 429:59]
  wire [31:0] _loadData_T_9 = exmem_memUnsigned ? _loadData_T_5 : _loadData_T_8; // @[src/main/scala/rv32i/Core.scala 429:30]
  wire  _T_43 = ~reset; // @[src/main/scala/rv32i/Core.scala 482:9]
  wire  _T_60 = idex_valid & exmem_valid & exmem_memRead; // @[src/main/scala/rv32i/Core.scala 486:35]
  wire  _T_64 = idex_rs1 == exmem_rd; // @[src/main/scala/rv32i/Core.scala 487:29]
  wire  _T_66 = idex_rs2 == exmem_rd; // @[src/main/scala/rv32i/Core.scala 487:69]
  wire  _T_68 = idex_ctrl_usesRs1 & idex_rs1 == exmem_rd | idex_ctrl_usesRs2 & idex_rs2 == exmem_rd; // @[src/main/scala/rv32i/Core.scala 487:43]
  wire  _T_84 = idex_ctrl_usesFrs1 & _T_64 | idex_ctrl_usesFrs2 & _T_66 | idex_ctrl_usesFrs3 & idex_rs3 == exmem_rd; // @[src/main/scala/rv32i/Core.scala 490:85]
  Decoder dec ( // @[src/main/scala/rv32i/Core.scala 59:20]
    .io_inst(dec_io_inst),
    .io_immSel(dec_io_immSel),
    .io_aluSrcA(dec_io_aluSrcA),
    .io_aluSrcImm(dec_io_aluSrcImm),
    .io_aluOp(dec_io_aluOp),
    .io_branch(dec_io_branch),
    .io_jal(dec_io_jal),
    .io_jalr(dec_io_jalr),
    .io_memRead(dec_io_memRead),
    .io_memWrite(dec_io_memWrite),
    .io_memSize(dec_io_memSize),
    .io_memUnsigned(dec_io_memUnsigned),
    .io_wbSel(dec_io_wbSel),
    .io_regWrite(dec_io_regWrite),
    .io_csr(dec_io_csr),
    .io_ecall(dec_io_ecall),
    .io_ebreak(dec_io_ebreak),
    .io_mret(dec_io_mret),
    .io_illegal(dec_io_illegal)
  );
  ImmGen immg ( // @[src/main/scala/rv32i/Core.scala 60:20]
    .io_inst(immg_io_inst),
    .io_sel(immg_io_sel),
    .io_imm(immg_io_imm)
  );
  RegFile rf ( // @[src/main/scala/rv32i/Core.scala 61:20]
    .clock(rf_clock),
    .reset(rf_reset),
    .io_rs1(rf_io_rs1),
    .io_rs2(rf_io_rs2),
    .io_rd1(rf_io_rd1),
    .io_rd2(rf_io_rd2),
    .io_we(rf_io_we),
    .io_waddr(rf_io_waddr),
    .io_wdata(rf_io_wdata)
  );
  Alu alu ( // @[src/main/scala/rv32i/Core.scala 62:20]
    .io_op(alu_io_op),
    .io_a(alu_io_a),
    .io_b(alu_io_b),
    .io_y(alu_io_y)
  );
  CsrFile csr ( // @[src/main/scala/rv32i/Core.scala 63:20]
    .clock(csr_clock),
    .reset(csr_reset),
    .io_addr(csr_io_addr),
    .io_en(csr_io_en),
    .io_op(csr_io_op),
    .io_src(csr_io_src),
    .io_wrEn(csr_io_wrEn),
    .io_rdata(csr_io_rdata),
    .io_illegal(csr_io_illegal),
    .io_commit(csr_io_commit),
    .io_trapEnter(csr_io_trapEnter),
    .io_trapCause(csr_io_trapCause),
    .io_trapPc(csr_io_trapPc),
    .io_trapVal(csr_io_trapVal),
    .io_mretEnter(csr_io_mretEnter),
    .io_mtvecBase(csr_io_mtvecBase),
    .io_mepc(csr_io_mepc),
    .io_mtip(csr_io_mtip),
    .io_irqPending(csr_io_irqPending),
    .io_fflagsSet(csr_io_fflagsSet),
    .io_frm(csr_io_frm)
  );
  Multiplier mul ( // @[src/main/scala/rv32i/Core.scala 64:20]
    .io_fn(mul_io_fn),
    .io_a(mul_io_a),
    .io_b(mul_io_b),
    .io_result(mul_io_result)
  );
  DivUnit div ( // @[src/main/scala/rv32i/Core.scala 65:20]
    .clock(div_clock),
    .reset(div_reset),
    .io_req_ready(div_io_req_ready),
    .io_req_valid(div_io_req_valid),
    .io_req_bits_op(div_io_req_bits_op),
    .io_req_bits_a(div_io_req_bits_a),
    .io_req_bits_b(div_io_req_bits_b),
    .io_resp_valid(div_io_resp_valid),
    .io_resp_bits(div_io_resp_bits),
    .io_kill(div_io_kill),
    .io_busy(div_io_busy)
  );
  FDecoder fdecId ( // @[src/main/scala/rv32i/Core.scala 66:22]
    .io_inst(fdecId_io_inst),
    .io_frm(fdecId_io_frm),
    .io_isF(fdecId_io_isF),
    .io_illegal(fdecId_io_illegal),
    .io_rm(fdecId_io_rm),
    .io_useFpu(fdecId_io_useFpu),
    .io_fpuOp(fdecId_io_fpuOp),
    .io_useMisc(fdecId_io_useMisc),
    .io_miscOp(fdecId_io_miscOp),
    .io_mvXW(fdecId_io_mvXW),
    .io_mvWX(fdecId_io_mvWX),
    .io_intSrc(fdecId_io_intSrc),
    .io_writesX(fdecId_io_writesX),
    .io_writesF(fdecId_io_writesF)
  );
  FDecoder fdecEx ( // @[src/main/scala/rv32i/Core.scala 67:22]
    .io_inst(fdecEx_io_inst),
    .io_frm(fdecEx_io_frm),
    .io_isF(fdecEx_io_isF),
    .io_illegal(fdecEx_io_illegal),
    .io_rm(fdecEx_io_rm),
    .io_useFpu(fdecEx_io_useFpu),
    .io_fpuOp(fdecEx_io_fpuOp),
    .io_useMisc(fdecEx_io_useMisc),
    .io_miscOp(fdecEx_io_miscOp),
    .io_mvXW(fdecEx_io_mvXW),
    .io_mvWX(fdecEx_io_mvWX),
    .io_intSrc(fdecEx_io_intSrc),
    .io_writesX(fdecEx_io_writesX),
    .io_writesF(fdecEx_io_writesF)
  );
  FRegFile frf ( // @[src/main/scala/rv32i/Core.scala 68:22]
    .clock(frf_clock),
    .reset(frf_reset),
    .io_rs1(frf_io_rs1),
    .io_rs2(frf_io_rs2),
    .io_rs3(frf_io_rs3),
    .io_rd1(frf_io_rd1),
    .io_rd2(frf_io_rd2),
    .io_rd3(frf_io_rd3),
    .io_we(frf_io_we),
    .io_waddr(frf_io_waddr),
    .io_wdata(frf_io_wdata)
  );
  Fpu fpu ( // @[src/main/scala/rv32i/Core.scala 69:22]
    .clock(fpu_clock),
    .reset(fpu_reset),
    .io_req_ready(fpu_io_req_ready),
    .io_req_valid(fpu_io_req_valid),
    .io_req_bits_op(fpu_io_req_bits_op),
    .io_req_bits_rm(fpu_io_req_bits_rm),
    .io_req_bits_a(fpu_io_req_bits_a),
    .io_req_bits_b(fpu_io_req_bits_b),
    .io_req_bits_c(fpu_io_req_bits_c),
    .io_resp_valid(fpu_io_resp_valid),
    .io_resp_bits_bits(fpu_io_resp_bits_bits),
    .io_resp_bits_flags(fpu_io_resp_bits_flags),
    .io_kill(fpu_io_kill),
    .io_busy(fpu_io_busy)
  );
  FpMisc fmisc ( // @[src/main/scala/rv32i/Core.scala 70:22]
    .io_op(fmisc_io_op),
    .io_funct3(fmisc_io_funct3),
    .io_a(fmisc_io_a),
    .io_b(fmisc_io_b),
    .io_result(fmisc_io_result),
    .io_flags(fmisc_io_flags)
  );
  assign io_imem_addr = fetchPc; // @[src/main/scala/rv32i/Core.scala 82:16]
  assign io_imem_nextAddr = _T_31 ? fetchPc : _io_imem_nextAddr_T_6; // @[src/main/scala/rv32i/Core.scala 373:26]
  assign io_dmem_nextAddr = _T_35 ? alu_io_y : exmem_addr; // @[src/main/scala/rv32i/Core.scala 406:26]
  assign io_dmem_addr = exmem_addr; // @[src/main/scala/rv32i/Core.scala 405:16]
  assign io_dmem_re = exmem_valid & exmem_memRead; // @[src/main/scala/rv32i/Core.scala 407:31]
  assign io_dmem_we = exmem_valid & exmem_memWrite; // @[src/main/scala/rv32i/Core.scala 408:31]
  assign io_dmem_wdata = 2'h0 == exmem_memSize ? _wdata_T_1 : _GEN_168; // @[src/main/scala/rv32i/Core.scala 414:16 415:21]
  assign io_dmem_wstrb = io_dmem_we ? wstrb : 4'h0; // @[src/main/scala/rv32i/Core.scala 419:23]
  assign dec_io_inst = ifid_valid ? ifid_inst : 32'h13; // @[src/main/scala/rv32i/Core.scala 91:21]
  assign immg_io_inst = ifid_valid ? ifid_inst : 32'h13; // @[src/main/scala/rv32i/Core.scala 91:21]
  assign immg_io_sel = idFStore ? 3'h1 : dec_io_immSel; // @[src/main/scala/rv32i/Core.scala 114:22]
  assign rf_clock = clock;
  assign rf_reset = reset;
  assign rf_io_rs1 = idInst[19:15]; // @[src/main/scala/rv32i/Core.scala 95:24]
  assign rf_io_rs2 = idInst[24:20]; // @[src/main/scala/rv32i/Core.scala 96:24]
  assign rf_io_we = _wbWrites_T_1 & memwb_regWrite; // @[src/main/scala/rv32i/Core.scala 453:45]
  assign rf_io_waddr = memwb_rd; // @[src/main/scala/rv32i/Core.scala 454:15]
  assign rf_io_wdata = memwb_wdata; // @[src/main/scala/rv32i/Core.scala 455:15]
  assign alu_io_op = idex_ctrl_aluOp; // @[src/main/scala/rv32i/Core.scala 203:13]
  assign alu_io_a = 2'h0 == idex_ctrl_aluSrcA ? a : _GEN_1; // @[src/main/scala/rv32i/Core.scala 198:21 199:26]
  assign alu_io_b = idex_ctrl_aluSrcImm ? idex_imm : b; // @[src/main/scala/rv32i/Core.scala 205:19]
  assign csr_clock = clock;
  assign csr_reset = reset;
  assign csr_io_addr = idex_inst[31:20]; // @[src/main/scala/rv32i/Core.scala 273:24]
  assign csr_io_en = idex_valid & idex_ctrl_csr; // @[src/main/scala/rv32i/Core.scala 274:26]
  assign csr_io_op = exF3[1:0]; // @[src/main/scala/rv32i/Core.scala 275:22]
  assign csr_io_src = exF3[2] ? _csr_io_src_T_1 : a; // @[src/main/scala/rv32i/Core.scala 276:21]
  assign csr_io_wrEn = exF3[1:0] == 2'h1 | rs1Field != 5'h0; // @[src/main/scala/rv32i/Core.scala 277:37]
  assign csr_io_commit = idex_valid & ~trapNow & ~exStall & _irqTake_T; // @[src/main/scala/rv32i/Core.scala 304:50]
  assign csr_io_trapEnter = _irqTake_T_1 & (irqTake | illegal | idex_ctrl_ecall | idex_ctrl_ebreak | loadMis | storeMis
     | fetchMis); // @[src/main/scala/rv32i/Core.scala 281:37]
  assign csr_io_trapCause = {csr_io_trapCause_hi,cause}; // @[src/main/scala/rv32i/Core.scala 308:26]
  assign csr_io_trapPc = idex_pc; // @[src/main/scala/rv32i/Core.scala 309:20]
  assign csr_io_trapVal = irqTake ? 32'h0 : _tval_T_4; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  assign csr_io_mretEnter = idex_valid & idex_ctrl_mret & _exCommit_T & _irqTake_T; // @[src/main/scala/rv32i/Core.scala 311:53]
  assign csr_io_mtip = io_timerIrq; // @[src/main/scala/rv32i/Core.scala 220:15]
  assign csr_io_fflagsSet = exCommit ? fRaised : 5'h0; // @[src/main/scala/rv32i/Core.scala 306:26]
  assign mul_io_fn = exF3[1:0]; // @[src/main/scala/rv32i/Core.scala 209:20]
  assign mul_io_a = a_fromMem ? exmem_result : _a_T; // @[src/main/scala/rv32i/Core.scala 182:8]
  assign mul_io_b = b_fromMem ? exmem_result : _b_T; // @[src/main/scala/rv32i/Core.scala 182:8]
  assign div_clock = clock;
  assign div_reset = reset;
  assign div_io_req_valid = idex_valid & idex_ctrl_isDiv & ~div_io_busy & ~irqTake & _irqTake_T; // @[src/main/scala/rv32i/Core.scala 223:72]
  assign div_io_req_bits_op = exF3[1:0]; // @[src/main/scala/rv32i/Core.scala 224:29]
  assign div_io_req_bits_a = a_fromMem ? exmem_result : _a_T; // @[src/main/scala/rv32i/Core.scala 182:8]
  assign div_io_req_bits_b = b_fromMem ? exmem_result : _b_T; // @[src/main/scala/rv32i/Core.scala 182:8]
  assign div_io_kill = _irqTake_T_1 & (irqTake | illegal | idex_ctrl_ecall | idex_ctrl_ebreak | loadMis | storeMis |
    fetchMis); // @[src/main/scala/rv32i/Core.scala 281:37]
  assign fdecId_io_inst = ifid_valid ? ifid_inst : 32'h13; // @[src/main/scala/rv32i/Core.scala 91:21]
  assign fdecId_io_frm = 3'h0; // @[src/main/scala/rv32i/Core.scala 101:18]
  assign fdecEx_io_inst = idex_inst; // @[src/main/scala/rv32i/Core.scala 213:18]
  assign fdecEx_io_frm = csr_io_frm; // @[src/main/scala/rv32i/Core.scala 214:18]
  assign frf_clock = clock;
  assign frf_reset = reset;
  assign frf_io_rs1 = idInst[19:15]; // @[src/main/scala/rv32i/Core.scala 95:24]
  assign frf_io_rs2 = idInst[24:20]; // @[src/main/scala/rv32i/Core.scala 96:24]
  assign frf_io_rs3 = idInst[31:27]; // @[src/main/scala/rv32i/Core.scala 97:24]
  assign frf_io_we = _wbWrites_T_1 & memwb_fWrite; // @[src/main/scala/rv32i/Core.scala 125:46]
  assign frf_io_waddr = memwb_rd; // @[src/main/scala/rv32i/Core.scala 457:16]
  assign frf_io_wdata = memwb_wdata; // @[src/main/scala/rv32i/Core.scala 458:16]
  assign fpu_clock = clock;
  assign fpu_reset = reset;
  assign fpu_io_req_valid = useFpu & ~fpu_io_busy & _div_io_req_valid_T_3 & _irqTake_T; // @[src/main/scala/rv32i/Core.scala 230:60]
  assign fpu_io_req_bits_op = fdecEx_io_fpuOp; // @[src/main/scala/rv32i/Core.scala 231:22]
  assign fpu_io_req_bits_rm = fdecEx_io_rm; // @[src/main/scala/rv32i/Core.scala 232:22]
  assign fpu_io_req_bits_a = fdecEx_io_intSrc ? a : fa; // @[src/main/scala/rv32i/Core.scala 233:28]
  assign fpu_io_req_bits_b = fb_fromMem ? exmem_result : _fb_T; // @[src/main/scala/rv32i/Core.scala 190:8]
  assign fpu_io_req_bits_c = fc_fromMem ? exmem_result : _fc_T; // @[src/main/scala/rv32i/Core.scala 190:8]
  assign fpu_io_kill = _irqTake_T_1 & (irqTake | illegal | idex_ctrl_ecall | idex_ctrl_ebreak | loadMis | storeMis |
    fetchMis); // @[src/main/scala/rv32i/Core.scala 281:37]
  assign fmisc_io_op = fdecEx_io_miscOp; // @[src/main/scala/rv32i/Core.scala 238:19]
  assign fmisc_io_funct3 = idex_inst[14:12]; // @[src/main/scala/rv32i/Core.scala 176:23]
  assign fmisc_io_a = fa_fromMem ? exmem_result : _fa_T; // @[src/main/scala/rv32i/Core.scala 190:8]
  assign fmisc_io_b = fb_fromMem ? exmem_result : _fb_T; // @[src/main/scala/rv32i/Core.scala 190:8]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 73:22]
      ifid_valid <= 1'h0; // @[src/main/scala/rv32i/Core.scala 73:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (redirect) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        ifid_valid <= 1'h0; // @[src/main/scala/rv32i/Core.scala 344:16]
      end else if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
        ifid_valid <= io_imem_ready;
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 73:22]
      ifid_pc <= 32'h0; // @[src/main/scala/rv32i/Core.scala 73:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          ifid_pc <= _GEN_19;
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 73:22]
      ifid_inst <= 32'h0; // @[src/main/scala/rv32i/Core.scala 73:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          ifid_inst <= _GEN_20;
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_valid <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (redirect) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        idex_valid <= 1'h0; // @[src/main/scala/rv32i/Core.scala 345:16]
      end else if (loadUse) begin // @[src/main/scala/rv32i/Core.scala 346:23]
        idex_valid <= 1'h0; // @[src/main/scala/rv32i/Core.scala 347:16]
      end else begin
        idex_valid <= ifid_valid; // @[src/main/scala/rv32i/Core.scala 357:17]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_pc <= 32'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_pc <= ifid_pc; // @[src/main/scala/rv32i/Core.scala 358:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_inst <= 32'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_inst <= idInst; // @[src/main/scala/rv32i/Core.scala 359:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_rs1 <= 5'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_rs1 <= rs1; // @[src/main/scala/rv32i/Core.scala 360:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_rs2 <= 5'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_rs2 <= rs2; // @[src/main/scala/rv32i/Core.scala 361:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_rs3 <= 5'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_rs3 <= rs3; // @[src/main/scala/rv32i/Core.scala 362:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_rd <= 5'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_rd <= idInst[11:7]; // @[src/main/scala/rv32i/Core.scala 366:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_rs1Val <= 32'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (exStall | memWait) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (a_fromMem) begin // @[src/main/scala/rv32i/Core.scala 182:8]
        idex_rs1Val <= exmem_result;
      end else if (a_fromWb) begin // @[src/main/scala/rv32i/Core.scala 182:35]
        idex_rs1Val <= memwb_wdata;
      end
    end else if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
      if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
        idex_rs1Val <= rs1Val; // @[src/main/scala/rv32i/Core.scala 367:17]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_rs2Val <= 32'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (exStall | memWait) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (b_fromMem) begin // @[src/main/scala/rv32i/Core.scala 182:8]
        idex_rs2Val <= exmem_result;
      end else if (b_fromWb) begin // @[src/main/scala/rv32i/Core.scala 182:35]
        idex_rs2Val <= memwb_wdata;
      end
    end else if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
      if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
        idex_rs2Val <= rs2Val; // @[src/main/scala/rv32i/Core.scala 368:17]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_frs1Val <= 32'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (exStall | memWait) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (fa_fromMem) begin // @[src/main/scala/rv32i/Core.scala 190:8]
        idex_frs1Val <= exmem_result;
      end else if (fa_fromWb) begin // @[src/main/scala/rv32i/Core.scala 190:35]
        idex_frs1Val <= memwb_wdata;
      end
    end else if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
      if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
        idex_frs1Val <= frs1Val; // @[src/main/scala/rv32i/Core.scala 363:18]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_frs2Val <= 32'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (exStall | memWait) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (fb_fromMem) begin // @[src/main/scala/rv32i/Core.scala 190:8]
        idex_frs2Val <= exmem_result;
      end else if (fb_fromWb) begin // @[src/main/scala/rv32i/Core.scala 190:35]
        idex_frs2Val <= memwb_wdata;
      end
    end else if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
      if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
        idex_frs2Val <= frs2Val; // @[src/main/scala/rv32i/Core.scala 364:18]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_frs3Val <= 32'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (exStall | memWait) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (fc_fromMem) begin // @[src/main/scala/rv32i/Core.scala 190:8]
        idex_frs3Val <= exmem_result;
      end else if (fc_fromWb) begin // @[src/main/scala/rv32i/Core.scala 190:35]
        idex_frs3Val <= memwb_wdata;
      end
    end else if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
      if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
        idex_frs3Val <= frs3Val; // @[src/main/scala/rv32i/Core.scala 365:18]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_imm <= 32'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_imm <= immg_io_imm; // @[src/main/scala/rv32i/Core.scala 369:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_aluSrcA <= 2'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_aluSrcA <= idCtrl_aluSrcA; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_aluSrcImm <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_aluSrcImm <= idCtrl_aluSrcImm; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_aluOp <= 4'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_aluOp <= idCtrl_aluOp; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_branch <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_branch <= idCtrl_branch; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_jal <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_jal <= idCtrl_jal; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_jalr <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_jalr <= idCtrl_jalr; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_memRead <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_memRead <= idCtrl_memRead; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_memWrite <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_memWrite <= idCtrl_memWrite; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_memSize <= 2'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_memSize <= idCtrl_memSize; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_memUnsigned <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_memUnsigned <= idCtrl_memUnsigned; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_wbSel <= 2'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_wbSel <= idCtrl_wbSel; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_regWrite <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_regWrite <= idCtrl_regWrite; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_csr <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_csr <= idCtrl_csr; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_ecall <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_ecall <= idCtrl_ecall; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_ebreak <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_ebreak <= idCtrl_ebreak; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_mret <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_mret <= idCtrl_mret; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_illegal <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_illegal <= idCtrl_illegal; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_isMul <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_isMul <= idCtrl_isMul; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_isDiv <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_isDiv <= idCtrl_isDiv; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_usesRs1 <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_usesRs1 <= idCtrl_usesRs1; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_usesRs2 <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_usesRs2 <= idCtrl_usesRs2; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_isF <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_isF <= idCtrl_isF; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_fWrite <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_fWrite <= idCtrl_fWrite; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_usesFrs1 <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_usesFrs1 <= idCtrl_usesFrs1; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_usesFrs2 <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_usesFrs2 <= idCtrl_usesFrs2; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 74:22]
      idex_ctrl_usesFrs3 <= 1'h0; // @[src/main/scala/rv32i/Core.scala 74:22]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (!(redirect)) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
          idex_ctrl_usesFrs3 <= idFma; // @[src/main/scala/rv32i/Core.scala 370:17]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_valid <= 1'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 379:18]
      exmem_valid <= _redirect_T_1; // @[src/main/scala/rv32i/Core.scala 379:32]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_trap <= 1'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_exCommit_T_2 & _irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 380:30]
      exmem_trap <= trapNow; // @[src/main/scala/rv32i/Core.scala 381:23]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_rd <= 5'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_exCommit_T_2 & _irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 380:30]
      exmem_rd <= idex_rd; // @[src/main/scala/rv32i/Core.scala 387:23]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_regWrite <= 1'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_exCommit_T_2 & _irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 380:30]
      exmem_regWrite <= idex_ctrl_regWrite & _exCommit_T; // @[src/main/scala/rv32i/Core.scala 388:23]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_fWrite <= 1'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_exCommit_T_2 & _irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 380:30]
      exmem_fWrite <= idex_ctrl_fWrite & _exCommit_T; // @[src/main/scala/rv32i/Core.scala 389:23]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_result <= 32'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_exCommit_T_2 & _irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 380:30]
      if (idex_ctrl_isF & idex_ctrl_fWrite & ~idex_ctrl_memRead) begin // @[src/main/scala/rv32i/Core.scala 328:41]
        if (useFpu) begin // @[src/main/scala/rv32i/Core.scala 243:20]
          exmem_result <= fpu_io_resp_bits_bits;
        end else begin
          exmem_result <= _fVal_T;
        end
      end else if (idex_ctrl_isF & idex_ctrl_regWrite) begin // @[src/main/scala/rv32i/Core.scala 327:29]
        exmem_result <= fXval; // @[src/main/scala/rv32i/Core.scala 327:40]
      end else begin
        exmem_result <= _GEN_14;
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_memRead <= 1'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_exCommit_T_2 & _irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 380:30]
      exmem_memRead <= idex_ctrl_memRead & _exCommit_T; // @[src/main/scala/rv32i/Core.scala 392:23]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_memWrite <= 1'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_exCommit_T_2 & _irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 380:30]
      exmem_memWrite <= idex_ctrl_memWrite & _exCommit_T; // @[src/main/scala/rv32i/Core.scala 393:23]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_memSize <= 2'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_exCommit_T_2 & _irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 380:30]
      exmem_memSize <= idex_ctrl_memSize; // @[src/main/scala/rv32i/Core.scala 394:23]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_memUnsigned <= 1'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_exCommit_T_2 & _irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 380:30]
      exmem_memUnsigned <= idex_ctrl_memUnsigned; // @[src/main/scala/rv32i/Core.scala 395:23]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_addr <= 32'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_exCommit_T_2 & _irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 380:30]
      exmem_addr <= alu_io_y; // @[src/main/scala/rv32i/Core.scala 396:23]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 75:22]
      exmem_storeData <= 32'h0; // @[src/main/scala/rv32i/Core.scala 75:22]
    end else if (_exCommit_T_2 & _irqTake_T) begin // @[src/main/scala/rv32i/Core.scala 380:30]
      if (idex_ctrl_isF) begin // @[src/main/scala/rv32i/Core.scala 397:29]
        if (fb_fromMem) begin // @[src/main/scala/rv32i/Core.scala 190:8]
          exmem_storeData <= exmem_result;
        end else begin
          exmem_storeData <= _fb_T;
        end
      end else if (b_fromMem) begin // @[src/main/scala/rv32i/Core.scala 182:8]
        exmem_storeData <= exmem_result;
      end else begin
        exmem_storeData <= _b_T;
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 76:22]
      memwb_valid <= 1'h0; // @[src/main/scala/rv32i/Core.scala 76:22]
    end else begin
      memwb_valid <= exmem_valid & _irqTake_T; // @[src/main/scala/rv32i/Core.scala 432:18]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 76:22]
      memwb_trap <= 1'h0; // @[src/main/scala/rv32i/Core.scala 76:22]
    end else begin
      memwb_trap <= exmem_trap; // @[src/main/scala/rv32i/Core.scala 433:18]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 76:22]
      memwb_rd <= 5'h0; // @[src/main/scala/rv32i/Core.scala 76:22]
    end else begin
      memwb_rd <= exmem_rd; // @[src/main/scala/rv32i/Core.scala 439:18]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 76:22]
      memwb_regWrite <= 1'h0; // @[src/main/scala/rv32i/Core.scala 76:22]
    end else begin
      memwb_regWrite <= exmem_regWrite; // @[src/main/scala/rv32i/Core.scala 440:18]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 76:22]
      memwb_fWrite <= 1'h0; // @[src/main/scala/rv32i/Core.scala 76:22]
    end else begin
      memwb_fWrite <= exmem_fWrite; // @[src/main/scala/rv32i/Core.scala 441:18]
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 76:22]
      memwb_wdata <= 32'h0; // @[src/main/scala/rv32i/Core.scala 76:22]
    end else if (exmem_memRead) begin // @[src/main/scala/rv32i/Core.scala 443:24]
      if (_T_36) begin // @[src/main/scala/rv32i/Core.scala 427:16]
        if (exmem_memUnsigned) begin // @[src/main/scala/rv32i/Core.scala 428:30]
          memwb_wdata <= _loadData_T;
        end else begin
          memwb_wdata <= _loadData_T_3;
        end
      end else if (_T_37) begin // @[src/main/scala/rv32i/Core.scala 427:16]
        memwb_wdata <= _loadData_T_9; // @[src/main/scala/rv32i/Core.scala 429:24]
      end else begin
        memwb_wdata <= io_dmem_rdata; // @[src/main/scala/rv32i/Core.scala 426:29]
      end
    end else begin
      memwb_wdata <= exmem_result;
    end
    if (reset) begin // @[src/main/scala/rv32i/Core.scala 81:24]
      fetchPc <= 32'h0; // @[src/main/scala/rv32i/Core.scala 81:24]
    end else if (!(exStall | memWait)) begin // @[src/main/scala/rv32i/Core.scala 333:28]
      if (redirect) begin // @[src/main/scala/rv32i/Core.scala 342:24]
        if (trapNow) begin // @[src/main/scala/rv32i/Core.scala 313:19]
          fetchPc <= csr_io_mtvecBase;
        end else begin
          fetchPc <= _nextPc_T_1;
        end
      end else if (!(loadUse)) begin // @[src/main/scala/rv32i/Core.scala 346:23]
        fetchPc <= _GEN_17;
      end
    end
    `ifndef SYNTHESIS
    `ifdef PRINTF_COND
      if (`PRINTF_COND) begin
    `endif
        if (~reset & ~(fetchPc[1:0] == 2'h0)) begin
          $fwrite(32'h80000002,
            "Assertion failed: fetch pc must stay 4-byte aligned\n    at Core.scala:482 assert(fetchPc(1, 0) === 0.U, \"fetch pc must stay 4-byte aligned\")\n"
            ); // @[src/main/scala/rv32i/Core.scala 482:9]
        end
    `ifdef PRINTF_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef STOP_COND
      if (`STOP_COND) begin
    `endif
        if (~(fetchPc[1:0] == 2'h0) & ~reset) begin
          $fatal; // @[src/main/scala/rv32i/Core.scala 482:9]
        end
    `ifdef STOP_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef PRINTF_COND
      if (`PRINTF_COND) begin
    `endif
        if (_T_43 & ~(~(io_dmem_we & io_dmem_re))) begin
          $fwrite(32'h80000002,
            "Assertion failed: simultaneous load and store\n    at Core.scala:483 assert(!(io.dmem.we && io.dmem.re), \"simultaneous load and store\")\n"
            ); // @[src/main/scala/rv32i/Core.scala 483:9]
        end
    `ifdef PRINTF_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef STOP_COND
      if (`STOP_COND) begin
    `endif
        if (~(~(io_dmem_we & io_dmem_re)) & _T_43) begin
          $fatal; // @[src/main/scala/rv32i/Core.scala 483:9]
        end
    `ifdef STOP_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef PRINTF_COND
      if (`PRINTF_COND) begin
    `endif
        if (_T_43 & ~(~(exmem_valid & exmem_trap & (_memWait_T | exmem_regWrite | exmem_fWrite)))) begin
          $fwrite(32'h80000002,
            "Assertion failed: trapping instruction accesses memory or writes a register\n    at Core.scala:484 assert(!(exmem.valid && exmem.trap && (exmem.memRead || exmem.memWrite || exmem.regWrite || exmem.fWrite)),\n"
            ); // @[src/main/scala/rv32i/Core.scala 484:9]
        end
    `ifdef PRINTF_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef STOP_COND
      if (`STOP_COND) begin
    `endif
        if (~(~(exmem_valid & exmem_trap & (_memWait_T | exmem_regWrite | exmem_fWrite))) & _T_43) begin
          $fatal; // @[src/main/scala/rv32i/Core.scala 484:9]
        end
    `ifdef STOP_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef PRINTF_COND
      if (`PRINTF_COND) begin
    `endif
        if (_T_43 & ~(~(idex_valid & exmem_valid & exmem_memRead & exmem_regWrite & exmem_rd != 5'h0 & _T_68))) begin
          $fwrite(32'h80000002,
            "Assertion failed: load-use hazard reached EX (missing stall)\n    at Core.scala:486 assert(!(exValid && exmem.valid && exmem.memRead && exmem.regWrite && exmem.rd =/= 0.U &&\n"
            ); // @[src/main/scala/rv32i/Core.scala 486:9]
        end
    `ifdef PRINTF_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef STOP_COND
      if (`STOP_COND) begin
    `endif
        if (~(~(idex_valid & exmem_valid & exmem_memRead & exmem_regWrite & exmem_rd != 5'h0 & _T_68)) & _T_43) begin
          $fatal; // @[src/main/scala/rv32i/Core.scala 486:9]
        end
    `ifdef STOP_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef PRINTF_COND
      if (`PRINTF_COND) begin
    `endif
        if (_T_43 & ~(~(_T_60 & exmem_fWrite & _T_84))) begin
          $fwrite(32'h80000002,
            "Assertion failed: FLW load-use hazard reached EX (missing stall)\n    at Core.scala:489 assert(!(exValid && exmem.valid && exmem.memRead && exmem.fWrite &&\n"
            ); // @[src/main/scala/rv32i/Core.scala 489:9]
        end
    `ifdef PRINTF_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef STOP_COND
      if (`STOP_COND) begin
    `endif
        if (~(~(_T_60 & exmem_fWrite & _T_84)) & _T_43) begin
          $fatal; // @[src/main/scala/rv32i/Core.scala 489:9]
        end
    `ifdef STOP_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef PRINTF_COND
      if (`PRINTF_COND) begin
    `endif
        if (_T_43 & ~(~(exStall & trapNow))) begin
          $fwrite(32'h80000002,
            "Assertion failed: a division or an FPU operation cannot trap\n    at Core.scala:492 assert(!(exStall && trapNow), \"a division or an FPU operation cannot trap\")\n"
            ); // @[src/main/scala/rv32i/Core.scala 492:9]
        end
    `ifdef PRINTF_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef STOP_COND
      if (`STOP_COND) begin
    `endif
        if (~(~(exStall & trapNow)) & _T_43) begin
          $fatal; // @[src/main/scala/rv32i/Core.scala 492:9]
        end
    `ifdef STOP_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef PRINTF_COND
      if (`PRINTF_COND) begin
    `endif
        if (_T_43 & ~(~(csr_io_commit & ~idex_valid))) begin
          $fwrite(32'h80000002,
            "Assertion failed: bubble committed\n    at Core.scala:493 assert(!(csr.io.commit && !exValid), \"bubble committed\")\n"
            ); // @[src/main/scala/rv32i/Core.scala 493:9]
        end
    `ifdef PRINTF_COND
      end
    `endif
    `endif // SYNTHESIS
    `ifndef SYNTHESIS
    `ifdef STOP_COND
      if (`STOP_COND) begin
    `endif
        if (~(~(csr_io_commit & ~idex_valid)) & _T_43) begin
          $fatal; // @[src/main/scala/rv32i/Core.scala 493:9]
        end
    `ifdef STOP_COND
      end
    `endif
    `endif // SYNTHESIS
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  ifid_valid = _RAND_0[0:0];
  _RAND_1 = {1{`RANDOM}};
  ifid_pc = _RAND_1[31:0];
  _RAND_2 = {1{`RANDOM}};
  ifid_inst = _RAND_2[31:0];
  _RAND_3 = {1{`RANDOM}};
  idex_valid = _RAND_3[0:0];
  _RAND_4 = {1{`RANDOM}};
  idex_pc = _RAND_4[31:0];
  _RAND_5 = {1{`RANDOM}};
  idex_inst = _RAND_5[31:0];
  _RAND_6 = {1{`RANDOM}};
  idex_rs1 = _RAND_6[4:0];
  _RAND_7 = {1{`RANDOM}};
  idex_rs2 = _RAND_7[4:0];
  _RAND_8 = {1{`RANDOM}};
  idex_rs3 = _RAND_8[4:0];
  _RAND_9 = {1{`RANDOM}};
  idex_rd = _RAND_9[4:0];
  _RAND_10 = {1{`RANDOM}};
  idex_rs1Val = _RAND_10[31:0];
  _RAND_11 = {1{`RANDOM}};
  idex_rs2Val = _RAND_11[31:0];
  _RAND_12 = {1{`RANDOM}};
  idex_frs1Val = _RAND_12[31:0];
  _RAND_13 = {1{`RANDOM}};
  idex_frs2Val = _RAND_13[31:0];
  _RAND_14 = {1{`RANDOM}};
  idex_frs3Val = _RAND_14[31:0];
  _RAND_15 = {1{`RANDOM}};
  idex_imm = _RAND_15[31:0];
  _RAND_16 = {1{`RANDOM}};
  idex_ctrl_aluSrcA = _RAND_16[1:0];
  _RAND_17 = {1{`RANDOM}};
  idex_ctrl_aluSrcImm = _RAND_17[0:0];
  _RAND_18 = {1{`RANDOM}};
  idex_ctrl_aluOp = _RAND_18[3:0];
  _RAND_19 = {1{`RANDOM}};
  idex_ctrl_branch = _RAND_19[0:0];
  _RAND_20 = {1{`RANDOM}};
  idex_ctrl_jal = _RAND_20[0:0];
  _RAND_21 = {1{`RANDOM}};
  idex_ctrl_jalr = _RAND_21[0:0];
  _RAND_22 = {1{`RANDOM}};
  idex_ctrl_memRead = _RAND_22[0:0];
  _RAND_23 = {1{`RANDOM}};
  idex_ctrl_memWrite = _RAND_23[0:0];
  _RAND_24 = {1{`RANDOM}};
  idex_ctrl_memSize = _RAND_24[1:0];
  _RAND_25 = {1{`RANDOM}};
  idex_ctrl_memUnsigned = _RAND_25[0:0];
  _RAND_26 = {1{`RANDOM}};
  idex_ctrl_wbSel = _RAND_26[1:0];
  _RAND_27 = {1{`RANDOM}};
  idex_ctrl_regWrite = _RAND_27[0:0];
  _RAND_28 = {1{`RANDOM}};
  idex_ctrl_csr = _RAND_28[0:0];
  _RAND_29 = {1{`RANDOM}};
  idex_ctrl_ecall = _RAND_29[0:0];
  _RAND_30 = {1{`RANDOM}};
  idex_ctrl_ebreak = _RAND_30[0:0];
  _RAND_31 = {1{`RANDOM}};
  idex_ctrl_mret = _RAND_31[0:0];
  _RAND_32 = {1{`RANDOM}};
  idex_ctrl_illegal = _RAND_32[0:0];
  _RAND_33 = {1{`RANDOM}};
  idex_ctrl_isMul = _RAND_33[0:0];
  _RAND_34 = {1{`RANDOM}};
  idex_ctrl_isDiv = _RAND_34[0:0];
  _RAND_35 = {1{`RANDOM}};
  idex_ctrl_usesRs1 = _RAND_35[0:0];
  _RAND_36 = {1{`RANDOM}};
  idex_ctrl_usesRs2 = _RAND_36[0:0];
  _RAND_37 = {1{`RANDOM}};
  idex_ctrl_isF = _RAND_37[0:0];
  _RAND_38 = {1{`RANDOM}};
  idex_ctrl_fWrite = _RAND_38[0:0];
  _RAND_39 = {1{`RANDOM}};
  idex_ctrl_usesFrs1 = _RAND_39[0:0];
  _RAND_40 = {1{`RANDOM}};
  idex_ctrl_usesFrs2 = _RAND_40[0:0];
  _RAND_41 = {1{`RANDOM}};
  idex_ctrl_usesFrs3 = _RAND_41[0:0];
  _RAND_42 = {1{`RANDOM}};
  exmem_valid = _RAND_42[0:0];
  _RAND_43 = {1{`RANDOM}};
  exmem_trap = _RAND_43[0:0];
  _RAND_44 = {1{`RANDOM}};
  exmem_rd = _RAND_44[4:0];
  _RAND_45 = {1{`RANDOM}};
  exmem_regWrite = _RAND_45[0:0];
  _RAND_46 = {1{`RANDOM}};
  exmem_fWrite = _RAND_46[0:0];
  _RAND_47 = {1{`RANDOM}};
  exmem_result = _RAND_47[31:0];
  _RAND_48 = {1{`RANDOM}};
  exmem_memRead = _RAND_48[0:0];
  _RAND_49 = {1{`RANDOM}};
  exmem_memWrite = _RAND_49[0:0];
  _RAND_50 = {1{`RANDOM}};
  exmem_memSize = _RAND_50[1:0];
  _RAND_51 = {1{`RANDOM}};
  exmem_memUnsigned = _RAND_51[0:0];
  _RAND_52 = {1{`RANDOM}};
  exmem_addr = _RAND_52[31:0];
  _RAND_53 = {1{`RANDOM}};
  exmem_storeData = _RAND_53[31:0];
  _RAND_54 = {1{`RANDOM}};
  memwb_valid = _RAND_54[0:0];
  _RAND_55 = {1{`RANDOM}};
  memwb_trap = _RAND_55[0:0];
  _RAND_56 = {1{`RANDOM}};
  memwb_rd = _RAND_56[4:0];
  _RAND_57 = {1{`RANDOM}};
  memwb_regWrite = _RAND_57[0:0];
  _RAND_58 = {1{`RANDOM}};
  memwb_fWrite = _RAND_58[0:0];
  _RAND_59 = {1{`RANDOM}};
  memwb_wdata = _RAND_59[31:0];
  _RAND_60 = {1{`RANDOM}};
  fetchPc = _RAND_60[31:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module Clint(
  input         clock,
  input         reset,
  input  [15:0] io_reg, // @[src/main/scala/rv32i/IceSugarPro.scala 46:14]
  input         io_we, // @[src/main/scala/rv32i/IceSugarPro.scala 46:14]
  input  [31:0] io_wdata, // @[src/main/scala/rv32i/IceSugarPro.scala 46:14]
  input  [3:0]  io_wstrb, // @[src/main/scala/rv32i/IceSugarPro.scala 46:14]
  output [31:0] io_rdata, // @[src/main/scala/rv32i/IceSugarPro.scala 46:14]
  output        io_mtip // @[src/main/scala/rv32i/IceSugarPro.scala 46:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [63:0] _RAND_0;
  reg [63:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
`endif // RANDOMIZE_REG_INIT
  reg [63:0] mtime; // @[src/main/scala/rv32i/IceSugarPro.scala 55:25]
  reg [63:0] mtimecmp; // @[src/main/scala/rv32i/IceSugarPro.scala 56:25]
  reg [4:0] pre; // @[src/main/scala/rv32i/IceSugarPro.scala 57:43]
  wire  step = pre == 5'h18; // @[src/main/scala/rv32i/IceSugarPro.scala 58:28]
  wire [4:0] _pre_T_1 = pre + 5'h1; // @[src/main/scala/rv32i/IceSugarPro.scala 59:42]
  wire [63:0] _mtimeNext_T_1 = mtime + 64'h1; // @[src/main/scala/rv32i/IceSugarPro.scala 60:35]
  wire [63:0] mtimeNext = step ? _mtimeNext_T_1 : mtime; // @[src/main/scala/rv32i/IceSugarPro.scala 60:22]
  wire  _T = 16'h4000 == io_reg; // @[src/main/scala/rv32i/IceSugarPro.scala 66:20]
  wire [7:0] _mtimecmp_T_6 = io_wstrb[3] ? io_wdata[31:24] : mtimecmp[31:24]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtimecmp_T_10 = io_wstrb[2] ? io_wdata[23:16] : mtimecmp[23:16]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtimecmp_T_14 = io_wstrb[1] ? io_wdata[15:8] : mtimecmp[15:8]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtimecmp_T_18 = io_wstrb[0] ? io_wdata[7:0] : mtimecmp[7:0]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [63:0] _mtimecmp_T_20 = {mtimecmp[63:32],_mtimecmp_T_6,_mtimecmp_T_10,_mtimecmp_T_14,_mtimecmp_T_18}; // @[src/main/scala/rv32i/IceSugarPro.scala 67:41]
  wire  _T_1 = 16'h4004 == io_reg; // @[src/main/scala/rv32i/IceSugarPro.scala 66:20]
  wire [7:0] _mtimecmp_T_25 = io_wstrb[3] ? io_wdata[31:24] : mtimecmp[63:56]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtimecmp_T_29 = io_wstrb[2] ? io_wdata[23:16] : mtimecmp[55:48]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtimecmp_T_33 = io_wstrb[1] ? io_wdata[15:8] : mtimecmp[47:40]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtimecmp_T_37 = io_wstrb[0] ? io_wdata[7:0] : mtimecmp[39:32]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [63:0] _mtimecmp_T_40 = {_mtimecmp_T_25,_mtimecmp_T_29,_mtimecmp_T_33,_mtimecmp_T_37,mtimecmp[31:0]}; // @[src/main/scala/rv32i/IceSugarPro.scala 68:41]
  wire  _T_2 = 16'hbff8 == io_reg; // @[src/main/scala/rv32i/IceSugarPro.scala 66:20]
  wire [7:0] _mtime_T_5 = io_wstrb[3] ? io_wdata[31:24] : mtime[31:24]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtime_T_9 = io_wstrb[2] ? io_wdata[23:16] : mtime[23:16]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtime_T_13 = io_wstrb[1] ? io_wdata[15:8] : mtime[15:8]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtime_T_17 = io_wstrb[0] ? io_wdata[7:0] : mtime[7:0]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [63:0] _mtime_T_19 = {mtimeNext[63:32],_mtime_T_5,_mtime_T_9,_mtime_T_13,_mtime_T_17}; // @[src/main/scala/rv32i/IceSugarPro.scala 69:38]
  wire  _T_3 = 16'hbffc == io_reg; // @[src/main/scala/rv32i/IceSugarPro.scala 66:20]
  wire [7:0] _mtime_T_24 = io_wstrb[3] ? io_wdata[31:24] : mtime[63:56]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtime_T_28 = io_wstrb[2] ? io_wdata[23:16] : mtime[55:48]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtime_T_32 = io_wstrb[1] ? io_wdata[15:8] : mtime[47:40]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [7:0] _mtime_T_36 = io_wstrb[0] ? io_wdata[7:0] : mtime[39:32]; // @[src/main/scala/rv32i/IceSugarPro.scala 63:36]
  wire [63:0] _mtime_T_39 = {_mtime_T_24,_mtime_T_28,_mtime_T_32,_mtime_T_36,mtimeNext[31:0]}; // @[src/main/scala/rv32i/IceSugarPro.scala 70:38]
  wire [63:0] _GEN_0 = 16'hbffc == io_reg ? _mtime_T_39 : mtimeNext; // @[src/main/scala/rv32i/IceSugarPro.scala 66:20 70:32 64:9]
  wire [63:0] _GEN_1 = 16'hbff8 == io_reg ? _mtime_T_19 : _GEN_0; // @[src/main/scala/rv32i/IceSugarPro.scala 66:20 69:32]
  wire [31:0] _io_rdata_T_5 = _T ? mtimecmp[31:0] : 32'h0; // @[src/main/scala/rv32i/IceSugarPro.scala 73:37]
  wire [31:0] _io_rdata_T_7 = _T_1 ? mtimecmp[63:32] : _io_rdata_T_5; // @[src/main/scala/rv32i/IceSugarPro.scala 73:37]
  wire [31:0] _io_rdata_T_9 = _T_2 ? mtime[31:0] : _io_rdata_T_7; // @[src/main/scala/rv32i/IceSugarPro.scala 73:37]
  reg  io_mtip_REG; // @[src/main/scala/rv32i/IceSugarPro.scala 76:21]
  assign io_rdata = _T_3 ? mtime[63:32] : _io_rdata_T_9; // @[src/main/scala/rv32i/IceSugarPro.scala 73:37]
  assign io_mtip = io_mtip_REG; // @[src/main/scala/rv32i/IceSugarPro.scala 76:11]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/IceSugarPro.scala 55:25]
      mtime <= 64'h0; // @[src/main/scala/rv32i/IceSugarPro.scala 55:25]
    end else if (io_we) begin // @[src/main/scala/rv32i/IceSugarPro.scala 65:15]
      if (16'h4000 == io_reg) begin // @[src/main/scala/rv32i/IceSugarPro.scala 66:20]
        mtime <= mtimeNext; // @[src/main/scala/rv32i/IceSugarPro.scala 64:9]
      end else if (16'h4004 == io_reg) begin // @[src/main/scala/rv32i/IceSugarPro.scala 66:20]
        mtime <= mtimeNext; // @[src/main/scala/rv32i/IceSugarPro.scala 64:9]
      end else begin
        mtime <= _GEN_1;
      end
    end else begin
      mtime <= mtimeNext; // @[src/main/scala/rv32i/IceSugarPro.scala 64:9]
    end
    if (reset) begin // @[src/main/scala/rv32i/IceSugarPro.scala 56:25]
      mtimecmp <= 64'hffffffffffffffff; // @[src/main/scala/rv32i/IceSugarPro.scala 56:25]
    end else if (io_we) begin // @[src/main/scala/rv32i/IceSugarPro.scala 65:15]
      if (16'h4000 == io_reg) begin // @[src/main/scala/rv32i/IceSugarPro.scala 66:20]
        mtimecmp <= _mtimecmp_T_20; // @[src/main/scala/rv32i/IceSugarPro.scala 67:35]
      end else if (16'h4004 == io_reg) begin // @[src/main/scala/rv32i/IceSugarPro.scala 66:20]
        mtimecmp <= _mtimecmp_T_40; // @[src/main/scala/rv32i/IceSugarPro.scala 68:35]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/IceSugarPro.scala 57:43]
      pre <= 5'h0; // @[src/main/scala/rv32i/IceSugarPro.scala 57:43]
    end else if (step) begin // @[src/main/scala/rv32i/IceSugarPro.scala 59:28]
      pre <= 5'h0;
    end else begin
      pre <= _pre_T_1;
    end
    if (reset) begin // @[src/main/scala/rv32i/IceSugarPro.scala 76:21]
      io_mtip_REG <= 1'h0; // @[src/main/scala/rv32i/IceSugarPro.scala 76:21]
    end else begin
      io_mtip_REG <= mtime >= mtimecmp; // @[src/main/scala/rv32i/IceSugarPro.scala 76:21]
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {2{`RANDOM}};
  mtime = _RAND_0[63:0];
  _RAND_1 = {2{`RANDOM}};
  mtimecmp = _RAND_1[63:0];
  _RAND_2 = {1{`RANDOM}};
  pre = _RAND_2[4:0];
  _RAND_3 = {1{`RANDOM}};
  io_mtip_REG = _RAND_3[0:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module SdramCtrl(
  input         clock,
  input         reset,
  input         io_req_valid, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  input         io_req_write, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  input  [24:0] io_req_addr, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  input  [31:0] io_req_wdata, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  input  [3:0]  io_req_wstrb, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output        io_req_rword, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output [1:0]  io_req_rindex, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output [31:0] io_req_rdata, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output        io_req_done, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output [12:0] io_pins_a, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output [1:0]  io_pins_ba, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output        io_pins_csN, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output        io_pins_rasN, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output        io_pins_casN, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output        io_pins_weN, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output [1:0]  io_pins_dqm, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output [15:0] io_pins_dqOut, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  output        io_pins_dqOe, // @[src/main/scala/rv32i/Sdram.scala 57:14]
  input  [15:0] io_pins_dqIn // @[src/main/scala/rv32i/Sdram.scala 57:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
  reg [31:0] _RAND_9;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
  reg [31:0] _RAND_12;
  reg [31:0] _RAND_13;
  reg [31:0] _RAND_14;
  reg [31:0] _RAND_15;
  reg [31:0] _RAND_16;
  reg [31:0] _RAND_17;
`endif // RANDOMIZE_REG_INIT
  reg [3:0] cmd; // @[src/main/scala/rv32i/Sdram.scala 65:22]
  reg [12:0] aR; // @[src/main/scala/rv32i/Sdram.scala 66:22]
  reg [1:0] baR; // @[src/main/scala/rv32i/Sdram.scala 67:22]
  reg [1:0] dqmR; // @[src/main/scala/rv32i/Sdram.scala 68:22]
  reg [15:0] dqOut; // @[src/main/scala/rv32i/Sdram.scala 69:22]
  reg  dqOe; // @[src/main/scala/rv32i/Sdram.scala 70:22]
  reg [15:0] dqInR; // @[src/main/scala/rv32i/Sdram.scala 71:22]
  reg [3:0] state; // @[src/main/scala/rv32i/Sdram.scala 77:22]
  reg [15:0] count; // @[src/main/scala/rv32i/Sdram.scala 78:22]
  reg [3:0] after; // @[src/main/scala/rv32i/Sdram.scala 79:22]
  reg [3:0] refs; // @[src/main/scala/rv32i/Sdram.scala 80:22]
  reg [7:0] refreshCnt; // @[src/main/scala/rv32i/Sdram.scala 83:27]
  reg  refreshDue; // @[src/main/scala/rv32i/Sdram.scala 84:27]
  wire [7:0] _refreshCnt_T_1 = refreshCnt - 8'h1; // @[src/main/scala/rv32i/Sdram.scala 85:120]
  wire  _GEN_1 = refreshCnt == 8'h0 | refreshDue; // @[src/main/scala/rv32i/Sdram.scala 84:27 85:{28,71}]
  reg [24:0] addr; // @[src/main/scala/rv32i/Sdram.scala 88:18]
  reg [31:0] wdata; // @[src/main/scala/rv32i/Sdram.scala 89:18]
  reg [3:0] wstrb; // @[src/main/scala/rv32i/Sdram.scala 90:18]
  wire [8:0] col = addr[9:1]; // @[src/main/scala/rv32i/Sdram.scala 91:19]
  wire [1:0] bank = addr[11:10]; // @[src/main/scala/rv32i/Sdram.scala 92:19]
  wire [12:0] row = addr[24:12]; // @[src/main/scala/rv32i/Sdram.scala 93:19]
  reg [3:0] rdCount; // @[src/main/scala/rv32i/Sdram.scala 103:24]
  reg [15:0] lowHalf; // @[src/main/scala/rv32i/Sdram.scala 104:20]
  wire  _T_2 = count == 16'h0; // @[src/main/scala/rv32i/Sdram.scala 108:18]
  wire [15:0] _count_T_1 = count - 16'h1; // @[src/main/scala/rv32i/Sdram.scala 108:76]
  wire [15:0] _GEN_3 = count == 16'h0 ? count : _count_T_1; // @[src/main/scala/rv32i/Sdram.scala 108:27 78:22 108:67]
  wire [3:0] _refs_T_1 = refs + 4'h1; // @[src/main/scala/rv32i/Sdram.scala 117:20]
  wire [3:0] _T_6 = refs == 4'h7 ? 4'h3 : 4'h2; // @[src/main/scala/rv32i/Sdram.scala 118:22]
  wire [3:0] _state_T = io_req_write ? 4'h9 : 4'h6; // @[src/main/scala/rv32i/Sdram.scala 131:21]
  wire [24:0] _GEN_4 = io_req_valid ? io_req_addr : addr; // @[src/main/scala/rv32i/Sdram.scala 129:32 130:14 88:18]
  wire [31:0] _GEN_5 = io_req_valid ? io_req_wdata : wdata; // @[src/main/scala/rv32i/Sdram.scala 129:32 130:36 89:18]
  wire [3:0] _GEN_6 = io_req_valid ? io_req_wstrb : wstrb; // @[src/main/scala/rv32i/Sdram.scala 129:32 130:59 90:18]
  wire [3:0] _GEN_7 = io_req_valid ? _state_T : state; // @[src/main/scala/rv32i/Sdram.scala 129:32 131:15 77:22]
  wire  _GEN_8 = refreshDue ? 1'h0 : _GEN_1; // @[src/main/scala/rv32i/Sdram.scala 125:24 126:20]
  wire [3:0] _GEN_9 = refreshDue ? 4'h1 : 4'h7; // @[src/main/scala/rv32i/Sdram.scala 125:24 127:13 72:7]
  wire [15:0] _GEN_10 = refreshDue ? 16'h2 : count; // @[src/main/scala/rv32i/Sdram.scala 125:24 101:60 78:22]
  wire [3:0] _GEN_11 = refreshDue ? 4'h4 : after; // @[src/main/scala/rv32i/Sdram.scala 125:24 101:80 79:22]
  wire [3:0] _GEN_12 = refreshDue ? 4'hc : _GEN_7; // @[src/main/scala/rv32i/Sdram.scala 125:24 101:95]
  wire [24:0] _GEN_13 = refreshDue ? addr : _GEN_4; // @[src/main/scala/rv32i/Sdram.scala 125:24 88:18]
  wire [31:0] _GEN_14 = refreshDue ? wdata : _GEN_5; // @[src/main/scala/rv32i/Sdram.scala 125:24 89:18]
  wire [3:0] _GEN_15 = refreshDue ? wstrb : _GEN_6; // @[src/main/scala/rv32i/Sdram.scala 125:24 90:18]
  wire [12:0] _aR_T_1 = {4'h2,col[8:3],3'h0}; // @[src/main/scala/rv32i/Sdram.scala 139:45]
  wire [3:0] _rdCount_T_1 = rdCount + 4'h1; // @[src/main/scala/rv32i/Sdram.scala 146:26]
  wire [3:0] k = rdCount - 4'h2; // @[src/main/scala/rv32i/Sdram.scala 148:23]
  wire  inBurst = rdCount >= 4'h2 & rdCount < 4'ha; // @[src/main/scala/rv32i/Sdram.scala 149:52]
  wire [15:0] _GEN_16 = inBurst & ~k[0] ? dqInR : lowHalf; // @[src/main/scala/rv32i/Sdram.scala 104:20 150:{30,40}]
  wire  _T_16 = inBurst & k[0]; // @[src/main/scala/rv32i/Sdram.scala 151:20]
  wire [31:0] _io_req_rdata_T = {dqInR,lowHalf}; // @[src/main/scala/rv32i/Sdram.scala 154:29]
  wire [1:0] _GEN_18 = inBurst & k[0] ? k[2:1] : 2'h0; // @[src/main/scala/rv32i/Sdram.scala 151:29 153:23 97:17]
  wire [31:0] _GEN_19 = inBurst & k[0] ? _io_req_rdata_T : 32'h0; // @[src/main/scala/rv32i/Sdram.scala 151:29 154:23 98:17]
  wire  _T_17 = rdCount == 4'h9; // @[src/main/scala/rv32i/Sdram.scala 156:20]
  wire [3:0] _GEN_21 = rdCount == 4'h9 ? 4'h4 : state; // @[src/main/scala/rv32i/Sdram.scala 156:49 158:15 77:22]
  wire [12:0] _aR_T_3 = {4'h0,col[8:1],1'h0}; // @[src/main/scala/rv32i/Sdram.scala 166:46]
  wire [1:0] _dqmR_T_1 = ~wstrb[1:0]; // @[src/main/scala/rv32i/Sdram.scala 167:54]
  wire [12:0] _aR_T_5 = {4'h2,col[8:1],1'h1}; // @[src/main/scala/rv32i/Sdram.scala 171:46]
  wire [1:0] _dqmR_T_3 = ~wstrb[3:2]; // @[src/main/scala/rv32i/Sdram.scala 172:55]
  wire [3:0] _GEN_22 = _T_2 ? after : state; // @[src/main/scala/rv32i/Sdram.scala 177:{27,35} 77:22]
  wire [3:0] _GEN_24 = 4'hc == state ? _GEN_22 : state; // @[src/main/scala/rv32i/Sdram.scala 106:17 77:22]
  wire [15:0] _GEN_25 = 4'hc == state ? _GEN_3 : count; // @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
  wire [3:0] _GEN_26 = 4'hb == state ? 4'h4 : 4'h7; // @[src/main/scala/rv32i/Sdram.scala 106:17 171:11 72:7]
  wire [1:0] _GEN_27 = 4'hb == state ? bank : baR; // @[src/main/scala/rv32i/Sdram.scala 106:17 171:28 67:22]
  wire [12:0] _GEN_28 = 4'hb == state ? _aR_T_5 : aR; // @[src/main/scala/rv32i/Sdram.scala 106:17 171:40 66:22]
  wire [15:0] _GEN_29 = 4'hb == state ? wdata[31:16] : dqOut; // @[src/main/scala/rv32i/Sdram.scala 106:17 172:13 69:22]
  wire [1:0] _GEN_31 = 4'hb == state ? _dqmR_T_3 : 2'h3; // @[src/main/scala/rv32i/Sdram.scala 106:17 172:52 74:8]
  wire [15:0] _GEN_32 = 4'hb == state ? 16'h3 : _GEN_25; // @[src/main/scala/rv32i/Sdram.scala 106:17 101:60]
  wire [3:0] _GEN_33 = 4'hb == state ? 4'h4 : after; // @[src/main/scala/rv32i/Sdram.scala 106:17 101:80 79:22]
  wire [3:0] _GEN_34 = 4'hb == state ? 4'hc : _GEN_24; // @[src/main/scala/rv32i/Sdram.scala 106:17 101:95]
  wire [3:0] _GEN_35 = 4'ha == state ? 4'h4 : _GEN_26; // @[src/main/scala/rv32i/Sdram.scala 106:17 166:11]
  wire [1:0] _GEN_36 = 4'ha == state ? bank : _GEN_27; // @[src/main/scala/rv32i/Sdram.scala 106:17 166:28]
  wire [12:0] _GEN_37 = 4'ha == state ? _aR_T_3 : _GEN_28; // @[src/main/scala/rv32i/Sdram.scala 106:17 166:40]
  wire [15:0] _GEN_38 = 4'ha == state ? wdata[15:0] : _GEN_29; // @[src/main/scala/rv32i/Sdram.scala 106:17 167:13]
  wire  _GEN_39 = 4'ha == state | 4'hb == state; // @[src/main/scala/rv32i/Sdram.scala 106:17 167:35]
  wire [1:0] _GEN_40 = 4'ha == state ? _dqmR_T_1 : _GEN_31; // @[src/main/scala/rv32i/Sdram.scala 106:17 167:51]
  wire [3:0] _GEN_41 = 4'ha == state ? 4'hb : _GEN_34; // @[src/main/scala/rv32i/Sdram.scala 106:17 168:13]
  wire  _GEN_42 = 4'ha == state ? 1'h0 : 4'hb == state; // @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
  wire [15:0] _GEN_43 = 4'ha == state ? count : _GEN_32; // @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
  wire [3:0] _GEN_44 = 4'ha == state ? after : _GEN_33; // @[src/main/scala/rv32i/Sdram.scala 106:17 79:22]
  wire [3:0] _GEN_45 = 4'h9 == state ? 4'h3 : _GEN_35; // @[src/main/scala/rv32i/Sdram.scala 106:17 162:11]
  wire [1:0] _GEN_46 = 4'h9 == state ? bank : _GEN_36; // @[src/main/scala/rv32i/Sdram.scala 106:17 162:29]
  wire [12:0] _GEN_47 = 4'h9 == state ? row : _GEN_37; // @[src/main/scala/rv32i/Sdram.scala 106:17 162:41]
  wire [3:0] _GEN_48 = 4'h9 == state ? 4'ha : _GEN_41; // @[src/main/scala/rv32i/Sdram.scala 106:17 163:13]
  wire [15:0] _GEN_49 = 4'h9 == state ? dqOut : _GEN_38; // @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
  wire  _GEN_50 = 4'h9 == state ? 1'h0 : _GEN_39; // @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
  wire [1:0] _GEN_51 = 4'h9 == state ? 2'h3 : _GEN_40; // @[src/main/scala/rv32i/Sdram.scala 106:17 74:8]
  wire  _GEN_52 = 4'h9 == state ? 1'h0 : _GEN_42; // @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
  wire [15:0] _GEN_53 = 4'h9 == state ? count : _GEN_43; // @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
  wire [3:0] _GEN_54 = 4'h9 == state ? after : _GEN_44; // @[src/main/scala/rv32i/Sdram.scala 106:17 79:22]
  wire [1:0] _GEN_55 = 4'h8 == state ? 2'h0 : _GEN_51; // @[src/main/scala/rv32i/Sdram.scala 106:17 145:12]
  wire [3:0] _GEN_56 = 4'h8 == state ? _rdCount_T_1 : rdCount; // @[src/main/scala/rv32i/Sdram.scala 106:17 146:15 103:24]
  wire [15:0] _GEN_57 = 4'h8 == state ? _GEN_16 : lowHalf; // @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
  wire [1:0] _GEN_59 = 4'h8 == state ? _GEN_18 : 2'h0; // @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
  wire [31:0] _GEN_60 = 4'h8 == state ? _GEN_19 : 32'h0; // @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
  wire  _GEN_61 = 4'h8 == state ? _T_17 : _GEN_52; // @[src/main/scala/rv32i/Sdram.scala 106:17]
  wire [3:0] _GEN_62 = 4'h8 == state ? _GEN_21 : _GEN_48; // @[src/main/scala/rv32i/Sdram.scala 106:17]
  wire [3:0] _GEN_63 = 4'h8 == state ? 4'h7 : _GEN_45; // @[src/main/scala/rv32i/Sdram.scala 106:17 72:7]
  wire [1:0] _GEN_64 = 4'h8 == state ? baR : _GEN_46; // @[src/main/scala/rv32i/Sdram.scala 106:17 67:22]
  wire [12:0] _GEN_65 = 4'h8 == state ? aR : _GEN_47; // @[src/main/scala/rv32i/Sdram.scala 106:17 66:22]
  wire [15:0] _GEN_66 = 4'h8 == state ? dqOut : _GEN_49; // @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
  wire  _GEN_67 = 4'h8 == state ? 1'h0 : _GEN_50; // @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
  wire [15:0] _GEN_68 = 4'h8 == state ? count : _GEN_53; // @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
  wire [3:0] _GEN_69 = 4'h8 == state ? after : _GEN_54; // @[src/main/scala/rv32i/Sdram.scala 106:17 79:22]
  wire [3:0] _GEN_70 = 4'h7 == state ? 4'h5 : _GEN_63; // @[src/main/scala/rv32i/Sdram.scala 106:17 139:11]
  wire [1:0] _GEN_71 = 4'h7 == state ? bank : _GEN_64; // @[src/main/scala/rv32i/Sdram.scala 106:17 139:27]
  wire [12:0] _GEN_72 = 4'h7 == state ? _aR_T_1 : _GEN_65; // @[src/main/scala/rv32i/Sdram.scala 106:17 139:39]
  wire [1:0] _GEN_73 = 4'h7 == state ? 2'h0 : _GEN_55; // @[src/main/scala/rv32i/Sdram.scala 106:17 140:12]
  wire [3:0] _GEN_74 = 4'h7 == state ? 4'h0 : _GEN_56; // @[src/main/scala/rv32i/Sdram.scala 106:17 141:15]
  wire [3:0] _GEN_75 = 4'h7 == state ? 4'h8 : _GEN_62; // @[src/main/scala/rv32i/Sdram.scala 106:17 142:13]
  wire [15:0] _GEN_76 = 4'h7 == state ? lowHalf : _GEN_57; // @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
  wire  _GEN_77 = 4'h7 == state ? 1'h0 : 4'h8 == state & _T_16; // @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
  wire [1:0] _GEN_78 = 4'h7 == state ? 2'h0 : _GEN_59; // @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
  wire [31:0] _GEN_79 = 4'h7 == state ? 32'h0 : _GEN_60; // @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
  wire  _GEN_80 = 4'h7 == state ? 1'h0 : _GEN_61; // @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
  wire [15:0] _GEN_81 = 4'h7 == state ? dqOut : _GEN_66; // @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
  wire  _GEN_82 = 4'h7 == state ? 1'h0 : _GEN_67; // @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
  wire [15:0] _GEN_83 = 4'h7 == state ? count : _GEN_68; // @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
  wire [3:0] _GEN_84 = 4'h7 == state ? after : _GEN_69; // @[src/main/scala/rv32i/Sdram.scala 106:17 79:22]
  wire [3:0] _GEN_85 = 4'h6 == state ? 4'h3 : _GEN_70; // @[src/main/scala/rv32i/Sdram.scala 106:17 135:11]
  wire [1:0] _GEN_86 = 4'h6 == state ? bank : _GEN_71; // @[src/main/scala/rv32i/Sdram.scala 106:17 135:29]
  wire [12:0] _GEN_87 = 4'h6 == state ? row : _GEN_72; // @[src/main/scala/rv32i/Sdram.scala 106:17 135:41]
  wire [3:0] _GEN_88 = 4'h6 == state ? 4'h7 : _GEN_75; // @[src/main/scala/rv32i/Sdram.scala 106:17 136:13]
  wire [1:0] _GEN_89 = 4'h6 == state ? 2'h3 : _GEN_73; // @[src/main/scala/rv32i/Sdram.scala 106:17 74:8]
  wire [3:0] _GEN_90 = 4'h6 == state ? rdCount : _GEN_74; // @[src/main/scala/rv32i/Sdram.scala 106:17 103:24]
  wire [15:0] _GEN_91 = 4'h6 == state ? lowHalf : _GEN_76; // @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
  wire  _GEN_92 = 4'h6 == state ? 1'h0 : _GEN_77; // @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
  wire [1:0] _GEN_93 = 4'h6 == state ? 2'h0 : _GEN_78; // @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
  wire [31:0] _GEN_94 = 4'h6 == state ? 32'h0 : _GEN_79; // @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
  wire  _GEN_95 = 4'h6 == state ? 1'h0 : _GEN_80; // @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
  wire [15:0] _GEN_96 = 4'h6 == state ? dqOut : _GEN_81; // @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
  wire  _GEN_97 = 4'h6 == state ? 1'h0 : _GEN_82; // @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
  wire [15:0] _GEN_98 = 4'h6 == state ? count : _GEN_83; // @[src/main/scala/rv32i/Sdram.scala 106:17 78:22]
  wire [3:0] _GEN_99 = 4'h6 == state ? after : _GEN_84; // @[src/main/scala/rv32i/Sdram.scala 106:17 79:22]
  wire  _GEN_100 = 4'h4 == state ? _GEN_8 : _GEN_1; // @[src/main/scala/rv32i/Sdram.scala 106:17]
  wire [3:0] _GEN_101 = 4'h4 == state ? _GEN_9 : _GEN_85; // @[src/main/scala/rv32i/Sdram.scala 106:17]
  wire [15:0] _GEN_102 = 4'h4 == state ? _GEN_10 : _GEN_98; // @[src/main/scala/rv32i/Sdram.scala 106:17]
  wire [3:0] _GEN_103 = 4'h4 == state ? _GEN_11 : _GEN_99; // @[src/main/scala/rv32i/Sdram.scala 106:17]
  wire [3:0] _GEN_104 = 4'h4 == state ? _GEN_12 : _GEN_88; // @[src/main/scala/rv32i/Sdram.scala 106:17]
  wire [24:0] _GEN_105 = 4'h4 == state ? _GEN_13 : addr; // @[src/main/scala/rv32i/Sdram.scala 106:17 88:18]
  wire [31:0] _GEN_106 = 4'h4 == state ? _GEN_14 : wdata; // @[src/main/scala/rv32i/Sdram.scala 106:17 89:18]
  wire [3:0] _GEN_107 = 4'h4 == state ? _GEN_15 : wstrb; // @[src/main/scala/rv32i/Sdram.scala 106:17 90:18]
  wire [1:0] _GEN_108 = 4'h4 == state ? baR : _GEN_86; // @[src/main/scala/rv32i/Sdram.scala 106:17 67:22]
  wire [12:0] _GEN_109 = 4'h4 == state ? aR : _GEN_87; // @[src/main/scala/rv32i/Sdram.scala 106:17 66:22]
  wire [1:0] _GEN_110 = 4'h4 == state ? 2'h3 : _GEN_89; // @[src/main/scala/rv32i/Sdram.scala 106:17 74:8]
  wire [3:0] _GEN_111 = 4'h4 == state ? rdCount : _GEN_90; // @[src/main/scala/rv32i/Sdram.scala 106:17 103:24]
  wire [15:0] _GEN_112 = 4'h4 == state ? lowHalf : _GEN_91; // @[src/main/scala/rv32i/Sdram.scala 106:17 104:20]
  wire  _GEN_113 = 4'h4 == state ? 1'h0 : _GEN_92; // @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
  wire [1:0] _GEN_114 = 4'h4 == state ? 2'h0 : _GEN_93; // @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
  wire [31:0] _GEN_115 = 4'h4 == state ? 32'h0 : _GEN_94; // @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
  wire  _GEN_116 = 4'h4 == state ? 1'h0 : _GEN_95; // @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
  wire [15:0] _GEN_117 = 4'h4 == state ? dqOut : _GEN_96; // @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
  wire  _GEN_118 = 4'h4 == state ? 1'h0 : _GEN_97; // @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
  wire [3:0] _GEN_119 = 4'h3 == state ? 4'h0 : _GEN_101; // @[src/main/scala/rv32i/Sdram.scala 106:17 121:11]
  wire [12:0] _GEN_120 = 4'h3 == state ? 13'h223 : _GEN_109; // @[src/main/scala/rv32i/Sdram.scala 106:17 121:26]
  wire [1:0] _GEN_121 = 4'h3 == state ? 2'h0 : _GEN_108; // @[src/main/scala/rv32i/Sdram.scala 106:17 121:44]
  wire [15:0] _GEN_122 = 4'h3 == state ? 16'h2 : _GEN_102; // @[src/main/scala/rv32i/Sdram.scala 106:17 101:60]
  wire [3:0] _GEN_123 = 4'h3 == state ? 4'h4 : _GEN_103; // @[src/main/scala/rv32i/Sdram.scala 106:17 101:80]
  wire [3:0] _GEN_124 = 4'h3 == state ? 4'hc : _GEN_104; // @[src/main/scala/rv32i/Sdram.scala 106:17 101:95]
  wire  _GEN_125 = 4'h3 == state ? _GEN_1 : _GEN_100; // @[src/main/scala/rv32i/Sdram.scala 106:17]
  wire [1:0] _GEN_129 = 4'h3 == state ? 2'h3 : _GEN_110; // @[src/main/scala/rv32i/Sdram.scala 106:17 74:8]
  wire [3:0] _GEN_130 = 4'h3 == state ? rdCount : _GEN_111; // @[src/main/scala/rv32i/Sdram.scala 106:17 103:24]
  wire  _GEN_132 = 4'h3 == state ? 1'h0 : _GEN_113; // @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
  wire [1:0] _GEN_133 = 4'h3 == state ? 2'h0 : _GEN_114; // @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
  wire [31:0] _GEN_134 = 4'h3 == state ? 32'h0 : _GEN_115; // @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
  wire  _GEN_135 = 4'h3 == state ? 1'h0 : _GEN_116; // @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
  wire [15:0] _GEN_136 = 4'h3 == state ? dqOut : _GEN_117; // @[src/main/scala/rv32i/Sdram.scala 106:17 69:22]
  wire  _GEN_137 = 4'h3 == state ? 1'h0 : _GEN_118; // @[src/main/scala/rv32i/Sdram.scala 106:17 73:8]
  wire  _GEN_152 = 4'h2 == state ? 1'h0 : _GEN_132; // @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
  wire [1:0] _GEN_153 = 4'h2 == state ? 2'h0 : _GEN_133; // @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
  wire [31:0] _GEN_154 = 4'h2 == state ? 32'h0 : _GEN_134; // @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
  wire  _GEN_155 = 4'h2 == state ? 1'h0 : _GEN_135; // @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
  wire  _GEN_172 = 4'h1 == state ? 1'h0 : _GEN_152; // @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
  wire [1:0] _GEN_173 = 4'h1 == state ? 2'h0 : _GEN_153; // @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
  wire [31:0] _GEN_174 = 4'h1 == state ? 32'h0 : _GEN_154; // @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
  wire  _GEN_175 = 4'h1 == state ? 1'h0 : _GEN_155; // @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
  assign io_req_rword = 4'h0 == state ? 1'h0 : _GEN_172; // @[src/main/scala/rv32i/Sdram.scala 106:17 96:17]
  assign io_req_rindex = 4'h0 == state ? 2'h0 : _GEN_173; // @[src/main/scala/rv32i/Sdram.scala 106:17 97:17]
  assign io_req_rdata = 4'h0 == state ? 32'h0 : _GEN_174; // @[src/main/scala/rv32i/Sdram.scala 106:17 98:17]
  assign io_req_done = 4'h0 == state ? 1'h0 : _GEN_175; // @[src/main/scala/rv32i/Sdram.scala 106:17 95:17]
  assign io_pins_a = aR; // @[src/main/scala/rv32i/Sdram.scala 185:17]
  assign io_pins_ba = baR; // @[src/main/scala/rv32i/Sdram.scala 186:17]
  assign io_pins_csN = cmd[3]; // @[src/main/scala/rv32i/Sdram.scala 181:23]
  assign io_pins_rasN = cmd[2]; // @[src/main/scala/rv32i/Sdram.scala 182:23]
  assign io_pins_casN = cmd[1]; // @[src/main/scala/rv32i/Sdram.scala 183:23]
  assign io_pins_weN = cmd[0]; // @[src/main/scala/rv32i/Sdram.scala 184:23]
  assign io_pins_dqm = dqmR; // @[src/main/scala/rv32i/Sdram.scala 188:17]
  assign io_pins_dqOut = dqOut; // @[src/main/scala/rv32i/Sdram.scala 189:17]
  assign io_pins_dqOe = dqOe; // @[src/main/scala/rv32i/Sdram.scala 190:17]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 65:22]
      cmd <= 4'h7; // @[src/main/scala/rv32i/Sdram.scala 65:22]
    end else if (4'h0 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      cmd <= 4'h7; // @[src/main/scala/rv32i/Sdram.scala 72:7]
    end else if (4'h1 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      cmd <= 4'h2; // @[src/main/scala/rv32i/Sdram.scala 111:11]
    end else if (4'h2 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      cmd <= 4'h1; // @[src/main/scala/rv32i/Sdram.scala 116:11]
    end else begin
      cmd <= _GEN_119;
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 66:22]
      aR <= 13'h0; // @[src/main/scala/rv32i/Sdram.scala 66:22]
    end else if (!(4'h0 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (4'h1 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        aR <= 13'h400; // @[src/main/scala/rv32i/Sdram.scala 111:31]
      end else if (!(4'h2 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        aR <= _GEN_120;
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 67:22]
      baR <= 2'h0; // @[src/main/scala/rv32i/Sdram.scala 67:22]
    end else if (!(4'h0 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (!(4'h1 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        if (!(4'h2 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
          baR <= _GEN_121;
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 68:22]
      dqmR <= 2'h3; // @[src/main/scala/rv32i/Sdram.scala 68:22]
    end else if (4'h0 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      dqmR <= 2'h3; // @[src/main/scala/rv32i/Sdram.scala 74:8]
    end else if (4'h1 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      dqmR <= 2'h3; // @[src/main/scala/rv32i/Sdram.scala 74:8]
    end else if (4'h2 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      dqmR <= 2'h3; // @[src/main/scala/rv32i/Sdram.scala 74:8]
    end else begin
      dqmR <= _GEN_129;
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 69:22]
      dqOut <= 16'h0; // @[src/main/scala/rv32i/Sdram.scala 69:22]
    end else if (!(4'h0 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (!(4'h1 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        if (!(4'h2 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
          dqOut <= _GEN_136;
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 70:22]
      dqOe <= 1'h0; // @[src/main/scala/rv32i/Sdram.scala 70:22]
    end else if (4'h0 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      dqOe <= 1'h0; // @[src/main/scala/rv32i/Sdram.scala 73:8]
    end else if (4'h1 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      dqOe <= 1'h0; // @[src/main/scala/rv32i/Sdram.scala 73:8]
    end else if (4'h2 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      dqOe <= 1'h0; // @[src/main/scala/rv32i/Sdram.scala 73:8]
    end else begin
      dqOe <= _GEN_137;
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 71:22]
      dqInR <= 16'h0; // @[src/main/scala/rv32i/Sdram.scala 71:22]
    end else begin
      dqInR <= io_pins_dqIn; // @[src/main/scala/rv32i/Sdram.scala 71:22]
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 77:22]
      state <= 4'h0; // @[src/main/scala/rv32i/Sdram.scala 77:22]
    end else if (4'h0 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (count == 16'h0) begin // @[src/main/scala/rv32i/Sdram.scala 108:27]
        state <= 4'h1; // @[src/main/scala/rv32i/Sdram.scala 108:35]
      end
    end else if (4'h1 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      state <= 4'hc; // @[src/main/scala/rv32i/Sdram.scala 101:95]
    end else if (4'h2 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      state <= 4'hc; // @[src/main/scala/rv32i/Sdram.scala 101:95]
    end else begin
      state <= _GEN_124;
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 78:22]
      count <= 16'h1388; // @[src/main/scala/rv32i/Sdram.scala 78:22]
    end else if (4'h0 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (!(count == 16'h0)) begin // @[src/main/scala/rv32i/Sdram.scala 108:27]
        count <= _count_T_1; // @[src/main/scala/rv32i/Sdram.scala 108:67]
      end
    end else if (4'h1 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      count <= 16'h1; // @[src/main/scala/rv32i/Sdram.scala 101:60]
    end else if (4'h2 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      count <= 16'h2; // @[src/main/scala/rv32i/Sdram.scala 101:60]
    end else begin
      count <= _GEN_122;
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 79:22]
      after <= 4'h4; // @[src/main/scala/rv32i/Sdram.scala 79:22]
    end else if (!(4'h0 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (4'h1 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        after <= 4'h2; // @[src/main/scala/rv32i/Sdram.scala 101:80]
      end else if (4'h2 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        after <= _T_6; // @[src/main/scala/rv32i/Sdram.scala 101:80]
      end else begin
        after <= _GEN_123;
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 80:22]
      refs <= 4'h0; // @[src/main/scala/rv32i/Sdram.scala 80:22]
    end else if (!(4'h0 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (4'h1 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        refs <= 4'h0; // @[src/main/scala/rv32i/Sdram.scala 112:12]
      end else if (4'h2 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        refs <= _refs_T_1; // @[src/main/scala/rv32i/Sdram.scala 117:12]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 83:27]
      refreshCnt <= 8'ha0; // @[src/main/scala/rv32i/Sdram.scala 83:27]
    end else if (refreshCnt == 8'h0) begin // @[src/main/scala/rv32i/Sdram.scala 85:28]
      refreshCnt <= 8'ha0; // @[src/main/scala/rv32i/Sdram.scala 85:41]
    end else begin
      refreshCnt <= _refreshCnt_T_1; // @[src/main/scala/rv32i/Sdram.scala 85:106]
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 84:27]
      refreshDue <= 1'h0; // @[src/main/scala/rv32i/Sdram.scala 84:27]
    end else if (4'h0 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      refreshDue <= _GEN_1;
    end else if (4'h1 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      refreshDue <= _GEN_1;
    end else if (4'h2 == state) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      refreshDue <= _GEN_1;
    end else begin
      refreshDue <= _GEN_125;
    end
    if (!(4'h0 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (!(4'h1 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        if (!(4'h2 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
          if (!(4'h3 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
            addr <= _GEN_105;
          end
        end
      end
    end
    if (!(4'h0 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (!(4'h1 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        if (!(4'h2 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
          if (!(4'h3 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
            wdata <= _GEN_106;
          end
        end
      end
    end
    if (!(4'h0 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (!(4'h1 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        if (!(4'h2 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
          if (!(4'h3 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
            wstrb <= _GEN_107;
          end
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 103:24]
      rdCount <= 4'h0; // @[src/main/scala/rv32i/Sdram.scala 103:24]
    end else if (!(4'h0 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (!(4'h1 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        if (!(4'h2 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
          rdCount <= _GEN_130;
        end
      end
    end
    if (!(4'h0 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
      if (!(4'h1 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
        if (!(4'h2 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
          if (!(4'h3 == state)) begin // @[src/main/scala/rv32i/Sdram.scala 106:17]
            lowHalf <= _GEN_112;
          end
        end
      end
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  cmd = _RAND_0[3:0];
  _RAND_1 = {1{`RANDOM}};
  aR = _RAND_1[12:0];
  _RAND_2 = {1{`RANDOM}};
  baR = _RAND_2[1:0];
  _RAND_3 = {1{`RANDOM}};
  dqmR = _RAND_3[1:0];
  _RAND_4 = {1{`RANDOM}};
  dqOut = _RAND_4[15:0];
  _RAND_5 = {1{`RANDOM}};
  dqOe = _RAND_5[0:0];
  _RAND_6 = {1{`RANDOM}};
  dqInR = _RAND_6[15:0];
  _RAND_7 = {1{`RANDOM}};
  state = _RAND_7[3:0];
  _RAND_8 = {1{`RANDOM}};
  count = _RAND_8[15:0];
  _RAND_9 = {1{`RANDOM}};
  after = _RAND_9[3:0];
  _RAND_10 = {1{`RANDOM}};
  refs = _RAND_10[3:0];
  _RAND_11 = {1{`RANDOM}};
  refreshCnt = _RAND_11[7:0];
  _RAND_12 = {1{`RANDOM}};
  refreshDue = _RAND_12[0:0];
  _RAND_13 = {1{`RANDOM}};
  addr = _RAND_13[24:0];
  _RAND_14 = {1{`RANDOM}};
  wdata = _RAND_14[31:0];
  _RAND_15 = {1{`RANDOM}};
  wstrb = _RAND_15[3:0];
  _RAND_16 = {1{`RANDOM}};
  rdCount = _RAND_16[3:0];
  _RAND_17 = {1{`RANDOM}};
  lowHalf = _RAND_17[15:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module SdramArbiter(
  input         clock,
  input         reset,
  input         io_d_valid, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  input         io_d_write, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  input  [24:0] io_d_addr, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  input  [31:0] io_d_wdata, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  input  [3:0]  io_d_wstrb, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output        io_d_rword, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output [1:0]  io_d_rindex, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output [31:0] io_d_rdata, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output        io_d_done, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  input         io_i_valid, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  input  [24:0] io_i_addr, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output        io_i_rword, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output [1:0]  io_i_rindex, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output [31:0] io_i_rdata, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output        io_i_done, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output        io_out_valid, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output        io_out_write, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output [24:0] io_out_addr, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output [31:0] io_out_wdata, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  output [3:0]  io_out_wstrb, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  input         io_out_rword, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  input  [1:0]  io_out_rindex, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  input  [31:0] io_out_rdata, // @[src/main/scala/rv32i/Sdram.scala 328:14]
  input         io_out_done // @[src/main/scala/rv32i/Sdram.scala 328:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
`endif // RANDOMIZE_REG_INIT
  reg [1:0] owner; // @[src/main/scala/rv32i/Sdram.scala 333:22]
  wire  _pickD_T_1 = owner == 2'h0; // @[src/main/scala/rv32i/Sdram.scala 334:39]
  wire  pickD = owner == 2'h1 | owner == 2'h0 & io_d_valid; // @[src/main/scala/rv32i/Sdram.scala 334:29]
  wire  pickI = owner == 2'h2 | _pickD_T_1 & ~io_d_valid & io_i_valid; // @[src/main/scala/rv32i/Sdram.scala 335:29]
  wire [1:0] _GEN_0 = io_i_valid ? 2'h2 : owner; // @[src/main/scala/rv32i/Sdram.scala 333:22 336:{80,88}]
  assign io_d_rword = io_out_rword & pickD; // @[src/main/scala/rv32i/Sdram.scala 344:30]
  assign io_d_rindex = io_out_rindex; // @[src/main/scala/rv32i/Sdram.scala 345:14]
  assign io_d_rdata = io_out_rdata; // @[src/main/scala/rv32i/Sdram.scala 346:14]
  assign io_d_done = io_out_done & pickD; // @[src/main/scala/rv32i/Sdram.scala 347:29]
  assign io_i_rword = io_out_rword & pickI; // @[src/main/scala/rv32i/Sdram.scala 344:30]
  assign io_i_rindex = io_out_rindex; // @[src/main/scala/rv32i/Sdram.scala 345:14]
  assign io_i_rdata = io_out_rdata; // @[src/main/scala/rv32i/Sdram.scala 346:14]
  assign io_i_done = io_out_done & pickI; // @[src/main/scala/rv32i/Sdram.scala 347:29]
  assign io_out_valid = pickD ? io_d_valid : pickI & io_i_valid; // @[src/main/scala/rv32i/Sdram.scala 338:22]
  assign io_out_write = pickD & io_d_write; // @[src/main/scala/rv32i/Sdram.scala 339:22]
  assign io_out_addr = pickD ? io_d_addr : io_i_addr; // @[src/main/scala/rv32i/Sdram.scala 340:22]
  assign io_out_wdata = io_d_wdata; // @[src/main/scala/rv32i/Sdram.scala 341:16]
  assign io_out_wstrb = io_d_wstrb; // @[src/main/scala/rv32i/Sdram.scala 342:16]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 333:22]
      owner <= 2'h0; // @[src/main/scala/rv32i/Sdram.scala 333:22]
    end else if (io_out_done) begin // @[src/main/scala/rv32i/Sdram.scala 337:21]
      owner <= 2'h0; // @[src/main/scala/rv32i/Sdram.scala 337:29]
    end else if (_pickD_T_1) begin // @[src/main/scala/rv32i/Sdram.scala 336:23]
      if (io_d_valid) begin // @[src/main/scala/rv32i/Sdram.scala 336:42]
        owner <= 2'h1; // @[src/main/scala/rv32i/Sdram.scala 336:50]
      end else begin
        owner <= _GEN_0;
      end
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  owner = _RAND_0[1:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module LineCache(
  input         clock,
  input         reset,
  input         io_en, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input  [24:0] io_addr, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input  [24:0] io_nextAddr, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  output        io_ready, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  output [31:0] io_rdata, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  output        io_mem_valid, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  output [24:0] io_mem_addr, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input         io_mem_rword, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input  [1:0]  io_mem_rindex, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input  [31:0] io_mem_rdata, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input         io_mem_done // @[src/main/scala/rv32i/Sdram.scala 223:14]
);
`ifdef RANDOMIZE_MEM_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_9;
  reg [31:0] _RAND_12;
`endif // RANDOMIZE_MEM_INIT
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
  reg [31:0] _RAND_13;
  reg [31:0] _RAND_14;
  reg [31:0] _RAND_15;
  reg [31:0] _RAND_16;
  reg [31:0] _RAND_17;
  reg [31:0] _RAND_18;
  reg [31:0] _RAND_19;
  reg [31:0] _RAND_20;
`endif // RANDOMIZE_REG_INIT
  reg [12:0] tags [0:511]; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire  tags_tagOut_en; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire [8:0] tags_tagOut_addr; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire [12:0] tags_tagOut_data; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire [12:0] tags_MPORT_data; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire [8:0] tags_MPORT_addr; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire  tags_MPORT_mask; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire  tags_MPORT_en; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  reg  tags_tagOut_en_pipe_0;
  reg [8:0] tags_tagOut_addr_pipe_0;
  reg [7:0] data_0 [0:2047]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_0_dataOut_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_0_dataOut_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_0_dataOut_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_0_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_0_MPORT_1_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_0_MPORT_1_mask; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_0_MPORT_1_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  reg  data_0_dataOut_en_pipe_0;
  reg [10:0] data_0_dataOut_addr_pipe_0;
  reg [7:0] data_1 [0:2047]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_1_dataOut_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_1_dataOut_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_1_dataOut_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_1_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_1_MPORT_1_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_1_MPORT_1_mask; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_1_MPORT_1_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  reg  data_1_dataOut_en_pipe_0;
  reg [10:0] data_1_dataOut_addr_pipe_0;
  reg [7:0] data_2 [0:2047]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_2_dataOut_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_2_dataOut_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_2_dataOut_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_2_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_2_MPORT_1_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_2_MPORT_1_mask; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_2_MPORT_1_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  reg  data_2_dataOut_en_pipe_0;
  reg [10:0] data_2_dataOut_addr_pipe_0;
  reg [7:0] data_3 [0:2047]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_3_dataOut_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_3_dataOut_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_3_dataOut_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_3_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_3_MPORT_1_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_3_MPORT_1_mask; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_3_MPORT_1_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  reg  data_3_dataOut_en_pipe_0;
  reg [10:0] data_3_dataOut_addr_pipe_0;
  reg  clearing; // @[src/main/scala/rv32i/Sdram.scala 242:25]
  reg [8:0] clearIdx; // @[src/main/scala/rv32i/Sdram.scala 243:25]
  reg [1:0] state; // @[src/main/scala/rv32i/Sdram.scala 246:22]
  reg [20:0] refillLine; // @[src/main/scala/rv32i/Sdram.scala 251:23]
  wire  _GEN_92 = 2'h0 == state ? 1'h0 : 2'h1 == state & io_mem_done; // @[src/main/scala/rv32i/Sdram.scala 280:19 254:27]
  wire  wTag = clearing | _GEN_92; // @[src/main/scala/rv32i/Sdram.scala 275:18 276:10]
  wire [8:0] _GEN_50 = io_mem_done ? refillLine[8:0] : 9'h0; // @[src/main/scala/rv32i/Sdram.scala 305:27 306:35 254:63]
  wire [8:0] _GEN_72 = 2'h1 == state ? _GEN_50 : 9'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 254:63]
  wire [8:0] _GEN_93 = 2'h0 == state ? 9'h0 : _GEN_72; // @[src/main/scala/rv32i/Sdram.scala 280:19 254:63]
  wire [12:0] _wTagVal_T_1 = {1'h1,refillLine[20:9]}; // @[src/main/scala/rv32i/Sdram.scala 306:80]
  wire [12:0] _GEN_51 = io_mem_done ? _wTagVal_T_1 : 13'h0; // @[src/main/scala/rv32i/Sdram.scala 254:106 305:27 306:74]
  wire [12:0] _GEN_73 = 2'h1 == state ? _GEN_51 : 13'h0; // @[src/main/scala/rv32i/Sdram.scala 254:106 280:19]
  wire [12:0] _GEN_94 = 2'h0 == state ? 13'h0 : _GEN_73; // @[src/main/scala/rv32i/Sdram.scala 254:106 280:19]
  wire  _GEN_88 = 2'h0 == state ? 1'h0 : 2'h1 == state & io_mem_rword; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
  wire  wDataMask_0 = clearing ? 1'h0 : _GEN_88; // @[src/main/scala/rv32i/Sdram.scala 275:18 256:90]
  wire [7:0] _GEN_41 = io_mem_rword ? io_mem_rdata[7:0] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
  wire [7:0] _GEN_63 = 2'h1 == state ? _GEN_41 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [7:0] _GEN_84 = 2'h0 == state ? 8'h0 : _GEN_63; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [7:0] _GEN_42 = io_mem_rword ? io_mem_rdata[15:8] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
  wire [7:0] _GEN_64 = 2'h1 == state ? _GEN_42 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [7:0] _GEN_85 = 2'h0 == state ? 8'h0 : _GEN_64; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [7:0] _GEN_43 = io_mem_rword ? io_mem_rdata[23:16] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
  wire [7:0] _GEN_65 = 2'h1 == state ? _GEN_43 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [7:0] _GEN_86 = 2'h0 == state ? 8'h0 : _GEN_65; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [7:0] _GEN_44 = io_mem_rword ? io_mem_rdata[31:24] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
  wire [7:0] _GEN_66 = 2'h1 == state ? _GEN_44 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [7:0] _GEN_87 = 2'h0 == state ? 8'h0 : _GEN_66; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [10:0] _wDataIdx_T_1 = {refillLine[8:0],io_mem_rindex}; // @[src/main/scala/rv32i/Sdram.scala 301:43]
  wire [10:0] _GEN_40 = io_mem_rword ? _wDataIdx_T_1 : 11'h0; // @[src/main/scala/rv32i/Sdram.scala 300:28 301:37 255:64]
  wire [10:0] _GEN_62 = 2'h1 == state ? _GEN_40 : 11'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 255:64]
  wire [10:0] _GEN_83 = 2'h0 == state ? 11'h0 : _GEN_62; // @[src/main/scala/rv32i/Sdram.scala 280:19 255:64]
  reg [22:0] readAt; // @[src/main/scala/rv32i/Sdram.scala 263:24]
  reg  trusted_REG; // @[src/main/scala/rv32i/Sdram.scala 264:24]
  wire  trusted = trusted_REG & readAt == io_addr[24:2]; // @[src/main/scala/rv32i/Sdram.scala 264:64]
  wire  hit = trusted & tags_tagOut_data[12] & tags_tagOut_data[11:0] == io_addr[24:13]; // @[src/main/scala/rv32i/Sdram.scala 265:44]
  wire [15:0] io_rdata_lo = {data_1_dataOut_data,data_0_dataOut_data}; // @[src/main/scala/rv32i/Sdram.scala 267:23]
  wire [15:0] io_rdata_hi = {data_3_dataOut_data,data_2_dataOut_data}; // @[src/main/scala/rv32i/Sdram.scala 267:23]
  wire [24:0] _io_mem_addr_T = {refillLine,4'h0}; // @[src/main/scala/rv32i/Sdram.scala 271:22]
  wire [8:0] _clearIdx_T_1 = clearIdx + 9'h1; // @[src/main/scala/rv32i/Sdram.scala 277:26]
  wire  _GEN_30 = clearIdx == 9'h1ff ? 1'h0 : clearing; // @[src/main/scala/rv32i/Sdram.scala 242:25 278:{38,49}]
  wire [1:0] _GEN_31 = trusted ? 2'h1 : state; // @[src/main/scala/rv32i/Sdram.scala 246:22 294:{64,72}]
  wire [20:0] _GEN_32 = trusted ? io_addr[24:4] : refillLine; // @[src/main/scala/rv32i/Sdram.scala 251:23 294:{64,95}]
  wire [1:0] _GEN_34 = hit ? state : _GEN_31; // @[src/main/scala/rv32i/Sdram.scala 246:22 294:23]
  wire  _GEN_36 = io_en & hit; // @[src/main/scala/rv32i/Sdram.scala 268:12 282:21]
  wire [1:0] _GEN_52 = io_mem_done ? 2'h0 : state; // @[src/main/scala/rv32i/Sdram.scala 305:27 307:17 246:22]
  wire [24:0] _io_mem_addr_T_2 = {io_addr[24:2],2'h0}; // @[src/main/scala/rv32i/Sdram.scala 313:28]
  wire [1:0] _GEN_53 = io_mem_done ? 2'h3 : state; // @[src/main/scala/rv32i/Sdram.scala 246:22 314:{27,35}]
  wire [1:0] _GEN_55 = 2'h3 == state ? 2'h0 : state; // @[src/main/scala/rv32i/Sdram.scala 280:19 318:15 246:22]
  wire [24:0] _GEN_57 = 2'h2 == state ? _io_mem_addr_T_2 : _io_mem_addr_T; // @[src/main/scala/rv32i/Sdram.scala 271:16 280:19 313:22]
  wire [1:0] _GEN_58 = 2'h2 == state ? _GEN_53 : _GEN_55; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire  _GEN_59 = 2'h2 == state ? 1'h0 : 2'h3 == state; // @[src/main/scala/rv32i/Sdram.scala 268:12 280:19]
  wire  _GEN_60 = 2'h1 == state | 2'h2 == state; // @[src/main/scala/rv32i/Sdram.scala 280:19 299:22]
  wire [24:0] _GEN_76 = 2'h1 == state ? _io_mem_addr_T : _GEN_57; // @[src/main/scala/rv32i/Sdram.scala 271:16 280:19]
  wire  _GEN_77 = 2'h1 == state ? 1'h0 : _GEN_59; // @[src/main/scala/rv32i/Sdram.scala 268:12 280:19]
  wire  _GEN_78 = 2'h0 == state ? _GEN_36 : _GEN_77; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire  _GEN_81 = 2'h0 == state ? 1'h0 : _GEN_60; // @[src/main/scala/rv32i/Sdram.scala 269:16 280:19]
  wire [24:0] _GEN_96 = 2'h0 == state ? _io_mem_addr_T : _GEN_76; // @[src/main/scala/rv32i/Sdram.scala 271:16 280:19]
  wire  _GEN_101 = clearing ? _GEN_30 : clearing; // @[src/main/scala/rv32i/Sdram.scala 275:18 242:25]
  assign tags_tagOut_en = tags_tagOut_en_pipe_0;
  assign tags_tagOut_addr = tags_tagOut_addr_pipe_0;
  assign tags_tagOut_data = tags[tags_tagOut_addr]; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  assign tags_MPORT_data = clearing ? 13'h0 : _GEN_94;
  assign tags_MPORT_addr = clearing ? clearIdx : _GEN_93;
  assign tags_MPORT_mask = 1'h1;
  assign tags_MPORT_en = clearing | _GEN_92;
  assign data_0_dataOut_en = data_0_dataOut_en_pipe_0;
  assign data_0_dataOut_addr = data_0_dataOut_addr_pipe_0;
  assign data_0_dataOut_data = data_0[data_0_dataOut_addr]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  assign data_0_MPORT_1_data = clearing ? 8'h0 : _GEN_84;
  assign data_0_MPORT_1_addr = clearing ? 11'h0 : _GEN_83;
  assign data_0_MPORT_1_mask = clearing ? 1'h0 : _GEN_88;
  assign data_0_MPORT_1_en = clearing ? 1'h0 : _GEN_88;
  assign data_1_dataOut_en = data_1_dataOut_en_pipe_0;
  assign data_1_dataOut_addr = data_1_dataOut_addr_pipe_0;
  assign data_1_dataOut_data = data_1[data_1_dataOut_addr]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  assign data_1_MPORT_1_data = clearing ? 8'h0 : _GEN_85;
  assign data_1_MPORT_1_addr = clearing ? 11'h0 : _GEN_83;
  assign data_1_MPORT_1_mask = clearing ? 1'h0 : _GEN_88;
  assign data_1_MPORT_1_en = clearing ? 1'h0 : _GEN_88;
  assign data_2_dataOut_en = data_2_dataOut_en_pipe_0;
  assign data_2_dataOut_addr = data_2_dataOut_addr_pipe_0;
  assign data_2_dataOut_data = data_2[data_2_dataOut_addr]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  assign data_2_MPORT_1_data = clearing ? 8'h0 : _GEN_86;
  assign data_2_MPORT_1_addr = clearing ? 11'h0 : _GEN_83;
  assign data_2_MPORT_1_mask = clearing ? 1'h0 : _GEN_88;
  assign data_2_MPORT_1_en = clearing ? 1'h0 : _GEN_88;
  assign data_3_dataOut_en = data_3_dataOut_en_pipe_0;
  assign data_3_dataOut_addr = data_3_dataOut_addr_pipe_0;
  assign data_3_dataOut_data = data_3[data_3_dataOut_addr]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  assign data_3_MPORT_1_data = clearing ? 8'h0 : _GEN_87;
  assign data_3_MPORT_1_addr = clearing ? 11'h0 : _GEN_83;
  assign data_3_MPORT_1_mask = clearing ? 1'h0 : _GEN_88;
  assign data_3_MPORT_1_en = clearing ? 1'h0 : _GEN_88;
  assign io_ready = clearing ? 1'h0 : _GEN_78; // @[src/main/scala/rv32i/Sdram.scala 268:12 275:18]
  assign io_rdata = {io_rdata_hi,io_rdata_lo}; // @[src/main/scala/rv32i/Sdram.scala 267:23]
  assign io_mem_valid = clearing ? 1'h0 : _GEN_81; // @[src/main/scala/rv32i/Sdram.scala 269:16 275:18]
  assign io_mem_addr = clearing ? _io_mem_addr_T : _GEN_96; // @[src/main/scala/rv32i/Sdram.scala 271:16 275:18]
  always @(posedge clock) begin
    if (tags_MPORT_en & tags_MPORT_mask) begin
      tags[tags_MPORT_addr] <= tags_MPORT_data; // @[src/main/scala/rv32i/Sdram.scala 238:25]
    end
    tags_tagOut_en_pipe_0 <= 1'h1;
    if (1'h1) begin
      tags_tagOut_addr_pipe_0 <= io_nextAddr[12:4];
    end
    if (data_0_MPORT_1_en & data_0_MPORT_1_mask) begin
      data_0[data_0_MPORT_1_addr] <= data_0_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
    end
    data_0_dataOut_en_pipe_0 <= 1'h1;
    if (1'h1) begin
      data_0_dataOut_addr_pipe_0 <= io_nextAddr[12:2];
    end
    if (data_1_MPORT_1_en & data_1_MPORT_1_mask) begin
      data_1[data_1_MPORT_1_addr] <= data_1_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
    end
    data_1_dataOut_en_pipe_0 <= 1'h1;
    if (1'h1) begin
      data_1_dataOut_addr_pipe_0 <= io_nextAddr[12:2];
    end
    if (data_2_MPORT_1_en & data_2_MPORT_1_mask) begin
      data_2[data_2_MPORT_1_addr] <= data_2_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
    end
    data_2_dataOut_en_pipe_0 <= 1'h1;
    if (1'h1) begin
      data_2_dataOut_addr_pipe_0 <= io_nextAddr[12:2];
    end
    if (data_3_MPORT_1_en & data_3_MPORT_1_mask) begin
      data_3[data_3_MPORT_1_addr] <= data_3_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
    end
    data_3_dataOut_en_pipe_0 <= 1'h1;
    if (1'h1) begin
      data_3_dataOut_addr_pipe_0 <= io_nextAddr[12:2];
    end
    clearing <= reset | _GEN_101; // @[src/main/scala/rv32i/Sdram.scala 242:{25,25}]
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 243:25]
      clearIdx <= 9'h0; // @[src/main/scala/rv32i/Sdram.scala 243:25]
    end else if (clearing) begin // @[src/main/scala/rv32i/Sdram.scala 275:18]
      clearIdx <= _clearIdx_T_1; // @[src/main/scala/rv32i/Sdram.scala 277:14]
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 246:22]
      state <= 2'h0; // @[src/main/scala/rv32i/Sdram.scala 246:22]
    end else if (!(clearing)) begin // @[src/main/scala/rv32i/Sdram.scala 275:18]
      if (2'h0 == state) begin // @[src/main/scala/rv32i/Sdram.scala 280:19]
        if (io_en) begin // @[src/main/scala/rv32i/Sdram.scala 282:21]
          state <= _GEN_34;
        end
      end else if (2'h1 == state) begin // @[src/main/scala/rv32i/Sdram.scala 280:19]
        state <= _GEN_52;
      end else begin
        state <= _GEN_58;
      end
    end
    if (!(clearing)) begin // @[src/main/scala/rv32i/Sdram.scala 275:18]
      if (2'h0 == state) begin // @[src/main/scala/rv32i/Sdram.scala 280:19]
        if (io_en) begin // @[src/main/scala/rv32i/Sdram.scala 282:21]
          if (!(hit)) begin // @[src/main/scala/rv32i/Sdram.scala 294:23]
            refillLine <= _GEN_32;
          end
        end
      end
    end
    readAt <= io_nextAddr[24:2]; // @[src/main/scala/rv32i/Sdram.scala 263:36]
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 264:24]
      trusted_REG <= 1'h0; // @[src/main/scala/rv32i/Sdram.scala 264:24]
    end else begin
      trusted_REG <= ~(wTag | wDataMask_0 | clearing); // @[src/main/scala/rv32i/Sdram.scala 264:24]
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_MEM_INIT
  _RAND_0 = {1{`RANDOM}};
  for (initvar = 0; initvar < 512; initvar = initvar+1)
    tags[initvar] = _RAND_0[12:0];
  _RAND_3 = {1{`RANDOM}};
  for (initvar = 0; initvar < 2048; initvar = initvar+1)
    data_0[initvar] = _RAND_3[7:0];
  _RAND_6 = {1{`RANDOM}};
  for (initvar = 0; initvar < 2048; initvar = initvar+1)
    data_1[initvar] = _RAND_6[7:0];
  _RAND_9 = {1{`RANDOM}};
  for (initvar = 0; initvar < 2048; initvar = initvar+1)
    data_2[initvar] = _RAND_9[7:0];
  _RAND_12 = {1{`RANDOM}};
  for (initvar = 0; initvar < 2048; initvar = initvar+1)
    data_3[initvar] = _RAND_12[7:0];
`endif // RANDOMIZE_MEM_INIT
`ifdef RANDOMIZE_REG_INIT
  _RAND_1 = {1{`RANDOM}};
  tags_tagOut_en_pipe_0 = _RAND_1[0:0];
  _RAND_2 = {1{`RANDOM}};
  tags_tagOut_addr_pipe_0 = _RAND_2[8:0];
  _RAND_4 = {1{`RANDOM}};
  data_0_dataOut_en_pipe_0 = _RAND_4[0:0];
  _RAND_5 = {1{`RANDOM}};
  data_0_dataOut_addr_pipe_0 = _RAND_5[10:0];
  _RAND_7 = {1{`RANDOM}};
  data_1_dataOut_en_pipe_0 = _RAND_7[0:0];
  _RAND_8 = {1{`RANDOM}};
  data_1_dataOut_addr_pipe_0 = _RAND_8[10:0];
  _RAND_10 = {1{`RANDOM}};
  data_2_dataOut_en_pipe_0 = _RAND_10[0:0];
  _RAND_11 = {1{`RANDOM}};
  data_2_dataOut_addr_pipe_0 = _RAND_11[10:0];
  _RAND_13 = {1{`RANDOM}};
  data_3_dataOut_en_pipe_0 = _RAND_13[0:0];
  _RAND_14 = {1{`RANDOM}};
  data_3_dataOut_addr_pipe_0 = _RAND_14[10:0];
  _RAND_15 = {1{`RANDOM}};
  clearing = _RAND_15[0:0];
  _RAND_16 = {1{`RANDOM}};
  clearIdx = _RAND_16[8:0];
  _RAND_17 = {1{`RANDOM}};
  state = _RAND_17[1:0];
  _RAND_18 = {1{`RANDOM}};
  refillLine = _RAND_18[20:0];
  _RAND_19 = {1{`RANDOM}};
  readAt = _RAND_19[22:0];
  _RAND_20 = {1{`RANDOM}};
  trusted_REG = _RAND_20[0:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module LineCache_1(
  input         clock,
  input         reset,
  input         io_en, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input  [24:0] io_addr, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input  [24:0] io_nextAddr, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input         io_write, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input  [31:0] io_wdata, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input  [3:0]  io_wstrb, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  output        io_ready, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  output [31:0] io_rdata, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  output        io_mem_valid, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  output        io_mem_write, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  output [24:0] io_mem_addr, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  output [31:0] io_mem_wdata, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  output [3:0]  io_mem_wstrb, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input         io_mem_rword, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input  [1:0]  io_mem_rindex, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input  [31:0] io_mem_rdata, // @[src/main/scala/rv32i/Sdram.scala 223:14]
  input         io_mem_done // @[src/main/scala/rv32i/Sdram.scala 223:14]
);
`ifdef RANDOMIZE_MEM_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_9;
  reg [31:0] _RAND_12;
`endif // RANDOMIZE_MEM_INIT
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
  reg [31:0] _RAND_13;
  reg [31:0] _RAND_14;
  reg [31:0] _RAND_15;
  reg [31:0] _RAND_16;
  reg [31:0] _RAND_17;
  reg [31:0] _RAND_18;
  reg [31:0] _RAND_19;
  reg [31:0] _RAND_20;
`endif // RANDOMIZE_REG_INIT
  reg [12:0] tags [0:511]; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire  tags_tagOut_en; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire [8:0] tags_tagOut_addr; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire [12:0] tags_tagOut_data; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire [12:0] tags_MPORT_data; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire [8:0] tags_MPORT_addr; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire  tags_MPORT_mask; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  wire  tags_MPORT_en; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  reg  tags_tagOut_en_pipe_0;
  reg [8:0] tags_tagOut_addr_pipe_0;
  reg [7:0] data_0 [0:2047]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_0_dataOut_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_0_dataOut_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_0_dataOut_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_0_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_0_MPORT_1_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_0_MPORT_1_mask; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_0_MPORT_1_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  reg  data_0_dataOut_en_pipe_0;
  reg [10:0] data_0_dataOut_addr_pipe_0;
  reg [7:0] data_1 [0:2047]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_1_dataOut_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_1_dataOut_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_1_dataOut_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_1_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_1_MPORT_1_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_1_MPORT_1_mask; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_1_MPORT_1_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  reg  data_1_dataOut_en_pipe_0;
  reg [10:0] data_1_dataOut_addr_pipe_0;
  reg [7:0] data_2 [0:2047]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_2_dataOut_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_2_dataOut_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_2_dataOut_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_2_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_2_MPORT_1_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_2_MPORT_1_mask; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_2_MPORT_1_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  reg  data_2_dataOut_en_pipe_0;
  reg [10:0] data_2_dataOut_addr_pipe_0;
  reg [7:0] data_3 [0:2047]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_3_dataOut_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_3_dataOut_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_3_dataOut_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [7:0] data_3_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire [10:0] data_3_MPORT_1_addr; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_3_MPORT_1_mask; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  wire  data_3_MPORT_1_en; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  reg  data_3_dataOut_en_pipe_0;
  reg [10:0] data_3_dataOut_addr_pipe_0;
  reg  clearing; // @[src/main/scala/rv32i/Sdram.scala 242:25]
  reg [8:0] clearIdx; // @[src/main/scala/rv32i/Sdram.scala 243:25]
  reg [1:0] state; // @[src/main/scala/rv32i/Sdram.scala 246:22]
  reg [20:0] refillLine; // @[src/main/scala/rv32i/Sdram.scala 251:23]
  wire  _GEN_125 = 2'h0 == state ? 1'h0 : 2'h1 == state & io_mem_done; // @[src/main/scala/rv32i/Sdram.scala 280:19 254:27]
  wire  wTag = clearing | _GEN_125; // @[src/main/scala/rv32i/Sdram.scala 275:18 276:10]
  wire [8:0] _GEN_83 = io_mem_done ? refillLine[8:0] : 9'h0; // @[src/main/scala/rv32i/Sdram.scala 305:27 306:35 254:63]
  wire [8:0] _GEN_105 = 2'h1 == state ? _GEN_83 : 9'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 254:63]
  wire [8:0] _GEN_126 = 2'h0 == state ? 9'h0 : _GEN_105; // @[src/main/scala/rv32i/Sdram.scala 280:19 254:63]
  wire [12:0] _wTagVal_T_1 = {1'h1,refillLine[20:9]}; // @[src/main/scala/rv32i/Sdram.scala 306:80]
  wire [12:0] _GEN_84 = io_mem_done ? _wTagVal_T_1 : 13'h0; // @[src/main/scala/rv32i/Sdram.scala 254:106 305:27 306:74]
  wire [12:0] _GEN_106 = 2'h1 == state ? _GEN_84 : 13'h0; // @[src/main/scala/rv32i/Sdram.scala 254:106 280:19]
  wire [12:0] _GEN_127 = 2'h0 == state ? 13'h0 : _GEN_106; // @[src/main/scala/rv32i/Sdram.scala 254:106 280:19]
  reg  trusted_REG; // @[src/main/scala/rv32i/Sdram.scala 264:24]
  reg [22:0] readAt; // @[src/main/scala/rv32i/Sdram.scala 263:24]
  wire  trusted = trusted_REG & readAt == io_addr[24:2]; // @[src/main/scala/rv32i/Sdram.scala 264:64]
  wire  hit = trusted & tags_tagOut_data[12] & tags_tagOut_data[11:0] == io_addr[24:13]; // @[src/main/scala/rv32i/Sdram.scala 265:44]
  wire  _GEN_38 = hit & io_wstrb[0]; // @[src/main/scala/rv32i/Sdram.scala 286:25 289:27 256:90]
  wire  _GEN_53 = io_write & _GEN_38; // @[src/main/scala/rv32i/Sdram.scala 284:28 256:90]
  wire  _GEN_66 = io_en & _GEN_53; // @[src/main/scala/rv32i/Sdram.scala 282:21 256:90]
  wire  _GEN_100 = 2'h1 == state & io_mem_rword; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:90]
  wire  _GEN_118 = 2'h0 == state ? _GEN_66 : _GEN_100; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire [7:0] _GEN_34 = hit ? io_wdata[7:0] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 286:25 288:26 256:29]
  wire [7:0] _GEN_49 = io_write ? _GEN_34 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 284:28 256:29]
  wire [7:0] _GEN_62 = io_en ? _GEN_49 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 282:21 256:29]
  wire [7:0] _GEN_74 = io_mem_rword ? io_mem_rdata[7:0] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
  wire [7:0] _GEN_96 = 2'h1 == state ? _GEN_74 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [7:0] _GEN_114 = 2'h0 == state ? _GEN_62 : _GEN_96; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire  _GEN_39 = hit & io_wstrb[1]; // @[src/main/scala/rv32i/Sdram.scala 286:25 289:27 256:90]
  wire  _GEN_54 = io_write & _GEN_39; // @[src/main/scala/rv32i/Sdram.scala 284:28 256:90]
  wire  _GEN_67 = io_en & _GEN_54; // @[src/main/scala/rv32i/Sdram.scala 282:21 256:90]
  wire  _GEN_119 = 2'h0 == state ? _GEN_67 : _GEN_100; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire [7:0] _GEN_35 = hit ? io_wdata[15:8] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 286:25 288:26 256:29]
  wire [7:0] _GEN_50 = io_write ? _GEN_35 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 284:28 256:29]
  wire [7:0] _GEN_63 = io_en ? _GEN_50 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 282:21 256:29]
  wire [7:0] _GEN_75 = io_mem_rword ? io_mem_rdata[15:8] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
  wire [7:0] _GEN_97 = 2'h1 == state ? _GEN_75 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [7:0] _GEN_115 = 2'h0 == state ? _GEN_63 : _GEN_97; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire  _GEN_40 = hit & io_wstrb[2]; // @[src/main/scala/rv32i/Sdram.scala 286:25 289:27 256:90]
  wire  _GEN_55 = io_write & _GEN_40; // @[src/main/scala/rv32i/Sdram.scala 284:28 256:90]
  wire  _GEN_68 = io_en & _GEN_55; // @[src/main/scala/rv32i/Sdram.scala 282:21 256:90]
  wire  _GEN_120 = 2'h0 == state ? _GEN_68 : _GEN_100; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire [7:0] _GEN_36 = hit ? io_wdata[23:16] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 286:25 288:26 256:29]
  wire [7:0] _GEN_51 = io_write ? _GEN_36 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 284:28 256:29]
  wire [7:0] _GEN_64 = io_en ? _GEN_51 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 282:21 256:29]
  wire [7:0] _GEN_76 = io_mem_rword ? io_mem_rdata[23:16] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
  wire [7:0] _GEN_98 = 2'h1 == state ? _GEN_76 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [7:0] _GEN_116 = 2'h0 == state ? _GEN_64 : _GEN_98; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire  _GEN_41 = hit & io_wstrb[3]; // @[src/main/scala/rv32i/Sdram.scala 286:25 289:27 256:90]
  wire  _GEN_56 = io_write & _GEN_41; // @[src/main/scala/rv32i/Sdram.scala 284:28 256:90]
  wire  _GEN_69 = io_en & _GEN_56; // @[src/main/scala/rv32i/Sdram.scala 282:21 256:90]
  wire  _GEN_121 = 2'h0 == state ? _GEN_69 : _GEN_100; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire [7:0] _GEN_37 = hit ? io_wdata[31:24] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 286:25 288:26 256:29]
  wire [7:0] _GEN_52 = io_write ? _GEN_37 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 284:28 256:29]
  wire [7:0] _GEN_65 = io_en ? _GEN_52 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 282:21 256:29]
  wire [7:0] _GEN_77 = io_mem_rword ? io_mem_rdata[31:24] : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 300:28 302:20 256:29]
  wire [7:0] _GEN_99 = 2'h1 == state ? _GEN_77 : 8'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 256:29]
  wire [7:0] _GEN_117 = 2'h0 == state ? _GEN_65 : _GEN_99; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire  _GEN_47 = io_write & hit; // @[src/main/scala/rv32i/Sdram.scala 255:27 284:28]
  wire  _GEN_60 = io_en & _GEN_47; // @[src/main/scala/rv32i/Sdram.scala 282:21 255:27]
  wire  _GEN_112 = 2'h0 == state ? _GEN_60 : _GEN_100; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire  wData = clearing ? 1'h0 : _GEN_112; // @[src/main/scala/rv32i/Sdram.scala 275:18 255:27]
  wire [10:0] _GEN_33 = hit ? io_addr[12:2] : 11'h0; // @[src/main/scala/rv32i/Sdram.scala 286:25 287:43 255:64]
  wire [10:0] _GEN_48 = io_write ? _GEN_33 : 11'h0; // @[src/main/scala/rv32i/Sdram.scala 284:28 255:64]
  wire [10:0] _GEN_61 = io_en ? _GEN_48 : 11'h0; // @[src/main/scala/rv32i/Sdram.scala 282:21 255:64]
  wire [10:0] _wDataIdx_T_2 = {refillLine[8:0],io_mem_rindex}; // @[src/main/scala/rv32i/Sdram.scala 301:43]
  wire [10:0] _GEN_73 = io_mem_rword ? _wDataIdx_T_2 : 11'h0; // @[src/main/scala/rv32i/Sdram.scala 300:28 301:37 255:64]
  wire [10:0] _GEN_95 = 2'h1 == state ? _GEN_73 : 11'h0; // @[src/main/scala/rv32i/Sdram.scala 280:19 255:64]
  wire [10:0] _GEN_113 = 2'h0 == state ? _GEN_61 : _GEN_95; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire [15:0] io_rdata_lo = {data_1_dataOut_data,data_0_dataOut_data}; // @[src/main/scala/rv32i/Sdram.scala 267:23]
  wire [15:0] io_rdata_hi = {data_3_dataOut_data,data_2_dataOut_data}; // @[src/main/scala/rv32i/Sdram.scala 267:23]
  wire [24:0] _io_mem_addr_T = {refillLine,4'h0}; // @[src/main/scala/rv32i/Sdram.scala 271:22]
  wire [8:0] _clearIdx_T_1 = clearIdx + 9'h1; // @[src/main/scala/rv32i/Sdram.scala 277:26]
  wire  _GEN_30 = clearIdx == 9'h1ff ? 1'h0 : clearing; // @[src/main/scala/rv32i/Sdram.scala 242:25 278:{38,49}]
  wire [1:0] _GEN_31 = trusted ? 2'h2 : state; // @[src/main/scala/rv32i/Sdram.scala 246:22 285:{29,37}]
  wire [1:0] _GEN_42 = trusted ? 2'h1 : state; // @[src/main/scala/rv32i/Sdram.scala 246:22 292:{33,41}]
  wire [20:0] _GEN_43 = trusted ? io_addr[24:4] : refillLine; // @[src/main/scala/rv32i/Sdram.scala 251:23 292:{33,64}]
  wire [1:0] _GEN_44 = hit ? state : _GEN_42; // @[src/main/scala/rv32i/Sdram.scala 246:22 291:29]
  wire [20:0] _GEN_45 = hit ? refillLine : _GEN_43; // @[src/main/scala/rv32i/Sdram.scala 251:23 291:29]
  wire [1:0] _GEN_46 = io_write ? _GEN_31 : _GEN_44; // @[src/main/scala/rv32i/Sdram.scala 284:28]
  wire  _GEN_57 = io_write ? 1'h0 : hit; // @[src/main/scala/rv32i/Sdram.scala 268:12 284:28]
  wire  _GEN_70 = io_en & _GEN_57; // @[src/main/scala/rv32i/Sdram.scala 268:12 282:21]
  wire [1:0] _GEN_85 = io_mem_done ? 2'h0 : state; // @[src/main/scala/rv32i/Sdram.scala 305:27 307:17 246:22]
  wire [24:0] _io_mem_addr_T_2 = {io_addr[24:2],2'h0}; // @[src/main/scala/rv32i/Sdram.scala 313:28]
  wire [1:0] _GEN_86 = io_mem_done ? 2'h3 : state; // @[src/main/scala/rv32i/Sdram.scala 246:22 314:{27,35}]
  wire [1:0] _GEN_88 = 2'h3 == state ? 2'h0 : state; // @[src/main/scala/rv32i/Sdram.scala 280:19 318:15 246:22]
  wire [24:0] _GEN_90 = 2'h2 == state ? _io_mem_addr_T_2 : _io_mem_addr_T; // @[src/main/scala/rv32i/Sdram.scala 271:16 280:19 313:22]
  wire [1:0] _GEN_91 = 2'h2 == state ? _GEN_86 : _GEN_88; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire  _GEN_92 = 2'h2 == state ? 1'h0 : 2'h3 == state; // @[src/main/scala/rv32i/Sdram.scala 268:12 280:19]
  wire  _GEN_93 = 2'h1 == state | 2'h2 == state; // @[src/main/scala/rv32i/Sdram.scala 280:19 299:22]
  wire  _GEN_108 = 2'h1 == state ? 1'h0 : 2'h2 == state; // @[src/main/scala/rv32i/Sdram.scala 270:16 280:19]
  wire [24:0] _GEN_109 = 2'h1 == state ? _io_mem_addr_T : _GEN_90; // @[src/main/scala/rv32i/Sdram.scala 271:16 280:19]
  wire  _GEN_110 = 2'h1 == state ? 1'h0 : _GEN_92; // @[src/main/scala/rv32i/Sdram.scala 268:12 280:19]
  wire  _GEN_122 = 2'h0 == state ? _GEN_70 : _GEN_110; // @[src/main/scala/rv32i/Sdram.scala 280:19]
  wire  _GEN_124 = 2'h0 == state ? 1'h0 : _GEN_93; // @[src/main/scala/rv32i/Sdram.scala 269:16 280:19]
  wire  _GEN_128 = 2'h0 == state ? 1'h0 : _GEN_108; // @[src/main/scala/rv32i/Sdram.scala 270:16 280:19]
  wire [24:0] _GEN_129 = 2'h0 == state ? _io_mem_addr_T : _GEN_109; // @[src/main/scala/rv32i/Sdram.scala 271:16 280:19]
  wire  _GEN_134 = clearing ? _GEN_30 : clearing; // @[src/main/scala/rv32i/Sdram.scala 275:18 242:25]
  assign tags_tagOut_en = tags_tagOut_en_pipe_0;
  assign tags_tagOut_addr = tags_tagOut_addr_pipe_0;
  assign tags_tagOut_data = tags[tags_tagOut_addr]; // @[src/main/scala/rv32i/Sdram.scala 238:25]
  assign tags_MPORT_data = clearing ? 13'h0 : _GEN_127;
  assign tags_MPORT_addr = clearing ? clearIdx : _GEN_126;
  assign tags_MPORT_mask = 1'h1;
  assign tags_MPORT_en = clearing | _GEN_125;
  assign data_0_dataOut_en = data_0_dataOut_en_pipe_0;
  assign data_0_dataOut_addr = data_0_dataOut_addr_pipe_0;
  assign data_0_dataOut_data = data_0[data_0_dataOut_addr]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  assign data_0_MPORT_1_data = clearing ? 8'h0 : _GEN_114;
  assign data_0_MPORT_1_addr = clearing ? 11'h0 : _GEN_113;
  assign data_0_MPORT_1_mask = clearing ? 1'h0 : _GEN_118;
  assign data_0_MPORT_1_en = clearing ? 1'h0 : _GEN_112;
  assign data_1_dataOut_en = data_1_dataOut_en_pipe_0;
  assign data_1_dataOut_addr = data_1_dataOut_addr_pipe_0;
  assign data_1_dataOut_data = data_1[data_1_dataOut_addr]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  assign data_1_MPORT_1_data = clearing ? 8'h0 : _GEN_115;
  assign data_1_MPORT_1_addr = clearing ? 11'h0 : _GEN_113;
  assign data_1_MPORT_1_mask = clearing ? 1'h0 : _GEN_119;
  assign data_1_MPORT_1_en = clearing ? 1'h0 : _GEN_112;
  assign data_2_dataOut_en = data_2_dataOut_en_pipe_0;
  assign data_2_dataOut_addr = data_2_dataOut_addr_pipe_0;
  assign data_2_dataOut_data = data_2[data_2_dataOut_addr]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  assign data_2_MPORT_1_data = clearing ? 8'h0 : _GEN_116;
  assign data_2_MPORT_1_addr = clearing ? 11'h0 : _GEN_113;
  assign data_2_MPORT_1_mask = clearing ? 1'h0 : _GEN_120;
  assign data_2_MPORT_1_en = clearing ? 1'h0 : _GEN_112;
  assign data_3_dataOut_en = data_3_dataOut_en_pipe_0;
  assign data_3_dataOut_addr = data_3_dataOut_addr_pipe_0;
  assign data_3_dataOut_data = data_3[data_3_dataOut_addr]; // @[src/main/scala/rv32i/Sdram.scala 239:25]
  assign data_3_MPORT_1_data = clearing ? 8'h0 : _GEN_117;
  assign data_3_MPORT_1_addr = clearing ? 11'h0 : _GEN_113;
  assign data_3_MPORT_1_mask = clearing ? 1'h0 : _GEN_121;
  assign data_3_MPORT_1_en = clearing ? 1'h0 : _GEN_112;
  assign io_ready = clearing ? 1'h0 : _GEN_122; // @[src/main/scala/rv32i/Sdram.scala 268:12 275:18]
  assign io_rdata = {io_rdata_hi,io_rdata_lo}; // @[src/main/scala/rv32i/Sdram.scala 267:23]
  assign io_mem_valid = clearing ? 1'h0 : _GEN_124; // @[src/main/scala/rv32i/Sdram.scala 269:16 275:18]
  assign io_mem_write = clearing ? 1'h0 : _GEN_128; // @[src/main/scala/rv32i/Sdram.scala 270:16 275:18]
  assign io_mem_addr = clearing ? _io_mem_addr_T : _GEN_129; // @[src/main/scala/rv32i/Sdram.scala 271:16 275:18]
  assign io_mem_wdata = io_wdata; // @[src/main/scala/rv32i/Sdram.scala 272:16]
  assign io_mem_wstrb = io_wstrb; // @[src/main/scala/rv32i/Sdram.scala 273:16]
  always @(posedge clock) begin
    if (tags_MPORT_en & tags_MPORT_mask) begin
      tags[tags_MPORT_addr] <= tags_MPORT_data; // @[src/main/scala/rv32i/Sdram.scala 238:25]
    end
    tags_tagOut_en_pipe_0 <= 1'h1;
    if (1'h1) begin
      tags_tagOut_addr_pipe_0 <= io_nextAddr[12:4];
    end
    if (data_0_MPORT_1_en & data_0_MPORT_1_mask) begin
      data_0[data_0_MPORT_1_addr] <= data_0_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
    end
    data_0_dataOut_en_pipe_0 <= 1'h1;
    if (1'h1) begin
      data_0_dataOut_addr_pipe_0 <= io_nextAddr[12:2];
    end
    if (data_1_MPORT_1_en & data_1_MPORT_1_mask) begin
      data_1[data_1_MPORT_1_addr] <= data_1_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
    end
    data_1_dataOut_en_pipe_0 <= 1'h1;
    if (1'h1) begin
      data_1_dataOut_addr_pipe_0 <= io_nextAddr[12:2];
    end
    if (data_2_MPORT_1_en & data_2_MPORT_1_mask) begin
      data_2[data_2_MPORT_1_addr] <= data_2_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
    end
    data_2_dataOut_en_pipe_0 <= 1'h1;
    if (1'h1) begin
      data_2_dataOut_addr_pipe_0 <= io_nextAddr[12:2];
    end
    if (data_3_MPORT_1_en & data_3_MPORT_1_mask) begin
      data_3[data_3_MPORT_1_addr] <= data_3_MPORT_1_data; // @[src/main/scala/rv32i/Sdram.scala 239:25]
    end
    data_3_dataOut_en_pipe_0 <= 1'h1;
    if (1'h1) begin
      data_3_dataOut_addr_pipe_0 <= io_nextAddr[12:2];
    end
    clearing <= reset | _GEN_134; // @[src/main/scala/rv32i/Sdram.scala 242:{25,25}]
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 243:25]
      clearIdx <= 9'h0; // @[src/main/scala/rv32i/Sdram.scala 243:25]
    end else if (clearing) begin // @[src/main/scala/rv32i/Sdram.scala 275:18]
      clearIdx <= _clearIdx_T_1; // @[src/main/scala/rv32i/Sdram.scala 277:14]
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 246:22]
      state <= 2'h0; // @[src/main/scala/rv32i/Sdram.scala 246:22]
    end else if (!(clearing)) begin // @[src/main/scala/rv32i/Sdram.scala 275:18]
      if (2'h0 == state) begin // @[src/main/scala/rv32i/Sdram.scala 280:19]
        if (io_en) begin // @[src/main/scala/rv32i/Sdram.scala 282:21]
          state <= _GEN_46;
        end
      end else if (2'h1 == state) begin // @[src/main/scala/rv32i/Sdram.scala 280:19]
        state <= _GEN_85;
      end else begin
        state <= _GEN_91;
      end
    end
    if (!(clearing)) begin // @[src/main/scala/rv32i/Sdram.scala 275:18]
      if (2'h0 == state) begin // @[src/main/scala/rv32i/Sdram.scala 280:19]
        if (io_en) begin // @[src/main/scala/rv32i/Sdram.scala 282:21]
          if (!(io_write)) begin // @[src/main/scala/rv32i/Sdram.scala 284:28]
            refillLine <= _GEN_45;
          end
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Sdram.scala 264:24]
      trusted_REG <= 1'h0; // @[src/main/scala/rv32i/Sdram.scala 264:24]
    end else begin
      trusted_REG <= ~(wTag | wData | clearing); // @[src/main/scala/rv32i/Sdram.scala 264:24]
    end
    readAt <= io_nextAddr[24:2]; // @[src/main/scala/rv32i/Sdram.scala 263:36]
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_MEM_INIT
  _RAND_0 = {1{`RANDOM}};
  for (initvar = 0; initvar < 512; initvar = initvar+1)
    tags[initvar] = _RAND_0[12:0];
  _RAND_3 = {1{`RANDOM}};
  for (initvar = 0; initvar < 2048; initvar = initvar+1)
    data_0[initvar] = _RAND_3[7:0];
  _RAND_6 = {1{`RANDOM}};
  for (initvar = 0; initvar < 2048; initvar = initvar+1)
    data_1[initvar] = _RAND_6[7:0];
  _RAND_9 = {1{`RANDOM}};
  for (initvar = 0; initvar < 2048; initvar = initvar+1)
    data_2[initvar] = _RAND_9[7:0];
  _RAND_12 = {1{`RANDOM}};
  for (initvar = 0; initvar < 2048; initvar = initvar+1)
    data_3[initvar] = _RAND_12[7:0];
`endif // RANDOMIZE_MEM_INIT
`ifdef RANDOMIZE_REG_INIT
  _RAND_1 = {1{`RANDOM}};
  tags_tagOut_en_pipe_0 = _RAND_1[0:0];
  _RAND_2 = {1{`RANDOM}};
  tags_tagOut_addr_pipe_0 = _RAND_2[8:0];
  _RAND_4 = {1{`RANDOM}};
  data_0_dataOut_en_pipe_0 = _RAND_4[0:0];
  _RAND_5 = {1{`RANDOM}};
  data_0_dataOut_addr_pipe_0 = _RAND_5[10:0];
  _RAND_7 = {1{`RANDOM}};
  data_1_dataOut_en_pipe_0 = _RAND_7[0:0];
  _RAND_8 = {1{`RANDOM}};
  data_1_dataOut_addr_pipe_0 = _RAND_8[10:0];
  _RAND_10 = {1{`RANDOM}};
  data_2_dataOut_en_pipe_0 = _RAND_10[0:0];
  _RAND_11 = {1{`RANDOM}};
  data_2_dataOut_addr_pipe_0 = _RAND_11[10:0];
  _RAND_13 = {1{`RANDOM}};
  data_3_dataOut_en_pipe_0 = _RAND_13[0:0];
  _RAND_14 = {1{`RANDOM}};
  data_3_dataOut_addr_pipe_0 = _RAND_14[10:0];
  _RAND_15 = {1{`RANDOM}};
  clearing = _RAND_15[0:0];
  _RAND_16 = {1{`RANDOM}};
  clearIdx = _RAND_16[8:0];
  _RAND_17 = {1{`RANDOM}};
  state = _RAND_17[1:0];
  _RAND_18 = {1{`RANDOM}};
  refillLine = _RAND_18[20:0];
  _RAND_19 = {1{`RANDOM}};
  trusted_REG = _RAND_19[0:0];
  _RAND_20 = {1{`RANDOM}};
  readAt = _RAND_20[22:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module UartTx(
  input        clock,
  input        reset,
  input        io_valid, // @[src/main/scala/rv32i/Uart.scala 10:14]
  input  [7:0] io_data, // @[src/main/scala/rv32i/Uart.scala 10:14]
  output       io_ready, // @[src/main/scala/rv32i/Uart.scala 10:14]
  output       io_tx // @[src/main/scala/rv32i/Uart.scala 10:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
`endif // RANDOMIZE_REG_INIT
  reg [9:0] shift; // @[src/main/scala/rv32i/Uart.scala 16:22]
  reg [3:0] bits; // @[src/main/scala/rv32i/Uart.scala 17:22]
  reg [7:0] count; // @[src/main/scala/rv32i/Uart.scala 18:22]
  wire [9:0] _shift_T = {1'h1,io_data,1'h0}; // @[src/main/scala/rv32i/Uart.scala 22:17]
  wire [9:0] _shift_T_2 = {1'h1,shift[9:1]}; // @[src/main/scala/rv32i/Uart.scala 28:19]
  wire [3:0] _bits_T_1 = bits - 4'h1; // @[src/main/scala/rv32i/Uart.scala 29:21]
  wire [7:0] _count_T_1 = count + 8'h1; // @[src/main/scala/rv32i/Uart.scala 30:34]
  assign io_ready = bits == 4'h0; // @[src/main/scala/rv32i/Uart.scala 19:20]
  assign io_tx = shift[0]; // @[src/main/scala/rv32i/Uart.scala 20:20]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 16:22]
      shift <= 10'h3ff; // @[src/main/scala/rv32i/Uart.scala 16:22]
    end else if (io_ready & io_valid) begin // @[src/main/scala/rv32i/Uart.scala 21:30]
      shift <= _shift_T; // @[src/main/scala/rv32i/Uart.scala 22:11]
    end else if (bits != 4'h0) begin // @[src/main/scala/rv32i/Uart.scala 25:28]
      if (count == 8'hd8) begin // @[src/main/scala/rv32i/Uart.scala 26:37]
        shift <= _shift_T_2; // @[src/main/scala/rv32i/Uart.scala 28:13]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 17:22]
      bits <= 4'h0; // @[src/main/scala/rv32i/Uart.scala 17:22]
    end else if (io_ready & io_valid) begin // @[src/main/scala/rv32i/Uart.scala 21:30]
      bits <= 4'ha; // @[src/main/scala/rv32i/Uart.scala 23:11]
    end else if (bits != 4'h0) begin // @[src/main/scala/rv32i/Uart.scala 25:28]
      if (count == 8'hd8) begin // @[src/main/scala/rv32i/Uart.scala 26:37]
        bits <= _bits_T_1; // @[src/main/scala/rv32i/Uart.scala 29:13]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 18:22]
      count <= 8'h0; // @[src/main/scala/rv32i/Uart.scala 18:22]
    end else if (io_ready & io_valid) begin // @[src/main/scala/rv32i/Uart.scala 21:30]
      count <= 8'h0; // @[src/main/scala/rv32i/Uart.scala 24:11]
    end else if (bits != 4'h0) begin // @[src/main/scala/rv32i/Uart.scala 25:28]
      if (count == 8'hd8) begin // @[src/main/scala/rv32i/Uart.scala 26:37]
        count <= 8'h0; // @[src/main/scala/rv32i/Uart.scala 27:13]
      end else begin
        count <= _count_T_1; // @[src/main/scala/rv32i/Uart.scala 30:25]
      end
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  shift = _RAND_0[9:0];
  _RAND_1 = {1{`RANDOM}};
  bits = _RAND_1[3:0];
  _RAND_2 = {1{`RANDOM}};
  count = _RAND_2[7:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module UartRx(
  input        clock,
  input        reset,
  input        io_rx, // @[src/main/scala/rv32i/Uart.scala 38:14]
  output       io_valid, // @[src/main/scala/rv32i/Uart.scala 38:14]
  output [7:0] io_data, // @[src/main/scala/rv32i/Uart.scala 38:14]
  input        io_take // @[src/main/scala/rv32i/Uart.scala 38:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
`endif // RANDOMIZE_REG_INIT
  reg  rxSync_REG; // @[src/main/scala/rv32i/Uart.scala 44:31]
  reg  rxSync; // @[src/main/scala/rv32i/Uart.scala 44:23]
  reg  busy; // @[src/main/scala/rv32i/Uart.scala 45:23]
  reg [8:0] count; // @[src/main/scala/rv32i/Uart.scala 46:23]
  reg [3:0] bitIdx; // @[src/main/scala/rv32i/Uart.scala 47:23]
  reg [7:0] shift; // @[src/main/scala/rv32i/Uart.scala 48:23]
  reg  full; // @[src/main/scala/rv32i/Uart.scala 49:23]
  reg [7:0] data; // @[src/main/scala/rv32i/Uart.scala 50:23]
  wire  _GEN_0 = io_take ? 1'h0 : full; // @[src/main/scala/rv32i/Uart.scala 51:17 49:23 51:24]
  wire  _GEN_1 = ~rxSync | busy; // @[src/main/scala/rv32i/Uart.scala 53:19 54:12 45:23]
  wire [7:0] _GEN_4 = rxSync ? shift : data; // @[src/main/scala/rv32i/Uart.scala 60:22 50:23 60:29]
  wire  _GEN_5 = rxSync | _GEN_0; // @[src/main/scala/rv32i/Uart.scala 60:{22,44}]
  wire [7:0] _shift_T_1 = {rxSync,shift[7:1]}; // @[src/main/scala/rv32i/Uart.scala 62:21]
  wire [3:0] _bitIdx_T_1 = bitIdx + 4'h1; // @[src/main/scala/rv32i/Uart.scala 63:26]
  wire [8:0] _count_T_1 = count - 9'h1; // @[src/main/scala/rv32i/Uart.scala 66:34]
  assign io_valid = full; // @[src/main/scala/rv32i/Uart.scala 68:12]
  assign io_data = data; // @[src/main/scala/rv32i/Uart.scala 69:12]
  always @(posedge clock) begin
    rxSync_REG <= reset | io_rx; // @[src/main/scala/rv32i/Uart.scala 44:{31,31,31}]
    rxSync <= reset | rxSync_REG; // @[src/main/scala/rv32i/Uart.scala 44:{23,23,23}]
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 45:23]
      busy <= 1'h0; // @[src/main/scala/rv32i/Uart.scala 45:23]
    end else if (~busy) begin // @[src/main/scala/rv32i/Uart.scala 52:15]
      busy <= _GEN_1;
    end else if (count == 9'h0) begin // @[src/main/scala/rv32i/Uart.scala 57:25]
      if (bitIdx == 4'h8) begin // @[src/main/scala/rv32i/Uart.scala 58:28]
        busy <= 1'h0; // @[src/main/scala/rv32i/Uart.scala 59:14]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 46:23]
      count <= 9'h0; // @[src/main/scala/rv32i/Uart.scala 46:23]
    end else if (~busy) begin // @[src/main/scala/rv32i/Uart.scala 52:15]
      if (~rxSync) begin // @[src/main/scala/rv32i/Uart.scala 53:19]
        count <= 9'h144; // @[src/main/scala/rv32i/Uart.scala 54:29]
      end
    end else if (count == 9'h0) begin // @[src/main/scala/rv32i/Uart.scala 57:25]
      if (!(bitIdx == 4'h8)) begin // @[src/main/scala/rv32i/Uart.scala 58:28]
        count <= 9'hd8; // @[src/main/scala/rv32i/Uart.scala 64:15]
      end
    end else begin
      count <= _count_T_1; // @[src/main/scala/rv32i/Uart.scala 66:25]
    end
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 47:23]
      bitIdx <= 4'h0; // @[src/main/scala/rv32i/Uart.scala 47:23]
    end else if (~busy) begin // @[src/main/scala/rv32i/Uart.scala 52:15]
      if (~rxSync) begin // @[src/main/scala/rv32i/Uart.scala 53:19]
        bitIdx <= 4'h0; // @[src/main/scala/rv32i/Uart.scala 54:64]
      end
    end else if (count == 9'h0) begin // @[src/main/scala/rv32i/Uart.scala 57:25]
      if (!(bitIdx == 4'h8)) begin // @[src/main/scala/rv32i/Uart.scala 58:28]
        bitIdx <= _bitIdx_T_1; // @[src/main/scala/rv32i/Uart.scala 63:16]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 48:23]
      shift <= 8'h0; // @[src/main/scala/rv32i/Uart.scala 48:23]
    end else if (!(~busy)) begin // @[src/main/scala/rv32i/Uart.scala 52:15]
      if (count == 9'h0) begin // @[src/main/scala/rv32i/Uart.scala 57:25]
        if (!(bitIdx == 4'h8)) begin // @[src/main/scala/rv32i/Uart.scala 58:28]
          shift <= _shift_T_1; // @[src/main/scala/rv32i/Uart.scala 62:15]
        end
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 49:23]
      full <= 1'h0; // @[src/main/scala/rv32i/Uart.scala 49:23]
    end else if (~busy) begin // @[src/main/scala/rv32i/Uart.scala 52:15]
      full <= _GEN_0;
    end else if (count == 9'h0) begin // @[src/main/scala/rv32i/Uart.scala 57:25]
      if (bitIdx == 4'h8) begin // @[src/main/scala/rv32i/Uart.scala 58:28]
        full <= _GEN_5;
      end else begin
        full <= _GEN_0;
      end
    end else begin
      full <= _GEN_0;
    end
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 50:23]
      data <= 8'h0; // @[src/main/scala/rv32i/Uart.scala 50:23]
    end else if (!(~busy)) begin // @[src/main/scala/rv32i/Uart.scala 52:15]
      if (count == 9'h0) begin // @[src/main/scala/rv32i/Uart.scala 57:25]
        if (bitIdx == 4'h8) begin // @[src/main/scala/rv32i/Uart.scala 58:28]
          data <= _GEN_4;
        end
      end
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  rxSync_REG = _RAND_0[0:0];
  _RAND_1 = {1{`RANDOM}};
  rxSync = _RAND_1[0:0];
  _RAND_2 = {1{`RANDOM}};
  busy = _RAND_2[0:0];
  _RAND_3 = {1{`RANDOM}};
  count = _RAND_3[8:0];
  _RAND_4 = {1{`RANDOM}};
  bitIdx = _RAND_4[3:0];
  _RAND_5 = {1{`RANDOM}};
  shift = _RAND_5[7:0];
  _RAND_6 = {1{`RANDOM}};
  full = _RAND_6[0:0];
  _RAND_7 = {1{`RANDOM}};
  data = _RAND_7[7:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module UartRxFifo(
  input        clock,
  input        reset,
  input        io_rx, // @[src/main/scala/rv32i/Uart.scala 79:14]
  output       io_valid, // @[src/main/scala/rv32i/Uart.scala 79:14]
  output [7:0] io_data, // @[src/main/scala/rv32i/Uart.scala 79:14]
  input        io_take, // @[src/main/scala/rv32i/Uart.scala 79:14]
  output       io_overflow // @[src/main/scala/rv32i/Uart.scala 79:14]
);
`ifdef RANDOMIZE_MEM_INIT
  reg [31:0] _RAND_0;
`endif // RANDOMIZE_MEM_INIT
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
`endif // RANDOMIZE_REG_INIT
  wire  rx_clock; // @[src/main/scala/rv32i/Uart.scala 86:18]
  wire  rx_reset; // @[src/main/scala/rv32i/Uart.scala 86:18]
  wire  rx_io_rx; // @[src/main/scala/rv32i/Uart.scala 86:18]
  wire  rx_io_valid; // @[src/main/scala/rv32i/Uart.scala 86:18]
  wire [7:0] rx_io_data; // @[src/main/scala/rv32i/Uart.scala 86:18]
  wire  rx_io_take; // @[src/main/scala/rv32i/Uart.scala 86:18]
  reg [7:0] mem [0:255]; // @[src/main/scala/rv32i/Uart.scala 91:18]
  wire  mem_io_data_MPORT_en; // @[src/main/scala/rv32i/Uart.scala 91:18]
  wire [7:0] mem_io_data_MPORT_addr; // @[src/main/scala/rv32i/Uart.scala 91:18]
  wire [7:0] mem_io_data_MPORT_data; // @[src/main/scala/rv32i/Uart.scala 91:18]
  wire [7:0] mem_MPORT_data; // @[src/main/scala/rv32i/Uart.scala 91:18]
  wire [7:0] mem_MPORT_addr; // @[src/main/scala/rv32i/Uart.scala 91:18]
  wire  mem_MPORT_mask; // @[src/main/scala/rv32i/Uart.scala 91:18]
  wire  mem_MPORT_en; // @[src/main/scala/rv32i/Uart.scala 91:18]
  reg [8:0] head; // @[src/main/scala/rv32i/Uart.scala 92:22]
  reg [8:0] tail; // @[src/main/scala/rv32i/Uart.scala 93:22]
  wire  empty = head == tail; // @[src/main/scala/rv32i/Uart.scala 94:20]
  wire  full = head[7:0] == tail[7:0] & head[8] != tail[8]; // @[src/main/scala/rv32i/Uart.scala 95:51]
  reg  ovf; // @[src/main/scala/rv32i/Uart.scala 96:22]
  wire  _T = ~full; // @[src/main/scala/rv32i/Uart.scala 99:10]
  wire [8:0] _head_T_1 = head + 9'h1; // @[src/main/scala/rv32i/Uart.scala 99:68]
  wire [8:0] _tail_T_1 = tail + 9'h1; // @[src/main/scala/rv32i/Uart.scala 102:42]
  UartRx rx ( // @[src/main/scala/rv32i/Uart.scala 86:18]
    .clock(rx_clock),
    .reset(rx_reset),
    .io_rx(rx_io_rx),
    .io_valid(rx_io_valid),
    .io_data(rx_io_data),
    .io_take(rx_io_take)
  );
  assign mem_io_data_MPORT_en = 1'h1;
  assign mem_io_data_MPORT_addr = tail[7:0];
  assign mem_io_data_MPORT_data = mem[mem_io_data_MPORT_addr]; // @[src/main/scala/rv32i/Uart.scala 91:18]
  assign mem_MPORT_data = rx_io_data;
  assign mem_MPORT_addr = head[7:0];
  assign mem_MPORT_mask = 1'h1;
  assign mem_MPORT_en = rx_io_valid & _T;
  assign io_valid = ~empty; // @[src/main/scala/rv32i/Uart.scala 103:18]
  assign io_data = mem_io_data_MPORT_data; // @[src/main/scala/rv32i/Uart.scala 104:15]
  assign io_overflow = ovf; // @[src/main/scala/rv32i/Uart.scala 105:15]
  assign rx_clock = clock;
  assign rx_reset = reset;
  assign rx_io_rx = io_rx; // @[src/main/scala/rv32i/Uart.scala 87:12]
  assign rx_io_take = rx_io_valid; // @[src/main/scala/rv32i/Uart.scala 88:14]
  always @(posedge clock) begin
    if (mem_MPORT_en & mem_MPORT_mask) begin
      mem[mem_MPORT_addr] <= mem_MPORT_data; // @[src/main/scala/rv32i/Uart.scala 91:18]
    end
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 92:22]
      head <= 9'h0; // @[src/main/scala/rv32i/Uart.scala 92:22]
    end else if (rx_io_valid) begin // @[src/main/scala/rv32i/Uart.scala 98:21]
      if (~full) begin // @[src/main/scala/rv32i/Uart.scala 99:17]
        head <= _head_T_1; // @[src/main/scala/rv32i/Uart.scala 99:60]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 93:22]
      tail <= 9'h0; // @[src/main/scala/rv32i/Uart.scala 93:22]
    end else if (io_take & ~empty) begin // @[src/main/scala/rv32i/Uart.scala 102:27]
      tail <= _tail_T_1; // @[src/main/scala/rv32i/Uart.scala 102:34]
    end
    if (reset) begin // @[src/main/scala/rv32i/Uart.scala 96:22]
      ovf <= 1'h0; // @[src/main/scala/rv32i/Uart.scala 96:22]
    end else if (rx_io_valid) begin // @[src/main/scala/rv32i/Uart.scala 98:21]
      if (!(~full)) begin // @[src/main/scala/rv32i/Uart.scala 99:17]
        ovf <= 1'h1; // @[src/main/scala/rv32i/Uart.scala 100:24]
      end
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_MEM_INIT
  _RAND_0 = {1{`RANDOM}};
  for (initvar = 0; initvar < 256; initvar = initvar+1)
    mem[initvar] = _RAND_0[7:0];
`endif // RANDOMIZE_MEM_INIT
`ifdef RANDOMIZE_REG_INIT
  _RAND_1 = {1{`RANDOM}};
  head = _RAND_1[8:0];
  _RAND_2 = {1{`RANDOM}};
  tail = _RAND_2[8:0];
  _RAND_3 = {1{`RANDOM}};
  ovf = _RAND_3[0:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module SpiTx(
  input        clock,
  input        reset,
  input        io_wvalid, // @[src/main/scala/rv32i/Lcd.scala 20:14]
  input  [8:0] io_wdata, // @[src/main/scala/rv32i/Lcd.scala 20:14]
  output       io_ready, // @[src/main/scala/rv32i/Lcd.scala 20:14]
  output       io_idle, // @[src/main/scala/rv32i/Lcd.scala 20:14]
  output       io_sck, // @[src/main/scala/rv32i/Lcd.scala 20:14]
  output       io_mosi, // @[src/main/scala/rv32i/Lcd.scala 20:14]
  output       io_dc // @[src/main/scala/rv32i/Lcd.scala 20:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
`endif // RANDOMIZE_REG_INIT
  reg [8:0] hold; // @[src/main/scala/rv32i/Lcd.scala 29:25]
  reg  holdFull; // @[src/main/scala/rv32i/Lcd.scala 30:25]
  reg  busy; // @[src/main/scala/rv32i/Lcd.scala 31:25]
  reg [7:0] shift; // @[src/main/scala/rv32i/Lcd.scala 32:25]
  reg  dc; // @[src/main/scala/rv32i/Lcd.scala 33:25]
  reg [2:0] bit_; // @[src/main/scala/rv32i/Lcd.scala 34:25]
  reg [1:0] phase; // @[src/main/scala/rv32i/Lcd.scala 35:25]
  wire  _T = ~holdFull; // @[src/main/scala/rv32i/Lcd.scala 37:21]
  wire [8:0] _GEN_0 = io_wvalid & ~holdFull ? io_wdata : hold; // @[src/main/scala/rv32i/Lcd.scala 29:25 37:{32,39}]
  wire  _GEN_1 = io_wvalid & ~holdFull | holdFull; // @[src/main/scala/rv32i/Lcd.scala 30:25 37:{32,61}]
  wire  _T_2 = ~busy; // @[src/main/scala/rv32i/Lcd.scala 38:8]
  wire [7:0] _GEN_3 = holdFull ? hold[7:0] : shift; // @[src/main/scala/rv32i/Lcd.scala 39:20 40:13 32:25]
  wire  _GEN_5 = holdFull | busy; // @[src/main/scala/rv32i/Lcd.scala 39:20 31:25 40:48]
  wire [8:0] _shift_T_1 = {shift, 1'h0}; // @[src/main/scala/rv32i/Lcd.scala 47:22]
  wire [2:0] _bit_T_1 = bit_ + 3'h1; // @[src/main/scala/rv32i/Lcd.scala 48:18]
  wire [1:0] _phase_T_1 = phase + 2'h1; // @[src/main/scala/rv32i/Lcd.scala 50:34]
  wire [8:0] _GEN_12 = phase == 2'h3 ? _shift_T_1 : {{1'd0}, shift}; // @[src/main/scala/rv32i/Lcd.scala 45:41 47:13 32:25]
  wire [8:0] _GEN_15 = ~busy ? {{1'd0}, _GEN_3} : _GEN_12; // @[src/main/scala/rv32i/Lcd.scala 38:15]
  wire [8:0] _GEN_22 = reset ? 9'h0 : _GEN_15; // @[src/main/scala/rv32i/Lcd.scala 32:{25,25}]
  assign io_ready = ~holdFull; // @[src/main/scala/rv32i/Lcd.scala 52:15]
  assign io_idle = _T & _T_2; // @[src/main/scala/rv32i/Lcd.scala 53:25]
  assign io_sck = busy & phase >= 2'h2; // @[src/main/scala/rv32i/Lcd.scala 54:20]
  assign io_mosi = busy & shift[7]; // @[src/main/scala/rv32i/Lcd.scala 55:20]
  assign io_dc = dc; // @[src/main/scala/rv32i/Lcd.scala 56:12]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 29:25]
      hold <= 9'h0; // @[src/main/scala/rv32i/Lcd.scala 29:25]
    end else if (~busy) begin // @[src/main/scala/rv32i/Lcd.scala 38:15]
      if (holdFull) begin // @[src/main/scala/rv32i/Lcd.scala 39:20]
        if (io_wvalid) begin // @[src/main/scala/rv32i/Lcd.scala 42:23]
          hold <= io_wdata; // @[src/main/scala/rv32i/Lcd.scala 42:30]
        end else begin
          hold <= _GEN_0;
        end
      end else begin
        hold <= _GEN_0;
      end
    end else begin
      hold <= _GEN_0;
    end
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 30:25]
      holdFull <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 30:25]
    end else if (~busy) begin // @[src/main/scala/rv32i/Lcd.scala 38:15]
      if (holdFull) begin // @[src/main/scala/rv32i/Lcd.scala 39:20]
        holdFull <= io_wvalid; // @[src/main/scala/rv32i/Lcd.scala 41:16]
      end else begin
        holdFull <= _GEN_1;
      end
    end else begin
      holdFull <= _GEN_1;
    end
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 31:25]
      busy <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 31:25]
    end else if (~busy) begin // @[src/main/scala/rv32i/Lcd.scala 38:15]
      busy <= _GEN_5;
    end else if (phase == 2'h3) begin // @[src/main/scala/rv32i/Lcd.scala 45:41]
      if (bit_ == 3'h7) begin // @[src/main/scala/rv32i/Lcd.scala 49:25]
        busy <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 49:32]
      end
    end
    shift <= _GEN_22[7:0]; // @[src/main/scala/rv32i/Lcd.scala 32:{25,25}]
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 33:25]
      dc <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 33:25]
    end else if (~busy) begin // @[src/main/scala/rv32i/Lcd.scala 38:15]
      if (holdFull) begin // @[src/main/scala/rv32i/Lcd.scala 39:20]
        dc <= hold[8]; // @[src/main/scala/rv32i/Lcd.scala 40:31]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 34:25]
      bit_ <= 3'h0; // @[src/main/scala/rv32i/Lcd.scala 34:25]
    end else if (~busy) begin // @[src/main/scala/rv32i/Lcd.scala 38:15]
      if (holdFull) begin // @[src/main/scala/rv32i/Lcd.scala 39:20]
        bit_ <= 3'h0; // @[src/main/scala/rv32i/Lcd.scala 40:63]
      end
    end else if (phase == 2'h3) begin // @[src/main/scala/rv32i/Lcd.scala 45:41]
      bit_ <= _bit_T_1; // @[src/main/scala/rv32i/Lcd.scala 48:11]
    end
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 35:25]
      phase <= 2'h0; // @[src/main/scala/rv32i/Lcd.scala 35:25]
    end else if (~busy) begin // @[src/main/scala/rv32i/Lcd.scala 38:15]
      if (holdFull) begin // @[src/main/scala/rv32i/Lcd.scala 39:20]
        phase <= 2'h0; // @[src/main/scala/rv32i/Lcd.scala 40:77]
      end
    end else if (phase == 2'h3) begin // @[src/main/scala/rv32i/Lcd.scala 45:41]
      phase <= 2'h0; // @[src/main/scala/rv32i/Lcd.scala 46:13]
    end else begin
      phase <= _phase_T_1; // @[src/main/scala/rv32i/Lcd.scala 50:25]
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  hold = _RAND_0[8:0];
  _RAND_1 = {1{`RANDOM}};
  holdFull = _RAND_1[0:0];
  _RAND_2 = {1{`RANDOM}};
  busy = _RAND_2[0:0];
  _RAND_3 = {1{`RANDOM}};
  shift = _RAND_3[7:0];
  _RAND_4 = {1{`RANDOM}};
  dc = _RAND_4[0:0];
  _RAND_5 = {1{`RANDOM}};
  bit_ = _RAND_5[2:0];
  _RAND_6 = {1{`RANDOM}};
  phase = _RAND_6[1:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module LcdPins(
  input        clock,
  input        reset,
  input        io_csOn, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  input        io_rstOn, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  input  [1:0] io_place, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  input        io_sck, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  input        io_mosi, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  input        io_dc, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_0_0, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_0_1, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_0_2, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_0_3, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_0_4, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_0_5, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_0_6, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_0_7, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_1_0, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_1_1, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_1_2, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_1_3, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_1_4, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_1_5, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_1_6, // @[src/main/scala/rv32i/Lcd.scala 76:14]
  output       io_grp_1_7 // @[src/main/scala/rv32i/Lcd.scala 76:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
  reg [31:0] _RAND_9;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
  reg [31:0] _RAND_12;
  reg [31:0] _RAND_13;
  reg [31:0] _RAND_14;
  reg [31:0] _RAND_15;
`endif // RANDOMIZE_REG_INIT
  wire  sel_0 = io_place == 2'h0; // @[src/main/scala/rv32i/Lcd.scala 87:38]
  wire  sel_1 = io_place == 2'h1; // @[src/main/scala/rv32i/Lcd.scala 87:38]
  wire  q_0 = sel_0 ? ~io_csOn : 1'h1; // @[src/main/scala/rv32i/Lcd.scala 95:12]
  wire  q_1 = sel_0 & io_mosi; // @[src/main/scala/rv32i/Lcd.scala 96:16]
  wire  q_2 = sel_0 & io_dc; // @[src/main/scala/rv32i/Lcd.scala 97:16]
  wire  _q_T_2 = sel_1 ? ~io_rstOn : 1'h1; // @[src/main/scala/rv32i/Lcd.scala 98:32]
  wire  q_3 = sel_0 ? io_sck : _q_T_2; // @[src/main/scala/rv32i/Lcd.scala 98:12]
  reg  io_grp_0_0_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_0_1_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_0_2_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_0_3_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  wire  q_0_1 = sel_1 ? ~io_csOn : 1'h1; // @[src/main/scala/rv32i/Lcd.scala 95:12]
  wire  q_1_1 = sel_1 & io_mosi; // @[src/main/scala/rv32i/Lcd.scala 96:16]
  wire  q_2_1 = sel_1 & io_dc; // @[src/main/scala/rv32i/Lcd.scala 97:16]
  wire  _q_T_5 = sel_0 ? ~io_rstOn : 1'h1; // @[src/main/scala/rv32i/Lcd.scala 98:32]
  wire  q_3_1 = sel_1 ? io_sck : _q_T_5; // @[src/main/scala/rv32i/Lcd.scala 98:12]
  reg  io_grp_0_4_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_0_5_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_0_6_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_0_7_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  wire  sel_0_1 = io_place == 2'h2; // @[src/main/scala/rv32i/Lcd.scala 87:38]
  wire  sel_1_1 = io_place == 2'h3; // @[src/main/scala/rv32i/Lcd.scala 87:38]
  wire  q_0_2 = sel_0_1 ? ~io_csOn : 1'h1; // @[src/main/scala/rv32i/Lcd.scala 95:12]
  wire  q_1_2 = sel_0_1 & io_mosi; // @[src/main/scala/rv32i/Lcd.scala 96:16]
  wire  q_2_2 = sel_0_1 & io_dc; // @[src/main/scala/rv32i/Lcd.scala 97:16]
  wire  _q_T_8 = sel_1_1 ? ~io_rstOn : 1'h1; // @[src/main/scala/rv32i/Lcd.scala 98:32]
  wire  q_3_2 = sel_0_1 ? io_sck : _q_T_8; // @[src/main/scala/rv32i/Lcd.scala 98:12]
  reg  io_grp_1_0_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_1_1_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_1_2_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_1_3_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  wire  q_0_3 = sel_1_1 ? ~io_csOn : 1'h1; // @[src/main/scala/rv32i/Lcd.scala 95:12]
  wire  q_1_3 = sel_1_1 & io_mosi; // @[src/main/scala/rv32i/Lcd.scala 96:16]
  wire  q_2_3 = sel_1_1 & io_dc; // @[src/main/scala/rv32i/Lcd.scala 97:16]
  wire  _q_T_11 = sel_0_1 ? ~io_rstOn : 1'h1; // @[src/main/scala/rv32i/Lcd.scala 98:32]
  wire  q_3_3 = sel_1_1 ? io_sck : _q_T_11; // @[src/main/scala/rv32i/Lcd.scala 98:12]
  reg  io_grp_1_4_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_1_5_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_1_6_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  reg  io_grp_1_7_REG; // @[src/main/scala/rv32i/Lcd.scala 101:42]
  assign io_grp_0_0 = io_grp_0_0_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_0_1 = io_grp_0_1_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_0_2 = io_grp_0_2_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_0_3 = io_grp_0_3_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_0_4 = io_grp_0_4_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_0_5 = io_grp_0_5_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_0_6 = io_grp_0_6_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_0_7 = io_grp_0_7_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_1_0 = io_grp_1_0_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_1_1 = io_grp_1_1_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_1_2 = io_grp_1_2_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_1_3 = io_grp_1_3_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_1_4 = io_grp_1_4_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_1_5 = io_grp_1_5_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_1_6 = io_grp_1_6_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  assign io_grp_1_7 = io_grp_1_7_REG; // @[src/main/scala/rv32i/Lcd.scala 101:32]
  always @(posedge clock) begin
    io_grp_0_0_REG <= reset | q_0; // @[src/main/scala/rv32i/Lcd.scala 101:{42,42,42}]
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 101:42]
      io_grp_0_1_REG <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end else begin
      io_grp_0_1_REG <= q_1; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 101:42]
      io_grp_0_2_REG <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end else begin
      io_grp_0_2_REG <= q_2; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end
    io_grp_0_3_REG <= reset | q_3; // @[src/main/scala/rv32i/Lcd.scala 101:{42,42,42}]
    io_grp_0_4_REG <= reset | q_0_1; // @[src/main/scala/rv32i/Lcd.scala 101:{42,42,42}]
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 101:42]
      io_grp_0_5_REG <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end else begin
      io_grp_0_5_REG <= q_1_1; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 101:42]
      io_grp_0_6_REG <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end else begin
      io_grp_0_6_REG <= q_2_1; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end
    io_grp_0_7_REG <= reset | q_3_1; // @[src/main/scala/rv32i/Lcd.scala 101:{42,42,42}]
    io_grp_1_0_REG <= reset | q_0_2; // @[src/main/scala/rv32i/Lcd.scala 101:{42,42,42}]
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 101:42]
      io_grp_1_1_REG <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end else begin
      io_grp_1_1_REG <= q_1_2; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 101:42]
      io_grp_1_2_REG <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end else begin
      io_grp_1_2_REG <= q_2_2; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end
    io_grp_1_3_REG <= reset | q_3_2; // @[src/main/scala/rv32i/Lcd.scala 101:{42,42,42}]
    io_grp_1_4_REG <= reset | q_0_3; // @[src/main/scala/rv32i/Lcd.scala 101:{42,42,42}]
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 101:42]
      io_grp_1_5_REG <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end else begin
      io_grp_1_5_REG <= q_1_3; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end
    if (reset) begin // @[src/main/scala/rv32i/Lcd.scala 101:42]
      io_grp_1_6_REG <= 1'h0; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end else begin
      io_grp_1_6_REG <= q_2_3; // @[src/main/scala/rv32i/Lcd.scala 101:42]
    end
    io_grp_1_7_REG <= reset | q_3_3; // @[src/main/scala/rv32i/Lcd.scala 101:{42,42,42}]
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  io_grp_0_0_REG = _RAND_0[0:0];
  _RAND_1 = {1{`RANDOM}};
  io_grp_0_1_REG = _RAND_1[0:0];
  _RAND_2 = {1{`RANDOM}};
  io_grp_0_2_REG = _RAND_2[0:0];
  _RAND_3 = {1{`RANDOM}};
  io_grp_0_3_REG = _RAND_3[0:0];
  _RAND_4 = {1{`RANDOM}};
  io_grp_0_4_REG = _RAND_4[0:0];
  _RAND_5 = {1{`RANDOM}};
  io_grp_0_5_REG = _RAND_5[0:0];
  _RAND_6 = {1{`RANDOM}};
  io_grp_0_6_REG = _RAND_6[0:0];
  _RAND_7 = {1{`RANDOM}};
  io_grp_0_7_REG = _RAND_7[0:0];
  _RAND_8 = {1{`RANDOM}};
  io_grp_1_0_REG = _RAND_8[0:0];
  _RAND_9 = {1{`RANDOM}};
  io_grp_1_1_REG = _RAND_9[0:0];
  _RAND_10 = {1{`RANDOM}};
  io_grp_1_2_REG = _RAND_10[0:0];
  _RAND_11 = {1{`RANDOM}};
  io_grp_1_3_REG = _RAND_11[0:0];
  _RAND_12 = {1{`RANDOM}};
  io_grp_1_4_REG = _RAND_12[0:0];
  _RAND_13 = {1{`RANDOM}};
  io_grp_1_5_REG = _RAND_13[0:0];
  _RAND_14 = {1{`RANDOM}};
  io_grp_1_6_REG = _RAND_14[0:0];
  _RAND_15 = {1{`RANDOM}};
  io_grp_1_7_REG = _RAND_15[0:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module SpiMaster(
  input        clock,
  input        reset,
  input        io_wvalid, // @[src/main/scala/rv32i/Lora.scala 17:14]
  input  [7:0] io_wdata, // @[src/main/scala/rv32i/Lora.scala 17:14]
  output       io_done, // @[src/main/scala/rv32i/Lora.scala 17:14]
  output [7:0] io_rdata, // @[src/main/scala/rv32i/Lora.scala 17:14]
  output       io_sck, // @[src/main/scala/rv32i/Lora.scala 17:14]
  output       io_mosi, // @[src/main/scala/rv32i/Lora.scala 17:14]
  input        io_miso // @[src/main/scala/rv32i/Lora.scala 17:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
`endif // RANDOMIZE_REG_INIT
  reg  busy; // @[src/main/scala/rv32i/Lora.scala 26:22]
  reg [7:0] shift; // @[src/main/scala/rv32i/Lora.scala 27:22]
  reg [7:0] rx; // @[src/main/scala/rv32i/Lora.scala 28:22]
  reg [2:0] bit_; // @[src/main/scala/rv32i/Lora.scala 29:22]
  reg [2:0] phase; // @[src/main/scala/rv32i/Lora.scala 30:22]
  reg  misoS_REG; // @[src/main/scala/rv32i/Lora.scala 31:30]
  reg  misoS; // @[src/main/scala/rv32i/Lora.scala 31:22]
  wire [7:0] _GEN_0 = io_wvalid ? io_wdata : shift; // @[src/main/scala/rv32i/Lora.scala 34:21 27:22 34:29]
  wire  _GEN_1 = io_wvalid | busy; // @[src/main/scala/rv32i/Lora.scala 34:21 26:22 34:47]
  wire [7:0] _rx_T_1 = {rx[6:0],misoS}; // @[src/main/scala/rv32i/Lora.scala 38:16]
  wire [8:0] _shift_T = {shift, 1'h0}; // @[src/main/scala/rv32i/Lora.scala 39:22]
  wire [2:0] _bit_T_1 = bit_ + 3'h1; // @[src/main/scala/rv32i/Lora.scala 40:18]
  wire [2:0] _phase_T_1 = phase + 3'h1; // @[src/main/scala/rv32i/Lora.scala 42:34]
  wire [8:0] _GEN_7 = phase == 3'h5 ? _shift_T : {{1'd0}, shift}; // @[src/main/scala/rv32i/Lora.scala 36:41 39:13 27:22]
  wire [8:0] _GEN_10 = ~busy ? {{1'd0}, _GEN_0} : _GEN_7; // @[src/main/scala/rv32i/Lora.scala 33:15]
  wire [8:0] _GEN_15 = reset ? 9'h0 : _GEN_10; // @[src/main/scala/rv32i/Lora.scala 27:{22,22}]
  assign io_done = ~busy; // @[src/main/scala/rv32i/Lora.scala 44:15]
  assign io_rdata = rx; // @[src/main/scala/rv32i/Lora.scala 45:12]
  assign io_sck = busy & phase >= 3'h3; // @[src/main/scala/rv32i/Lora.scala 46:20]
  assign io_mosi = busy & shift[7]; // @[src/main/scala/rv32i/Lora.scala 47:20]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/Lora.scala 26:22]
      busy <= 1'h0; // @[src/main/scala/rv32i/Lora.scala 26:22]
    end else if (~busy) begin // @[src/main/scala/rv32i/Lora.scala 33:15]
      busy <= _GEN_1;
    end else if (phase == 3'h5) begin // @[src/main/scala/rv32i/Lora.scala 36:41]
      if (bit_ == 3'h7) begin // @[src/main/scala/rv32i/Lora.scala 41:25]
        busy <= 1'h0; // @[src/main/scala/rv32i/Lora.scala 41:32]
      end
    end
    shift <= _GEN_15[7:0]; // @[src/main/scala/rv32i/Lora.scala 27:{22,22}]
    if (reset) begin // @[src/main/scala/rv32i/Lora.scala 28:22]
      rx <= 8'h0; // @[src/main/scala/rv32i/Lora.scala 28:22]
    end else if (!(~busy)) begin // @[src/main/scala/rv32i/Lora.scala 33:15]
      if (phase == 3'h5) begin // @[src/main/scala/rv32i/Lora.scala 36:41]
        rx <= _rx_T_1; // @[src/main/scala/rv32i/Lora.scala 38:10]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Lora.scala 29:22]
      bit_ <= 3'h0; // @[src/main/scala/rv32i/Lora.scala 29:22]
    end else if (~busy) begin // @[src/main/scala/rv32i/Lora.scala 33:15]
      if (io_wvalid) begin // @[src/main/scala/rv32i/Lora.scala 34:21]
        bit_ <= 3'h0; // @[src/main/scala/rv32i/Lora.scala 34:62]
      end
    end else if (phase == 3'h5) begin // @[src/main/scala/rv32i/Lora.scala 36:41]
      bit_ <= _bit_T_1; // @[src/main/scala/rv32i/Lora.scala 40:11]
    end
    if (reset) begin // @[src/main/scala/rv32i/Lora.scala 30:22]
      phase <= 3'h0; // @[src/main/scala/rv32i/Lora.scala 30:22]
    end else if (~busy) begin // @[src/main/scala/rv32i/Lora.scala 33:15]
      if (io_wvalid) begin // @[src/main/scala/rv32i/Lora.scala 34:21]
        phase <= 3'h0; // @[src/main/scala/rv32i/Lora.scala 34:76]
      end
    end else if (phase == 3'h5) begin // @[src/main/scala/rv32i/Lora.scala 36:41]
      phase <= 3'h0; // @[src/main/scala/rv32i/Lora.scala 37:13]
    end else begin
      phase <= _phase_T_1; // @[src/main/scala/rv32i/Lora.scala 42:25]
    end
    if (reset) begin // @[src/main/scala/rv32i/Lora.scala 31:30]
      misoS_REG <= 1'h0; // @[src/main/scala/rv32i/Lora.scala 31:30]
    end else begin
      misoS_REG <= io_miso; // @[src/main/scala/rv32i/Lora.scala 31:30]
    end
    if (reset) begin // @[src/main/scala/rv32i/Lora.scala 31:22]
      misoS <= 1'h0; // @[src/main/scala/rv32i/Lora.scala 31:22]
    end else begin
      misoS <= misoS_REG; // @[src/main/scala/rv32i/Lora.scala 31:22]
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  busy = _RAND_0[0:0];
  _RAND_1 = {1{`RANDOM}};
  shift = _RAND_1[7:0];
  _RAND_2 = {1{`RANDOM}};
  rx = _RAND_2[7:0];
  _RAND_3 = {1{`RANDOM}};
  bit_ = _RAND_3[2:0];
  _RAND_4 = {1{`RANDOM}};
  phase = _RAND_4[2:0];
  _RAND_5 = {1{`RANDOM}};
  misoS_REG = _RAND_5[0:0];
  _RAND_6 = {1{`RANDOM}};
  misoS = _RAND_6[0:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module TmdsEncoder(
  input        clock,
  input        reset,
  input  [7:0] io_data, // @[src/main/scala/rv32i/Hdmi.scala 75:14]
  input  [1:0] io_c, // @[src/main/scala/rv32i/Hdmi.scala 75:14]
  input        io_de, // @[src/main/scala/rv32i/Hdmi.scala 75:14]
  output [9:0] io_out // @[src/main/scala/rv32i/Hdmi.scala 75:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
`endif // RANDOMIZE_REG_INIT
  wire [1:0] _n1_T_8 = io_data[0] + io_data[1]; // @[src/main/scala/rv32i/Hdmi.scala 83:20]
  wire [1:0] _n1_T_10 = io_data[2] + io_data[3]; // @[src/main/scala/rv32i/Hdmi.scala 83:20]
  wire [2:0] _n1_T_12 = _n1_T_8 + _n1_T_10; // @[src/main/scala/rv32i/Hdmi.scala 83:20]
  wire [1:0] _n1_T_14 = io_data[4] + io_data[5]; // @[src/main/scala/rv32i/Hdmi.scala 83:20]
  wire [1:0] _n1_T_16 = io_data[6] + io_data[7]; // @[src/main/scala/rv32i/Hdmi.scala 83:20]
  wire [2:0] _n1_T_18 = _n1_T_14 + _n1_T_16; // @[src/main/scala/rv32i/Hdmi.scala 83:20]
  wire [3:0] n1 = _n1_T_12 + _n1_T_18; // @[src/main/scala/rv32i/Hdmi.scala 83:20]
  wire  useXnor = n1 > 4'h4 | n1 == 4'h4 & ~io_data[0]; // @[src/main/scala/rv32i/Hdmi.scala 84:26]
  wire  qm_1 = useXnor ? ~(io_data[0] ^ io_data[1]) : io_data[0] ^ io_data[1]; // @[src/main/scala/rv32i/Hdmi.scala 87:36]
  wire  qm_2 = useXnor ? ~(qm_1 ^ io_data[2]) : qm_1 ^ io_data[2]; // @[src/main/scala/rv32i/Hdmi.scala 87:36]
  wire  qm_3 = useXnor ? ~(qm_2 ^ io_data[3]) : qm_2 ^ io_data[3]; // @[src/main/scala/rv32i/Hdmi.scala 87:36]
  wire  qm_4 = useXnor ? ~(qm_3 ^ io_data[4]) : qm_3 ^ io_data[4]; // @[src/main/scala/rv32i/Hdmi.scala 87:36]
  wire  qm_5 = useXnor ? ~(qm_4 ^ io_data[5]) : qm_4 ^ io_data[5]; // @[src/main/scala/rv32i/Hdmi.scala 87:36]
  wire  qm_6 = useXnor ? ~(qm_5 ^ io_data[6]) : qm_5 ^ io_data[6]; // @[src/main/scala/rv32i/Hdmi.scala 87:36]
  wire  qm_7 = useXnor ? ~(qm_6 ^ io_data[7]) : qm_6 ^ io_data[7]; // @[src/main/scala/rv32i/Hdmi.scala 87:36]
  wire  _qm1_T = ~useXnor; // @[src/main/scala/rv32i/Hdmi.scala 88:25]
  wire [7:0] _qm1_T_1 = {qm_7,qm_6,qm_5,qm_4,qm_3,qm_2,qm_1,io_data[0]}; // @[src/main/scala/rv32i/Hdmi.scala 88:38]
  reg [8:0] qm1; // @[src/main/scala/rv32i/Hdmi.scala 88:20]
  reg  de1; // @[src/main/scala/rv32i/Hdmi.scala 89:20]
  reg [1:0] c1; // @[src/main/scala/rv32i/Hdmi.scala 90:20]
  reg [8:0] qm2; // @[src/main/scala/rv32i/Hdmi.scala 93:21]
  wire [1:0] _diff_T_9 = qm1[0] + qm1[1]; // @[src/main/scala/rv32i/Hdmi.scala 94:32]
  wire [1:0] _diff_T_11 = qm1[2] + qm1[3]; // @[src/main/scala/rv32i/Hdmi.scala 94:32]
  wire [2:0] _diff_T_13 = _diff_T_9 + _diff_T_11; // @[src/main/scala/rv32i/Hdmi.scala 94:32]
  wire [1:0] _diff_T_15 = qm1[4] + qm1[5]; // @[src/main/scala/rv32i/Hdmi.scala 94:32]
  wire [1:0] _diff_T_17 = qm1[6] + qm1[7]; // @[src/main/scala/rv32i/Hdmi.scala 94:32]
  wire [2:0] _diff_T_19 = _diff_T_15 + _diff_T_17; // @[src/main/scala/rv32i/Hdmi.scala 94:32]
  wire [3:0] _diff_T_21 = _diff_T_13 + _diff_T_19; // @[src/main/scala/rv32i/Hdmi.scala 94:32]
  wire [4:0] _diff_T_23 = {1'b0,$signed(_diff_T_21)}; // @[src/main/scala/rv32i/Hdmi.scala 94:44]
  wire [5:0] _diff_T_24 = {$signed(_diff_T_23), 1'h0}; // @[src/main/scala/rv32i/Hdmi.scala 94:49]
  reg [5:0] diff; // @[src/main/scala/rv32i/Hdmi.scala 94:21]
  reg  de2; // @[src/main/scala/rv32i/Hdmi.scala 95:21]
  reg [1:0] c2; // @[src/main/scala/rv32i/Hdmi.scala 96:21]
  reg [5:0] cnt; // @[src/main/scala/rv32i/Hdmi.scala 99:21]
  wire  q8 = qm2[8]; // @[src/main/scala/rv32i/Hdmi.scala 100:17]
  wire [7:0] q = qm2[7:0]; // @[src/main/scala/rv32i/Hdmi.scala 101:17]
  reg [9:0] out; // @[src/main/scala/rv32i/Hdmi.scala 102:21]
  wire [9:0] _out_T_3 = 2'h1 == c2 ? 10'hab : 10'h354; // @[src/main/scala/rv32i/Hdmi.scala 104:42]
  wire  _out_T_8 = ~q8; // @[src/main/scala/rv32i/Hdmi.scala 108:16]
  wire [7:0] _out_T_9 = ~q; // @[src/main/scala/rv32i/Hdmi.scala 108:36]
  wire [7:0] _out_T_10 = q8 ? q : _out_T_9; // @[src/main/scala/rv32i/Hdmi.scala 108:28]
  wire [9:0] _out_T_11 = {_out_T_8,q8,_out_T_10}; // @[src/main/scala/rv32i/Hdmi.scala 108:15]
  wire [5:0] _cnt_T_2 = $signed(cnt) + $signed(diff); // @[src/main/scala/rv32i/Hdmi.scala 109:24]
  wire [5:0] _cnt_T_5 = $signed(cnt) - $signed(diff); // @[src/main/scala/rv32i/Hdmi.scala 109:36]
  wire [9:0] _out_T_13 = {1'h1,q8,_out_T_9}; // @[src/main/scala/rv32i/Hdmi.scala 111:15]
  wire [2:0] _cnt_T_7 = q8 ? $signed(3'sh2) : $signed(3'sh0); // @[src/main/scala/rv32i/Hdmi.scala 112:21]
  wire [5:0] _GEN_6 = {{3{_cnt_T_7[2]}},_cnt_T_7}; // @[src/main/scala/rv32i/Hdmi.scala 112:16]
  wire [5:0] _cnt_T_10 = $signed(cnt) + $signed(_GEN_6); // @[src/main/scala/rv32i/Hdmi.scala 112:16]
  wire [5:0] _cnt_T_13 = $signed(_cnt_T_10) - $signed(diff); // @[src/main/scala/rv32i/Hdmi.scala 112:36]
  wire [9:0] _out_T_14 = {1'h0,q8,q}; // @[src/main/scala/rv32i/Hdmi.scala 114:15]
  wire [2:0] _cnt_T_14 = q8 ? $signed(3'sh0) : $signed(3'sh2); // @[src/main/scala/rv32i/Hdmi.scala 115:21]
  wire [5:0] _GEN_7 = {{3{_cnt_T_14[2]}},_cnt_T_14}; // @[src/main/scala/rv32i/Hdmi.scala 115:16]
  wire [5:0] _cnt_T_17 = $signed(cnt) - $signed(_GEN_7); // @[src/main/scala/rv32i/Hdmi.scala 115:16]
  wire [5:0] _cnt_T_20 = $signed(_cnt_T_17) + $signed(diff); // @[src/main/scala/rv32i/Hdmi.scala 115:36]
  assign io_out = out; // @[src/main/scala/rv32i/Hdmi.scala 117:10]
  always @(posedge clock) begin
    qm1 <= {_qm1_T,_qm1_T_1}; // @[src/main/scala/rv32i/Hdmi.scala 88:24]
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 89:20]
      de1 <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 89:20]
    end else begin
      de1 <= io_de; // @[src/main/scala/rv32i/Hdmi.scala 89:20]
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 90:20]
      c1 <= 2'h0; // @[src/main/scala/rv32i/Hdmi.scala 90:20]
    end else begin
      c1 <= io_c; // @[src/main/scala/rv32i/Hdmi.scala 90:20]
    end
    qm2 <= qm1; // @[src/main/scala/rv32i/Hdmi.scala 93:21]
    diff <= $signed(_diff_T_24) - 6'sh8; // @[src/main/scala/rv32i/Hdmi.scala 94:55]
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 95:21]
      de2 <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 95:21]
    end else begin
      de2 <= de1; // @[src/main/scala/rv32i/Hdmi.scala 95:21]
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 96:21]
      c2 <= 2'h0; // @[src/main/scala/rv32i/Hdmi.scala 96:21]
    end else begin
      c2 <= c1; // @[src/main/scala/rv32i/Hdmi.scala 96:21]
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 99:21]
      cnt <= 6'sh0; // @[src/main/scala/rv32i/Hdmi.scala 99:21]
    end else if (~de2) begin // @[src/main/scala/rv32i/Hdmi.scala 103:14]
      cnt <= 6'sh0; // @[src/main/scala/rv32i/Hdmi.scala 106:9]
    end else if ($signed(cnt) == 6'sh0 | $signed(diff) == 6'sh0) begin // @[src/main/scala/rv32i/Hdmi.scala 107:43]
      if (q8) begin // @[src/main/scala/rv32i/Hdmi.scala 109:15]
        cnt <= _cnt_T_2;
      end else begin
        cnt <= _cnt_T_5;
      end
    end else if ($signed(cnt) > 6'sh0 & $signed(diff) > 6'sh0 | $signed(cnt) < 6'sh0 & $signed(diff) < 6'sh0) begin // @[src/main/scala/rv32i/Hdmi.scala 110:70]
      cnt <= _cnt_T_13; // @[src/main/scala/rv32i/Hdmi.scala 112:9]
    end else begin
      cnt <= _cnt_T_20; // @[src/main/scala/rv32i/Hdmi.scala 115:9]
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 102:21]
      out <= 10'h0; // @[src/main/scala/rv32i/Hdmi.scala 102:21]
    end else if (~de2) begin // @[src/main/scala/rv32i/Hdmi.scala 103:14]
      if (2'h3 == c2) begin // @[src/main/scala/rv32i/Hdmi.scala 104:42]
        out <= 10'h2ab;
      end else if (2'h2 == c2) begin // @[src/main/scala/rv32i/Hdmi.scala 104:42]
        out <= 10'h154;
      end else begin
        out <= _out_T_3;
      end
    end else if ($signed(cnt) == 6'sh0 | $signed(diff) == 6'sh0) begin // @[src/main/scala/rv32i/Hdmi.scala 107:43]
      out <= _out_T_11; // @[src/main/scala/rv32i/Hdmi.scala 108:9]
    end else if ($signed(cnt) > 6'sh0 & $signed(diff) > 6'sh0 | $signed(cnt) < 6'sh0 & $signed(diff) < 6'sh0) begin // @[src/main/scala/rv32i/Hdmi.scala 110:70]
      out <= _out_T_13; // @[src/main/scala/rv32i/Hdmi.scala 111:9]
    end else begin
      out <= _out_T_14; // @[src/main/scala/rv32i/Hdmi.scala 114:9]
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  qm1 = _RAND_0[8:0];
  _RAND_1 = {1{`RANDOM}};
  de1 = _RAND_1[0:0];
  _RAND_2 = {1{`RANDOM}};
  c1 = _RAND_2[1:0];
  _RAND_3 = {1{`RANDOM}};
  qm2 = _RAND_3[8:0];
  _RAND_4 = {1{`RANDOM}};
  diff = _RAND_4[5:0];
  _RAND_5 = {1{`RANDOM}};
  de2 = _RAND_5[0:0];
  _RAND_6 = {1{`RANDOM}};
  c2 = _RAND_6[1:0];
  _RAND_7 = {1{`RANDOM}};
  cnt = _RAND_7[5:0];
  _RAND_8 = {1{`RANDOM}};
  out = _RAND_8[9:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module Video(
  input         clock,
  input         reset,
  input         io_pixClk, // @[src/main/scala/rv32i/Hdmi.scala 129:14]
  input         io_pixRst, // @[src/main/scala/rv32i/Hdmi.scala 129:14]
  input         io_sel, // @[src/main/scala/rv32i/Hdmi.scala 129:14]
  input         io_we, // @[src/main/scala/rv32i/Hdmi.scala 129:14]
  input  [15:0] io_addr, // @[src/main/scala/rv32i/Hdmi.scala 129:14]
  input  [31:0] io_wdata, // @[src/main/scala/rv32i/Hdmi.scala 129:14]
  output [31:0] io_rdata, // @[src/main/scala/rv32i/Hdmi.scala 129:14]
  output [9:0]  io_tmds_0, // @[src/main/scala/rv32i/Hdmi.scala 129:14]
  output [9:0]  io_tmds_1, // @[src/main/scala/rv32i/Hdmi.scala 129:14]
  output [9:0]  io_tmds_2 // @[src/main/scala/rv32i/Hdmi.scala 129:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
  reg [31:0] _RAND_9;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
  reg [31:0] _RAND_12;
  reg [31:0] _RAND_13;
  reg [31:0] _RAND_14;
  reg [31:0] _RAND_15;
  reg [31:0] _RAND_16;
  reg [31:0] _RAND_17;
  reg [31:0] _RAND_18;
  reg [31:0] _RAND_19;
  reg [31:0] _RAND_20;
  reg [31:0] _RAND_21;
  reg [31:0] _RAND_22;
  reg [31:0] _RAND_23;
  reg [31:0] _RAND_24;
  reg [31:0] _RAND_25;
  reg [31:0] _RAND_26;
  reg [31:0] _RAND_27;
  reg [31:0] _RAND_28;
  reg [31:0] _RAND_29;
  reg [31:0] _RAND_30;
  reg [31:0] _RAND_31;
  reg [31:0] _RAND_32;
  reg [31:0] _RAND_33;
  reg [31:0] _RAND_34;
  reg [31:0] _RAND_35;
  reg [31:0] _RAND_36;
  reg [31:0] _RAND_37;
  reg [31:0] _RAND_38;
  reg [31:0] _RAND_39;
  reg [31:0] _RAND_40;
  reg [31:0] _RAND_41;
  reg [31:0] _RAND_42;
  reg [31:0] _RAND_43;
  reg [31:0] _RAND_44;
  reg [31:0] _RAND_45;
  reg [31:0] _RAND_46;
  reg [31:0] _RAND_47;
  reg [31:0] _RAND_48;
  reg [31:0] _RAND_49;
`endif // RANDOMIZE_REG_INIT
  wire  ram_wclk; // @[src/main/scala/rv32i/Hdmi.scala 152:19]
  wire  ram_we; // @[src/main/scala/rv32i/Hdmi.scala 152:19]
  wire [12:0] ram_waddr; // @[src/main/scala/rv32i/Hdmi.scala 152:19]
  wire [31:0] ram_wdata; // @[src/main/scala/rv32i/Hdmi.scala 152:19]
  wire  ram_rclk; // @[src/main/scala/rv32i/Hdmi.scala 152:19]
  wire [12:0] ram_raddr; // @[src/main/scala/rv32i/Hdmi.scala 152:19]
  wire [31:0] ram_rdata; // @[src/main/scala/rv32i/Hdmi.scala 152:19]
  wire  enc_0_clock; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire  enc_0_reset; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire [7:0] enc_0_io_data; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire [1:0] enc_0_io_c; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire  enc_0_io_de; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire [9:0] enc_0_io_out; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire  enc_1_clock; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire  enc_1_reset; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire [7:0] enc_1_io_data; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire [1:0] enc_1_io_c; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire  enc_1_io_de; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire [9:0] enc_1_io_out; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire  enc_2_clock; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire  enc_2_reset; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire [7:0] enc_2_io_data; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire [1:0] enc_2_io_c; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire  enc_2_io_de; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  wire [9:0] enc_2_io_out; // @[src/main/scala/rv32i/Hdmi.scala 195:33]
  reg [23:0] palette_0; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_1; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_2; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_3; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_4; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_5; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_6; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_7; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_8; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_9; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_10; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_11; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_12; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_13; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_14; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg [23:0] palette_15; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
  reg  enable; // @[src/main/scala/rv32i/Hdmi.scala 149:24]
  wire  isFb = ~io_addr[15]; // @[src/main/scala/rv32i/Hdmi.scala 150:17]
  wire  write = io_sel & io_we; // @[src/main/scala/rv32i/Hdmi.scala 151:24]
  wire  _T_1 = io_addr[15:6] == 10'h200; // @[src/main/scala/rv32i/Hdmi.scala 157:32]
  wire  _T_4 = io_addr == 16'h8040; // @[src/main/scala/rv32i/Hdmi.scala 158:25]
  reg [11:0] h; // @[src/main/scala/rv32i/Hdmi.scala 162:20]
  reg [10:0] v; // @[src/main/scala/rv32i/Hdmi.scala 163:20]
  wire  lineEnd = h == 12'h671; // @[src/main/scala/rv32i/Hdmi.scala 164:21]
  wire [11:0] _h_T_1 = h + 12'h1; // @[src/main/scala/rv32i/Hdmi.scala 165:30]
  wire [10:0] _v_T_2 = v + 11'h1; // @[src/main/scala/rv32i/Hdmi.scala 166:64]
  wire  hsA = h >= 12'h56e & h < 12'h596; // @[src/main/scala/rv32i/Hdmi.scala 170:52]
  wire  vsA = v >= 11'h2d5 & v < 11'h2da; // @[src/main/scala/rv32i/Hdmi.scala 171:52]
  wire  _deA_T = h < 12'h500; // @[src/main/scala/rv32i/Hdmi.scala 172:17]
  wire  _deA_T_1 = v < 11'h2d0; // @[src/main/scala/rv32i/Hdmi.scala 172:39]
  wire  deA = h < 12'h500 & v < 11'h2d0; // @[src/main/scala/rv32i/Hdmi.scala 172:34]
  wire [11:0] xs = h - 12'h0; // @[src/main/scala/rv32i/Hdmi.scala 174:17]
  wire [10:0] ys = v - 11'h0; // @[src/main/scala/rv32i/Hdmi.scala 175:17]
  wire  _inA_T_3 = deA & _deA_T; // @[src/main/scala/rv32i/Hdmi.scala 176:39]
  wire  inA = _inA_T_3 & _deA_T_1; // @[src/main/scala/rv32i/Hdmi.scala 177:32]
  wire [8:0] fx = xs[10:2]; // @[src/main/scala/rv32i/Hdmi.scala 178:25]
  wire [7:0] fy = ys[9:2]; // @[src/main/scala/rv32i/Hdmi.scala 179:25]
  wire [12:0] _ram_io_raddr_T = {fy, 5'h0}; // @[src/main/scala/rv32i/Hdmi.scala 181:35]
  wire [10:0] _ram_io_raddr_T_1 = {fy, 3'h0}; // @[src/main/scala/rv32i/Hdmi.scala 181:55]
  wire [12:0] _GEN_67 = {{2'd0}, _ram_io_raddr_T_1}; // @[src/main/scala/rv32i/Hdmi.scala 181:48]
  wire [13:0] _ram_io_raddr_T_2 = _ram_io_raddr_T + _GEN_67; // @[src/main/scala/rv32i/Hdmi.scala 181:48]
  wire [13:0] _GEN_68 = {{8'd0}, fx[8:3]}; // @[src/main/scala/rv32i/Hdmi.scala 181:68]
  wire [14:0] _ram_io_raddr_T_4 = _ram_io_raddr_T_2 + _GEN_68; // @[src/main/scala/rv32i/Hdmi.scala 181:68]
  reg [31:0] wordC; // @[src/main/scala/rv32i/Hdmi.scala 183:24]
  reg [2:0] nibC_r; // @[src/main/scala/rv32i/Hdmi.scala 185:30]
  reg [2:0] nibC; // @[src/main/scala/rv32i/Hdmi.scala 185:30]
  reg  on_REG; // @[src/main/scala/rv32i/Hdmi.scala 186:32]
  reg  on; // @[src/main/scala/rv32i/Hdmi.scala 186:24]
  wire [4:0] _idxD_T = {nibC,2'h0}; // @[src/main/scala/rv32i/Hdmi.scala 187:41]
  wire [31:0] _idxD_T_1 = wordC >> _idxD_T; // @[src/main/scala/rv32i/Hdmi.scala 187:32]
  reg [3:0] idxD; // @[src/main/scala/rv32i/Hdmi.scala 187:24]
  reg  inD_r; // @[src/main/scala/rv32i/Hdmi.scala 189:30]
  reg  inD_r_1; // @[src/main/scala/rv32i/Hdmi.scala 189:30]
  reg  inD; // @[src/main/scala/rv32i/Hdmi.scala 189:30]
  wire [23:0] _GEN_40 = 4'h1 == idxD ? palette_1 : palette_0; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_41 = 4'h2 == idxD ? palette_2 : _GEN_40; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_42 = 4'h3 == idxD ? palette_3 : _GEN_41; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_43 = 4'h4 == idxD ? palette_4 : _GEN_42; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_44 = 4'h5 == idxD ? palette_5 : _GEN_43; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_45 = 4'h6 == idxD ? palette_6 : _GEN_44; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_46 = 4'h7 == idxD ? palette_7 : _GEN_45; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_47 = 4'h8 == idxD ? palette_8 : _GEN_46; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_48 = 4'h9 == idxD ? palette_9 : _GEN_47; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_49 = 4'ha == idxD ? palette_10 : _GEN_48; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_50 = 4'hb == idxD ? palette_11 : _GEN_49; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_51 = 4'hc == idxD ? palette_12 : _GEN_50; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  wire [23:0] _GEN_52 = 4'hd == idxD ? palette_13 : _GEN_51; // @[src/main/scala/rv32i/Hdmi.scala 190:{28,28}]
  reg [23:0] rgbE; // @[src/main/scala/rv32i/Hdmi.scala 190:24]
  reg  deE_r; // @[src/main/scala/rv32i/Hdmi.scala 192:28]
  reg  deE_r_1; // @[src/main/scala/rv32i/Hdmi.scala 192:28]
  reg  deE_r_2; // @[src/main/scala/rv32i/Hdmi.scala 192:28]
  reg  deE; // @[src/main/scala/rv32i/Hdmi.scala 192:28]
  reg  hsE_r; // @[src/main/scala/rv32i/Hdmi.scala 193:28]
  reg  hsE_r_1; // @[src/main/scala/rv32i/Hdmi.scala 193:28]
  reg  hsE_r_2; // @[src/main/scala/rv32i/Hdmi.scala 193:28]
  reg  hsE; // @[src/main/scala/rv32i/Hdmi.scala 193:28]
  reg  vsE_r; // @[src/main/scala/rv32i/Hdmi.scala 194:28]
  reg  vsE_r_1; // @[src/main/scala/rv32i/Hdmi.scala 194:28]
  reg  vsE_r_2; // @[src/main/scala/rv32i/Hdmi.scala 194:28]
  reg  vsE; // @[src/main/scala/rv32i/Hdmi.scala 194:28]
  wire  vblank = v >= 11'h2d0; // @[src/main/scala/rv32i/Hdmi.scala 205:21]
  reg  vbStart_REG; // @[src/main/scala/rv32i/Hdmi.scala 206:26]
  wire  vbStart = vbStart_REG != vblank & vblank; // @[src/main/scala/rv32i/Hdmi.scala 206:55]
  reg  toggle; // @[src/main/scala/rv32i/Hdmi.scala 207:26]
  reg  tSync_REG; // @[src/main/scala/rv32i/Hdmi.scala 214:39]
  reg  tSync_REG_1; // @[src/main/scala/rv32i/Hdmi.scala 214:31]
  reg  tSync; // @[src/main/scala/rv32i/Hdmi.scala 214:23]
  reg  tPrev; // @[src/main/scala/rv32i/Hdmi.scala 215:23]
  reg [31:0] frames; // @[src/main/scala/rv32i/Hdmi.scala 216:23]
  wire [31:0] _frames_T_1 = frames + 32'h1; // @[src/main/scala/rv32i/Hdmi.scala 217:44]
  reg  vbSync_REG; // @[src/main/scala/rv32i/Hdmi.scala 218:31]
  reg  vbSync; // @[src/main/scala/rv32i/Hdmi.scala 218:23]
  wire [1:0] _io_rdata_T_4 = {vbSync,enable}; // @[src/main/scala/rv32i/Hdmi.scala 222:34]
  wire  _io_rdata_T_5 = io_addr == 16'h8044; // @[src/main/scala/rv32i/Hdmi.scala 223:14]
  wire  _io_rdata_T_6 = io_addr == 16'h8048; // @[src/main/scala/rv32i/Hdmi.scala 224:14]
  wire  _io_rdata_T_7 = io_addr == 16'h804c; // @[src/main/scala/rv32i/Hdmi.scala 225:14]
  wire [25:0] _io_rdata_T_8 = _io_rdata_T_7 ? 26'h2d00500 : 26'h0; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire [25:0] _io_rdata_T_9 = _io_rdata_T_6 ? 26'hb40140 : _io_rdata_T_8; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire [31:0] _io_rdata_T_10 = _io_rdata_T_5 ? frames : {{6'd0}, _io_rdata_T_9}; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire [31:0] _io_rdata_T_11 = _T_4 ? {{30'd0}, _io_rdata_T_4} : _io_rdata_T_10; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire [23:0] _GEN_79 = 4'h1 == io_addr[5:2] ? palette_1 : palette_0; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_80 = 4'h2 == io_addr[5:2] ? palette_2 : _GEN_79; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_81 = 4'h3 == io_addr[5:2] ? palette_3 : _GEN_80; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_82 = 4'h4 == io_addr[5:2] ? palette_4 : _GEN_81; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_83 = 4'h5 == io_addr[5:2] ? palette_5 : _GEN_82; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_84 = 4'h6 == io_addr[5:2] ? palette_6 : _GEN_83; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_85 = 4'h7 == io_addr[5:2] ? palette_7 : _GEN_84; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_86 = 4'h8 == io_addr[5:2] ? palette_8 : _GEN_85; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_87 = 4'h9 == io_addr[5:2] ? palette_9 : _GEN_86; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_88 = 4'ha == io_addr[5:2] ? palette_10 : _GEN_87; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_89 = 4'hb == io_addr[5:2] ? palette_11 : _GEN_88; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_90 = 4'hc == io_addr[5:2] ? palette_12 : _GEN_89; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_91 = 4'hd == io_addr[5:2] ? palette_13 : _GEN_90; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_92 = 4'he == io_addr[5:2] ? palette_14 : _GEN_91; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  wire [23:0] _GEN_93 = 4'hf == io_addr[5:2] ? palette_15 : _GEN_92; // @[src/main/scala/chisel3/util/Mux.scala 141:{16,16}]
  FbRam ram ( // @[src/main/scala/rv32i/Hdmi.scala 152:19]
    .wclk(ram_wclk),
    .we(ram_we),
    .waddr(ram_waddr),
    .wdata(ram_wdata),
    .rclk(ram_rclk),
    .raddr(ram_raddr),
    .rdata(ram_rdata)
  );
  TmdsEncoder enc_0 ( // @[src/main/scala/rv32i/Hdmi.scala 195:33]
    .clock(enc_0_clock),
    .reset(enc_0_reset),
    .io_data(enc_0_io_data),
    .io_c(enc_0_io_c),
    .io_de(enc_0_io_de),
    .io_out(enc_0_io_out)
  );
  TmdsEncoder enc_1 ( // @[src/main/scala/rv32i/Hdmi.scala 195:33]
    .clock(enc_1_clock),
    .reset(enc_1_reset),
    .io_data(enc_1_io_data),
    .io_c(enc_1_io_c),
    .io_de(enc_1_io_de),
    .io_out(enc_1_io_out)
  );
  TmdsEncoder enc_2 ( // @[src/main/scala/rv32i/Hdmi.scala 195:33]
    .clock(enc_2_clock),
    .reset(enc_2_reset),
    .io_data(enc_2_io_data),
    .io_c(enc_2_io_c),
    .io_de(enc_2_io_de),
    .io_out(enc_2_io_out)
  );
  assign io_rdata = _T_1 ? {{8'd0}, _GEN_93} : _io_rdata_T_11; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  assign io_tmds_0 = enc_0_io_out; // @[src/main/scala/rv32i/Hdmi.scala 209:{13,13}]
  assign io_tmds_1 = enc_1_io_out; // @[src/main/scala/rv32i/Hdmi.scala 209:{13,13}]
  assign io_tmds_2 = enc_2_io_out; // @[src/main/scala/rv32i/Hdmi.scala 209:{13,13}]
  assign ram_wclk = clock; // @[src/main/scala/rv32i/Hdmi.scala 153:16]
  assign ram_we = write & isFb; // @[src/main/scala/rv32i/Hdmi.scala 154:25]
  assign ram_waddr = io_addr[14:2]; // @[src/main/scala/rv32i/Hdmi.scala 155:26]
  assign ram_wdata = io_wdata; // @[src/main/scala/rv32i/Hdmi.scala 156:16]
  assign ram_rclk = io_pixClk; // @[src/main/scala/rv32i/Hdmi.scala 180:18]
  assign ram_raddr = inA ? _ram_io_raddr_T_4[12:0] : 13'h0; // @[src/main/scala/rv32i/Hdmi.scala 181:24]
  assign enc_0_clock = io_pixClk;
  assign enc_0_reset = io_pixRst;
  assign enc_0_io_data = rgbE[7:0]; // @[src/main/scala/rv32i/Hdmi.scala 197:24]
  assign enc_0_io_c = {vsE,hsE}; // @[src/main/scala/rv32i/Hdmi.scala 199:36]
  assign enc_0_io_de = deE; // @[src/main/scala/rv32i/Hdmi.scala 198:17]
  assign enc_1_clock = io_pixClk;
  assign enc_1_reset = io_pixRst;
  assign enc_1_io_data = rgbE[15:8]; // @[src/main/scala/rv32i/Hdmi.scala 197:24]
  assign enc_1_io_c = 2'h0; // @[src/main/scala/rv32i/Hdmi.scala 199:17]
  assign enc_1_io_de = deE; // @[src/main/scala/rv32i/Hdmi.scala 198:17]
  assign enc_2_clock = io_pixClk;
  assign enc_2_reset = io_pixRst;
  assign enc_2_io_data = rgbE[23:16]; // @[src/main/scala/rv32i/Hdmi.scala 197:24]
  assign enc_2_io_c = 2'h0; // @[src/main/scala/rv32i/Hdmi.scala 199:17]
  assign enc_2_io_de = deE; // @[src/main/scala/rv32i/Hdmi.scala 198:17]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_0 <= 24'h0; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'h0 == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_0 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_1 <= 24'haa; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'h1 == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_1 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_2 <= 24'haa00; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'h2 == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_2 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_3 <= 24'haaaa; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'h3 == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_3 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_4 <= 24'haa0000; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'h4 == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_4 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_5 <= 24'haa00aa; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'h5 == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_5 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_6 <= 24'haa5500; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'h6 == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_6 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_7 <= 24'haaaaaa; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'h7 == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_7 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_8 <= 24'h555555; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'h8 == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_8 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_9 <= 24'h5555ff; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'h9 == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_9 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_10 <= 24'h55ff55; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'ha == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_10 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_11 <= 24'h55ffff; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'hb == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_11 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_12 <= 24'hff5555; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'hc == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_12 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_13 <= 24'hff55ff; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'hd == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_13 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_14 <= 24'hffff55; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'he == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_14 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 147:24]
      palette_15 <= 24'hffffff; // @[src/main/scala/rv32i/Hdmi.scala 147:24]
    end else if (write & io_addr[15:6] == 10'h200) begin // @[src/main/scala/rv32i/Hdmi.scala 157:54]
      if (4'hf == io_addr[5:2]) begin // @[src/main/scala/rv32i/Hdmi.scala 157:79]
        palette_15 <= io_wdata[23:0]; // @[src/main/scala/rv32i/Hdmi.scala 157:79]
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 149:24]
      enable <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 149:24]
    end else if (write & io_addr == 16'h8040) begin // @[src/main/scala/rv32i/Hdmi.scala 158:37]
      enable <= io_wdata[0]; // @[src/main/scala/rv32i/Hdmi.scala 158:46]
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 214:39]
      tSync_REG <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 214:39]
    end else begin
      tSync_REG <= toggle; // @[src/main/scala/rv32i/Hdmi.scala 214:39]
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 214:31]
      tSync_REG_1 <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 214:31]
    end else begin
      tSync_REG_1 <= tSync_REG; // @[src/main/scala/rv32i/Hdmi.scala 214:31]
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 214:23]
      tSync <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 214:23]
    end else begin
      tSync <= tSync_REG_1; // @[src/main/scala/rv32i/Hdmi.scala 214:23]
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 215:23]
      tPrev <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 215:23]
    end else begin
      tPrev <= tSync; // @[src/main/scala/rv32i/Hdmi.scala 215:23]
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 216:23]
      frames <= 32'h0; // @[src/main/scala/rv32i/Hdmi.scala 216:23]
    end else if (tSync != tPrev) begin // @[src/main/scala/rv32i/Hdmi.scala 217:25]
      frames <= _frames_T_1; // @[src/main/scala/rv32i/Hdmi.scala 217:34]
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 218:31]
      vbSync_REG <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 218:31]
    end else begin
      vbSync_REG <= vblank; // @[src/main/scala/rv32i/Hdmi.scala 218:31]
    end
    if (reset) begin // @[src/main/scala/rv32i/Hdmi.scala 218:23]
      vbSync <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 218:23]
    end else begin
      vbSync <= vbSync_REG; // @[src/main/scala/rv32i/Hdmi.scala 218:23]
    end
  end
  always @(posedge io_pixClk) begin
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 162:20]
      h <= 12'h0; // @[src/main/scala/rv32i/Hdmi.scala 162:20]
    end else if (lineEnd) begin // @[src/main/scala/rv32i/Hdmi.scala 165:13]
      h <= 12'h0;
    end else begin
      h <= _h_T_1;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 163:20]
      v <= 11'h0; // @[src/main/scala/rv32i/Hdmi.scala 163:20]
    end else if (lineEnd) begin // @[src/main/scala/rv32i/Hdmi.scala 166:19]
      if (v == 11'h2ed) begin // @[src/main/scala/rv32i/Hdmi.scala 166:29]
        v <= 11'h0;
      end else begin
        v <= _v_T_2;
      end
    end
    wordC <= ram_rdata; // @[src/main/scala/rv32i/Hdmi.scala 183:24]
    nibC_r <= fx[2:0]; // @[src/main/scala/rv32i/Hdmi.scala 185:33]
    nibC <= nibC_r; // @[src/main/scala/rv32i/Hdmi.scala 185:{30,30,30}]
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 186:32]
      on_REG <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 186:32]
    end else begin
      on_REG <= enable; // @[src/main/scala/rv32i/Hdmi.scala 186:32]
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 186:24]
      on <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 186:24]
    end else begin
      on <= on_REG; // @[src/main/scala/rv32i/Hdmi.scala 186:24]
    end
    idxD <= _idxD_T_1[3:0]; // @[src/main/scala/rv32i/Hdmi.scala 187:54]
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 189:30]
      inD_r <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 189:30]
    end else begin
      inD_r <= inA;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 189:30]
      inD_r_1 <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 189:30]
    end else begin
      inD_r_1 <= inD_r;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 189:30]
      inD <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 189:30]
    end else begin
      inD <= inD_r_1;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 190:24]
      rgbE <= 24'h0; // @[src/main/scala/rv32i/Hdmi.scala 190:24]
    end else if (inD & on) begin // @[src/main/scala/rv32i/Hdmi.scala 190:28]
      if (4'hf == idxD) begin // @[src/main/scala/rv32i/Hdmi.scala 190:28]
        rgbE <= palette_15; // @[src/main/scala/rv32i/Hdmi.scala 190:28]
      end else if (4'he == idxD) begin // @[src/main/scala/rv32i/Hdmi.scala 190:28]
        rgbE <= palette_14; // @[src/main/scala/rv32i/Hdmi.scala 190:28]
      end else begin
        rgbE <= _GEN_52;
      end
    end else begin
      rgbE <= 24'h0;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 192:28]
      deE_r <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 192:28]
    end else begin
      deE_r <= deA;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 192:28]
      deE_r_1 <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 192:28]
    end else begin
      deE_r_1 <= deE_r;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 192:28]
      deE_r_2 <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 192:28]
    end else begin
      deE_r_2 <= deE_r_1;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 192:28]
      deE <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 192:28]
    end else begin
      deE <= deE_r_2;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 193:28]
      hsE_r <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 193:28]
    end else begin
      hsE_r <= hsA;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 193:28]
      hsE_r_1 <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 193:28]
    end else begin
      hsE_r_1 <= hsE_r;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 193:28]
      hsE_r_2 <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 193:28]
    end else begin
      hsE_r_2 <= hsE_r_1;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 193:28]
      hsE <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 193:28]
    end else begin
      hsE <= hsE_r_2;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 194:28]
      vsE_r <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 194:28]
    end else begin
      vsE_r <= vsA;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 194:28]
      vsE_r_1 <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 194:28]
    end else begin
      vsE_r_1 <= vsE_r;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 194:28]
      vsE_r_2 <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 194:28]
    end else begin
      vsE_r_2 <= vsE_r_1;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 194:28]
      vsE <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 194:28]
    end else begin
      vsE <= vsE_r_2;
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 206:26]
      vbStart_REG <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 206:26]
    end else begin
      vbStart_REG <= vblank; // @[src/main/scala/rv32i/Hdmi.scala 206:26]
    end
    if (io_pixRst) begin // @[src/main/scala/rv32i/Hdmi.scala 207:26]
      toggle <= 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 207:26]
    end else if (vbStart) begin // @[src/main/scala/rv32i/Hdmi.scala 208:19]
      toggle <= ~toggle; // @[src/main/scala/rv32i/Hdmi.scala 208:28]
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  palette_0 = _RAND_0[23:0];
  _RAND_1 = {1{`RANDOM}};
  palette_1 = _RAND_1[23:0];
  _RAND_2 = {1{`RANDOM}};
  palette_2 = _RAND_2[23:0];
  _RAND_3 = {1{`RANDOM}};
  palette_3 = _RAND_3[23:0];
  _RAND_4 = {1{`RANDOM}};
  palette_4 = _RAND_4[23:0];
  _RAND_5 = {1{`RANDOM}};
  palette_5 = _RAND_5[23:0];
  _RAND_6 = {1{`RANDOM}};
  palette_6 = _RAND_6[23:0];
  _RAND_7 = {1{`RANDOM}};
  palette_7 = _RAND_7[23:0];
  _RAND_8 = {1{`RANDOM}};
  palette_8 = _RAND_8[23:0];
  _RAND_9 = {1{`RANDOM}};
  palette_9 = _RAND_9[23:0];
  _RAND_10 = {1{`RANDOM}};
  palette_10 = _RAND_10[23:0];
  _RAND_11 = {1{`RANDOM}};
  palette_11 = _RAND_11[23:0];
  _RAND_12 = {1{`RANDOM}};
  palette_12 = _RAND_12[23:0];
  _RAND_13 = {1{`RANDOM}};
  palette_13 = _RAND_13[23:0];
  _RAND_14 = {1{`RANDOM}};
  palette_14 = _RAND_14[23:0];
  _RAND_15 = {1{`RANDOM}};
  palette_15 = _RAND_15[23:0];
  _RAND_16 = {1{`RANDOM}};
  enable = _RAND_16[0:0];
  _RAND_17 = {1{`RANDOM}};
  h = _RAND_17[11:0];
  _RAND_18 = {1{`RANDOM}};
  v = _RAND_18[10:0];
  _RAND_19 = {1{`RANDOM}};
  wordC = _RAND_19[31:0];
  _RAND_20 = {1{`RANDOM}};
  nibC_r = _RAND_20[2:0];
  _RAND_21 = {1{`RANDOM}};
  nibC = _RAND_21[2:0];
  _RAND_22 = {1{`RANDOM}};
  on_REG = _RAND_22[0:0];
  _RAND_23 = {1{`RANDOM}};
  on = _RAND_23[0:0];
  _RAND_24 = {1{`RANDOM}};
  idxD = _RAND_24[3:0];
  _RAND_25 = {1{`RANDOM}};
  inD_r = _RAND_25[0:0];
  _RAND_26 = {1{`RANDOM}};
  inD_r_1 = _RAND_26[0:0];
  _RAND_27 = {1{`RANDOM}};
  inD = _RAND_27[0:0];
  _RAND_28 = {1{`RANDOM}};
  rgbE = _RAND_28[23:0];
  _RAND_29 = {1{`RANDOM}};
  deE_r = _RAND_29[0:0];
  _RAND_30 = {1{`RANDOM}};
  deE_r_1 = _RAND_30[0:0];
  _RAND_31 = {1{`RANDOM}};
  deE_r_2 = _RAND_31[0:0];
  _RAND_32 = {1{`RANDOM}};
  deE = _RAND_32[0:0];
  _RAND_33 = {1{`RANDOM}};
  hsE_r = _RAND_33[0:0];
  _RAND_34 = {1{`RANDOM}};
  hsE_r_1 = _RAND_34[0:0];
  _RAND_35 = {1{`RANDOM}};
  hsE_r_2 = _RAND_35[0:0];
  _RAND_36 = {1{`RANDOM}};
  hsE = _RAND_36[0:0];
  _RAND_37 = {1{`RANDOM}};
  vsE_r = _RAND_37[0:0];
  _RAND_38 = {1{`RANDOM}};
  vsE_r_1 = _RAND_38[0:0];
  _RAND_39 = {1{`RANDOM}};
  vsE_r_2 = _RAND_39[0:0];
  _RAND_40 = {1{`RANDOM}};
  vsE = _RAND_40[0:0];
  _RAND_41 = {1{`RANDOM}};
  vbStart_REG = _RAND_41[0:0];
  _RAND_42 = {1{`RANDOM}};
  toggle = _RAND_42[0:0];
  _RAND_43 = {1{`RANDOM}};
  tSync_REG = _RAND_43[0:0];
  _RAND_44 = {1{`RANDOM}};
  tSync_REG_1 = _RAND_44[0:0];
  _RAND_45 = {1{`RANDOM}};
  tSync = _RAND_45[0:0];
  _RAND_46 = {1{`RANDOM}};
  tPrev = _RAND_46[0:0];
  _RAND_47 = {1{`RANDOM}};
  frames = _RAND_47[31:0];
  _RAND_48 = {1{`RANDOM}};
  vbSync_REG = _RAND_48[0:0];
  _RAND_49 = {1{`RANDOM}};
  vbSync = _RAND_49[0:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module MpySoC(
  input         clock,
  input         reset,
  output [2:0]  io_led, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_uartTx, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  input         io_uartRx, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_uart1Tx, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  input         io_uart1Rx, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_0_0, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_0_1, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_0_2, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_0_3, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_0_4, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_0_5, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_0_6, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_0_7, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_1_0, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_1_1, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_1_2, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_1_3, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_1_4, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_1_5, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_1_6, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_lcd_1_7, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_i2c_sclLow, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_i2c_sdaLow, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  input         io_i2c_scl, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  input         io_i2c_sda, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output [12:0] io_sdram_a, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output [1:0]  io_sdram_ba, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_sdram_csN, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_sdram_rasN, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_sdram_casN, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_sdram_weN, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output [1:0]  io_sdram_dqm, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output [15:0] io_sdram_dqOut, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_sdram_dqOe, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  input  [15:0] io_sdram_dqIn, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_flash_csN, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_flash_sck, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output        io_flash_mosi, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  input         io_flash_miso, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  input         io_pixClk, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  input         io_pixRst, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output [9:0]  io_tmds_0, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output [9:0]  io_tmds_1, // @[src/main/scala/rv32i/MpySoc.scala 51:14]
  output [9:0]  io_tmds_2 // @[src/main/scala/rv32i/MpySoc.scala 51:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
  reg [31:0] _RAND_9;
`endif // RANDOMIZE_REG_INIT
  wire  core_clock; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire  core_reset; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire [31:0] core_io_imem_addr; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire [31:0] core_io_imem_data; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire  core_io_imem_ready; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire [31:0] core_io_imem_nextAddr; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire [31:0] core_io_dmem_nextAddr; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire  core_io_dmem_ready; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire [31:0] core_io_dmem_addr; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire  core_io_dmem_re; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire  core_io_dmem_we; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire [31:0] core_io_dmem_wdata; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire [3:0] core_io_dmem_wstrb; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire [31:0] core_io_dmem_rdata; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire  core_io_timerIrq; // @[src/main/scala/rv32i/MpySoc.scala 71:21]
  wire  clint_clock; // @[src/main/scala/rv32i/MpySoc.scala 72:21]
  wire  clint_reset; // @[src/main/scala/rv32i/MpySoc.scala 72:21]
  wire [15:0] clint_io_reg; // @[src/main/scala/rv32i/MpySoc.scala 72:21]
  wire  clint_io_we; // @[src/main/scala/rv32i/MpySoc.scala 72:21]
  wire [31:0] clint_io_wdata; // @[src/main/scala/rv32i/MpySoc.scala 72:21]
  wire [3:0] clint_io_wstrb; // @[src/main/scala/rv32i/MpySoc.scala 72:21]
  wire [31:0] clint_io_rdata; // @[src/main/scala/rv32i/MpySoc.scala 72:21]
  wire  clint_io_mtip; // @[src/main/scala/rv32i/MpySoc.scala 72:21]
  reg [31:0] rom [0:1023]; // @[src/main/scala/rv32i/MpySoc.scala 79:16]
  wire  rom_romIWord_en; // @[src/main/scala/rv32i/MpySoc.scala 79:16]
  wire [9:0] rom_romIWord_addr; // @[src/main/scala/rv32i/MpySoc.scala 79:16]
  wire [31:0] rom_romIWord_data; // @[src/main/scala/rv32i/MpySoc.scala 79:16]
  wire  rom_romDWord_en; // @[src/main/scala/rv32i/MpySoc.scala 79:16]
  wire [9:0] rom_romDWord_addr; // @[src/main/scala/rv32i/MpySoc.scala 79:16]
  wire [31:0] rom_romDWord_data; // @[src/main/scala/rv32i/MpySoc.scala 79:16]
  wire  ctrl_clock; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire  ctrl_reset; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire  ctrl_io_req_valid; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire  ctrl_io_req_write; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire [24:0] ctrl_io_req_addr; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire [31:0] ctrl_io_req_wdata; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire [3:0] ctrl_io_req_wstrb; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire  ctrl_io_req_rword; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire [1:0] ctrl_io_req_rindex; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire [31:0] ctrl_io_req_rdata; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire  ctrl_io_req_done; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire [12:0] ctrl_io_pins_a; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire [1:0] ctrl_io_pins_ba; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire  ctrl_io_pins_csN; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire  ctrl_io_pins_rasN; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire  ctrl_io_pins_casN; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire  ctrl_io_pins_weN; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire [1:0] ctrl_io_pins_dqm; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire [15:0] ctrl_io_pins_dqOut; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire  ctrl_io_pins_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire [15:0] ctrl_io_pins_dqIn; // @[src/main/scala/rv32i/MpySoc.scala 93:20]
  wire  arb_clock; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_reset; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_io_d_valid; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_io_d_write; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [24:0] arb_io_d_addr; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [31:0] arb_io_d_wdata; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [3:0] arb_io_d_wstrb; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_io_d_rword; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [1:0] arb_io_d_rindex; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [31:0] arb_io_d_rdata; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_io_d_done; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_io_i_valid; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [24:0] arb_io_i_addr; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_io_i_rword; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [1:0] arb_io_i_rindex; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [31:0] arb_io_i_rdata; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_io_i_done; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_io_out_valid; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_io_out_write; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [24:0] arb_io_out_addr; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [31:0] arb_io_out_wdata; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [3:0] arb_io_out_wstrb; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_io_out_rword; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [1:0] arb_io_out_rindex; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire [31:0] arb_io_out_rdata; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  arb_io_out_done; // @[src/main/scala/rv32i/MpySoc.scala 94:20]
  wire  ic_clock; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire  ic_reset; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire  ic_io_en; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire [24:0] ic_io_addr; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire [24:0] ic_io_nextAddr; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire  ic_io_ready; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire [31:0] ic_io_rdata; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire  ic_io_mem_valid; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire [24:0] ic_io_mem_addr; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire  ic_io_mem_rword; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire [1:0] ic_io_mem_rindex; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire [31:0] ic_io_mem_rdata; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire  ic_io_mem_done; // @[src/main/scala/rv32i/MpySoc.scala 95:20]
  wire  dc_clock; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire  dc_reset; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire  dc_io_en; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire [24:0] dc_io_addr; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire [24:0] dc_io_nextAddr; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire  dc_io_write; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire [31:0] dc_io_wdata; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire [3:0] dc_io_wstrb; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire  dc_io_ready; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire [31:0] dc_io_rdata; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire  dc_io_mem_valid; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire  dc_io_mem_write; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire [24:0] dc_io_mem_addr; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire [31:0] dc_io_mem_wdata; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire [3:0] dc_io_mem_wstrb; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire  dc_io_mem_rword; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire [1:0] dc_io_mem_rindex; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire [31:0] dc_io_mem_rdata; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire  dc_io_mem_done; // @[src/main/scala/rv32i/MpySoc.scala 96:20]
  wire  tx_clock; // @[src/main/scala/rv32i/MpySoc.scala 140:18]
  wire  tx_reset; // @[src/main/scala/rv32i/MpySoc.scala 140:18]
  wire  tx_io_valid; // @[src/main/scala/rv32i/MpySoc.scala 140:18]
  wire [7:0] tx_io_data; // @[src/main/scala/rv32i/MpySoc.scala 140:18]
  wire  tx_io_ready; // @[src/main/scala/rv32i/MpySoc.scala 140:18]
  wire  tx_io_tx; // @[src/main/scala/rv32i/MpySoc.scala 140:18]
  wire  rx_clock; // @[src/main/scala/rv32i/MpySoc.scala 141:18]
  wire  rx_reset; // @[src/main/scala/rv32i/MpySoc.scala 141:18]
  wire  rx_io_rx; // @[src/main/scala/rv32i/MpySoc.scala 141:18]
  wire  rx_io_valid; // @[src/main/scala/rv32i/MpySoc.scala 141:18]
  wire [7:0] rx_io_data; // @[src/main/scala/rv32i/MpySoc.scala 141:18]
  wire  rx_io_take; // @[src/main/scala/rv32i/MpySoc.scala 141:18]
  wire  rx_io_overflow; // @[src/main/scala/rv32i/MpySoc.scala 141:18]
  wire  spi_clock; // @[src/main/scala/rv32i/MpySoc.scala 147:23]
  wire  spi_reset; // @[src/main/scala/rv32i/MpySoc.scala 147:23]
  wire  spi_io_wvalid; // @[src/main/scala/rv32i/MpySoc.scala 147:23]
  wire [8:0] spi_io_wdata; // @[src/main/scala/rv32i/MpySoc.scala 147:23]
  wire  spi_io_ready; // @[src/main/scala/rv32i/MpySoc.scala 147:23]
  wire  spi_io_idle; // @[src/main/scala/rv32i/MpySoc.scala 147:23]
  wire  spi_io_sck; // @[src/main/scala/rv32i/MpySoc.scala 147:23]
  wire  spi_io_mosi; // @[src/main/scala/rv32i/MpySoc.scala 147:23]
  wire  spi_io_dc; // @[src/main/scala/rv32i/MpySoc.scala 147:23]
  wire  lcdPins_clock; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_reset; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_csOn; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_rstOn; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire [1:0] lcdPins_io_place; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_sck; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_mosi; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_dc; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_0_0; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_0_1; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_0_2; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_0_3; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_0_4; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_0_5; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_0_6; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_0_7; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_1_0; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_1_1; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_1_2; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_1_3; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_1_4; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_1_5; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_1_6; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  lcdPins_io_grp_1_7; // @[src/main/scala/rv32i/MpySoc.scala 148:23]
  wire  flash_clock; // @[src/main/scala/rv32i/MpySoc.scala 167:25]
  wire  flash_reset; // @[src/main/scala/rv32i/MpySoc.scala 167:25]
  wire  flash_io_wvalid; // @[src/main/scala/rv32i/MpySoc.scala 167:25]
  wire [7:0] flash_io_wdata; // @[src/main/scala/rv32i/MpySoc.scala 167:25]
  wire  flash_io_done; // @[src/main/scala/rv32i/MpySoc.scala 167:25]
  wire [7:0] flash_io_rdata; // @[src/main/scala/rv32i/MpySoc.scala 167:25]
  wire  flash_io_sck; // @[src/main/scala/rv32i/MpySoc.scala 167:25]
  wire  flash_io_mosi; // @[src/main/scala/rv32i/MpySoc.scala 167:25]
  wire  flash_io_miso; // @[src/main/scala/rv32i/MpySoc.scala 167:25]
  wire  tx1_clock; // @[src/main/scala/rv32i/MpySoc.scala 177:19]
  wire  tx1_reset; // @[src/main/scala/rv32i/MpySoc.scala 177:19]
  wire  tx1_io_valid; // @[src/main/scala/rv32i/MpySoc.scala 177:19]
  wire [7:0] tx1_io_data; // @[src/main/scala/rv32i/MpySoc.scala 177:19]
  wire  tx1_io_ready; // @[src/main/scala/rv32i/MpySoc.scala 177:19]
  wire  tx1_io_tx; // @[src/main/scala/rv32i/MpySoc.scala 177:19]
  wire  rx1_clock; // @[src/main/scala/rv32i/MpySoc.scala 178:19]
  wire  rx1_reset; // @[src/main/scala/rv32i/MpySoc.scala 178:19]
  wire  rx1_io_rx; // @[src/main/scala/rv32i/MpySoc.scala 178:19]
  wire  rx1_io_valid; // @[src/main/scala/rv32i/MpySoc.scala 178:19]
  wire [7:0] rx1_io_data; // @[src/main/scala/rv32i/MpySoc.scala 178:19]
  wire  rx1_io_take; // @[src/main/scala/rv32i/MpySoc.scala 178:19]
  wire  rx1_io_overflow; // @[src/main/scala/rv32i/MpySoc.scala 178:19]
  wire  vidData_v_clock; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  wire  vidData_v_reset; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  wire  vidData_v_io_pixClk; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  wire  vidData_v_io_pixRst; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  wire  vidData_v_io_sel; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  wire  vidData_v_io_we; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  wire [15:0] vidData_v_io_addr; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  wire [31:0] vidData_v_io_wdata; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  wire [31:0] vidData_v_io_rdata; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  wire [9:0] vidData_v_io_tmds_0; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  wire [9:0] vidData_v_io_tmds_1; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  wire [9:0] vidData_v_io_tmds_2; // @[src/main/scala/rv32i/MpySoc.scala 201:19]
  reg [9:0] romIAt; // @[src/main/scala/rv32i/MpySoc.scala 85:23]
  reg [9:0] romDAt; // @[src/main/scala/rv32i/MpySoc.scala 86:23]
  reg [31:0] romIOk_REG; // @[src/main/scala/rv32i/MpySoc.scala 89:23]
  wire  romIOk = romIOk_REG == core_io_imem_addr; // @[src/main/scala/rv32i/MpySoc.scala 89:47]
  reg [29:0] romDOk_REG; // @[src/main/scala/rv32i/MpySoc.scala 90:23]
  wire  romDOk = romDOk_REG == core_io_dmem_addr[31:2]; // @[src/main/scala/rv32i/MpySoc.scala 90:54]
  wire  _ic_io_en_T_1 = core_io_imem_addr[31:25] == 7'h40; // @[src/main/scala/rv32i/MpySoc.scala 76:57]
  wire  _core_io_imem_data_T_1 = core_io_imem_addr[31:12] == 20'h0; // @[src/main/scala/rv32i/MpySoc.scala 75:50]
  wire [31:0] _core_io_imem_data_T_4 = _ic_io_en_T_1 ? ic_io_rdata : 32'h0; // @[src/main/scala/rv32i/MpySoc.scala 111:56]
  wire  _core_io_imem_ready_T_4 = _ic_io_en_T_1 ? ic_io_ready : 1'h1; // @[src/main/scala/rv32i/MpySoc.scala 112:54]
  wire  access = core_io_dmem_re | core_io_dmem_we; // @[src/main/scala/rv32i/MpySoc.scala 116:33]
  wire  isIo = core_io_dmem_addr[31:6] == 26'h400000; // @[src/main/scala/rv32i/MpySoc.scala 117:29]
  wire  isClint = core_io_dmem_addr[31:16] == 16'h200; // @[src/main/scala/rv32i/MpySoc.scala 118:30]
  wire  isVid = core_io_dmem_addr[31:16] == 16'h2000; // @[src/main/scala/rv32i/MpySoc.scala 119:30]
  wire  _dc_io_en_T_1 = core_io_dmem_addr[31:25] == 7'h40; // @[src/main/scala/rv32i/MpySoc.scala 76:57]
  wire  _core_io_dmem_ready_T_3 = core_io_dmem_addr[31:12] == 20'h0; // @[src/main/scala/rv32i/MpySoc.scala 75:50]
  wire  _core_io_dmem_ready_T_5 = _core_io_dmem_ready_T_3 & core_io_dmem_re ? romDOk : 1'h1; // @[src/main/scala/rv32i/MpySoc.scala 126:60]
  wire [5:0] ioReg = core_io_dmem_addr[5:0]; // @[src/main/scala/rv32i/MpySoc.scala 135:21]
  wire  ioWrite = core_io_dmem_we & isIo; // @[src/main/scala/rv32i/MpySoc.scala 136:33]
  wire  ioRead = core_io_dmem_re & isIo; // @[src/main/scala/rv32i/MpySoc.scala 137:33]
  reg [2:0] leds; // @[src/main/scala/rv32i/MpySoc.scala 138:21]
  reg [3:0] lcdCtrl; // @[src/main/scala/rv32i/MpySoc.scala 149:24]
  reg [1:0] i2cOut; // @[src/main/scala/rv32i/MpySoc.scala 161:23]
  wire [1:0] _i2cIn_T = {io_i2c_sda,io_i2c_scl}; // @[src/main/scala/rv32i/MpySoc.scala 165:34]
  reg [1:0] i2cIn_REG; // @[src/main/scala/rv32i/MpySoc.scala 165:30]
  reg [1:0] i2cIn; // @[src/main/scala/rv32i/MpySoc.scala 165:22]
  reg  flashCtrl; // @[src/main/scala/rv32i/MpySoc.scala 168:26]
  wire [2:0] _ioData_T = {rx_io_overflow,rx_io_valid,tx_io_ready}; // @[src/main/scala/rv32i/MpySoc.scala 187:23]
  wire [1:0] _ioData_T_1 = {spi_io_idle,spi_io_ready}; // @[src/main/scala/rv32i/MpySoc.scala 190:23]
  wire [3:0] _ioData_T_2 = {i2cIn,i2cOut}; // @[src/main/scala/rv32i/MpySoc.scala 191:23]
  wire [2:0] _ioData_T_3 = {rx1_io_overflow,rx1_io_valid,tx1_io_ready}; // @[src/main/scala/rv32i/MpySoc.scala 195:23]
  wire [2:0] _ioData_T_5 = 6'h0 == ioReg ? leds : 3'h0; // @[src/main/scala/rv32i/MpySoc.scala 185:37]
  wire [2:0] _ioData_T_7 = 6'h8 == ioReg ? _ioData_T : _ioData_T_5; // @[src/main/scala/rv32i/MpySoc.scala 185:37]
  wire [7:0] _ioData_T_9 = 6'hc == ioReg ? rx_io_data : {{5'd0}, _ioData_T_7}; // @[src/main/scala/rv32i/MpySoc.scala 185:37]
  wire [7:0] _ioData_T_11 = 6'h14 == ioReg ? {{4'd0}, lcdCtrl} : _ioData_T_9; // @[src/main/scala/rv32i/MpySoc.scala 185:37]
  wire [7:0] _ioData_T_13 = 6'h18 == ioReg ? {{6'd0}, _ioData_T_1} : _ioData_T_11; // @[src/main/scala/rv32i/MpySoc.scala 185:37]
  wire [7:0] _ioData_T_15 = 6'h1c == ioReg ? {{4'd0}, _ioData_T_2} : _ioData_T_13; // @[src/main/scala/rv32i/MpySoc.scala 185:37]
  wire [7:0] _ioData_T_17 = 6'h20 == ioReg ? flash_io_rdata : _ioData_T_15; // @[src/main/scala/rv32i/MpySoc.scala 185:37]
  wire [7:0] _ioData_T_19 = 6'h24 == ioReg ? {{7'd0}, flash_io_done} : _ioData_T_17; // @[src/main/scala/rv32i/MpySoc.scala 185:37]
  wire [7:0] _ioData_T_21 = 6'h28 == ioReg ? {{7'd0}, flashCtrl} : _ioData_T_19; // @[src/main/scala/rv32i/MpySoc.scala 185:37]
  wire [7:0] _ioData_T_23 = 6'h30 == ioReg ? {{5'd0}, _ioData_T_3} : _ioData_T_21; // @[src/main/scala/rv32i/MpySoc.scala 185:37]
  wire [7:0] ioData = 6'h34 == ioReg ? rx1_io_data : _ioData_T_23; // @[src/main/scala/rv32i/MpySoc.scala 185:37]
  wire [31:0] _core_io_dmem_rdata_T_4 = isVid ? vidData_v_io_rdata : 32'h0; // @[src/main/scala/rv32i/MpySoc.scala 220:75]
  wire [31:0] _core_io_dmem_rdata_T_5 = isClint ? clint_io_rdata : _core_io_dmem_rdata_T_4; // @[src/main/scala/rv32i/MpySoc.scala 220:46]
  wire [31:0] _core_io_dmem_rdata_T_6 = isIo ? {{24'd0}, ioData} : _core_io_dmem_rdata_T_5; // @[src/main/scala/rv32i/MpySoc.scala 220:28]
  wire [31:0] _core_io_dmem_rdata_T_7 = _core_io_dmem_ready_T_3 ? rom_romDWord_data : _core_io_dmem_rdata_T_6; // @[src/main/scala/rv32i/MpySoc.scala 219:60]
  Core core ( // @[src/main/scala/rv32i/MpySoc.scala 71:21]
    .clock(core_clock),
    .reset(core_reset),
    .io_imem_addr(core_io_imem_addr),
    .io_imem_data(core_io_imem_data),
    .io_imem_ready(core_io_imem_ready),
    .io_imem_nextAddr(core_io_imem_nextAddr),
    .io_dmem_nextAddr(core_io_dmem_nextAddr),
    .io_dmem_ready(core_io_dmem_ready),
    .io_dmem_addr(core_io_dmem_addr),
    .io_dmem_re(core_io_dmem_re),
    .io_dmem_we(core_io_dmem_we),
    .io_dmem_wdata(core_io_dmem_wdata),
    .io_dmem_wstrb(core_io_dmem_wstrb),
    .io_dmem_rdata(core_io_dmem_rdata),
    .io_timerIrq(core_io_timerIrq)
  );
  Clint clint ( // @[src/main/scala/rv32i/MpySoc.scala 72:21]
    .clock(clint_clock),
    .reset(clint_reset),
    .io_reg(clint_io_reg),
    .io_we(clint_io_we),
    .io_wdata(clint_io_wdata),
    .io_wstrb(clint_io_wstrb),
    .io_rdata(clint_io_rdata),
    .io_mtip(clint_io_mtip)
  );
  SdramCtrl ctrl ( // @[src/main/scala/rv32i/MpySoc.scala 93:20]
    .clock(ctrl_clock),
    .reset(ctrl_reset),
    .io_req_valid(ctrl_io_req_valid),
    .io_req_write(ctrl_io_req_write),
    .io_req_addr(ctrl_io_req_addr),
    .io_req_wdata(ctrl_io_req_wdata),
    .io_req_wstrb(ctrl_io_req_wstrb),
    .io_req_rword(ctrl_io_req_rword),
    .io_req_rindex(ctrl_io_req_rindex),
    .io_req_rdata(ctrl_io_req_rdata),
    .io_req_done(ctrl_io_req_done),
    .io_pins_a(ctrl_io_pins_a),
    .io_pins_ba(ctrl_io_pins_ba),
    .io_pins_csN(ctrl_io_pins_csN),
    .io_pins_rasN(ctrl_io_pins_rasN),
    .io_pins_casN(ctrl_io_pins_casN),
    .io_pins_weN(ctrl_io_pins_weN),
    .io_pins_dqm(ctrl_io_pins_dqm),
    .io_pins_dqOut(ctrl_io_pins_dqOut),
    .io_pins_dqOe(ctrl_io_pins_dqOe),
    .io_pins_dqIn(ctrl_io_pins_dqIn)
  );
  SdramArbiter arb ( // @[src/main/scala/rv32i/MpySoc.scala 94:20]
    .clock(arb_clock),
    .reset(arb_reset),
    .io_d_valid(arb_io_d_valid),
    .io_d_write(arb_io_d_write),
    .io_d_addr(arb_io_d_addr),
    .io_d_wdata(arb_io_d_wdata),
    .io_d_wstrb(arb_io_d_wstrb),
    .io_d_rword(arb_io_d_rword),
    .io_d_rindex(arb_io_d_rindex),
    .io_d_rdata(arb_io_d_rdata),
    .io_d_done(arb_io_d_done),
    .io_i_valid(arb_io_i_valid),
    .io_i_addr(arb_io_i_addr),
    .io_i_rword(arb_io_i_rword),
    .io_i_rindex(arb_io_i_rindex),
    .io_i_rdata(arb_io_i_rdata),
    .io_i_done(arb_io_i_done),
    .io_out_valid(arb_io_out_valid),
    .io_out_write(arb_io_out_write),
    .io_out_addr(arb_io_out_addr),
    .io_out_wdata(arb_io_out_wdata),
    .io_out_wstrb(arb_io_out_wstrb),
    .io_out_rword(arb_io_out_rword),
    .io_out_rindex(arb_io_out_rindex),
    .io_out_rdata(arb_io_out_rdata),
    .io_out_done(arb_io_out_done)
  );
  LineCache ic ( // @[src/main/scala/rv32i/MpySoc.scala 95:20]
    .clock(ic_clock),
    .reset(ic_reset),
    .io_en(ic_io_en),
    .io_addr(ic_io_addr),
    .io_nextAddr(ic_io_nextAddr),
    .io_ready(ic_io_ready),
    .io_rdata(ic_io_rdata),
    .io_mem_valid(ic_io_mem_valid),
    .io_mem_addr(ic_io_mem_addr),
    .io_mem_rword(ic_io_mem_rword),
    .io_mem_rindex(ic_io_mem_rindex),
    .io_mem_rdata(ic_io_mem_rdata),
    .io_mem_done(ic_io_mem_done)
  );
  LineCache_1 dc ( // @[src/main/scala/rv32i/MpySoc.scala 96:20]
    .clock(dc_clock),
    .reset(dc_reset),
    .io_en(dc_io_en),
    .io_addr(dc_io_addr),
    .io_nextAddr(dc_io_nextAddr),
    .io_write(dc_io_write),
    .io_wdata(dc_io_wdata),
    .io_wstrb(dc_io_wstrb),
    .io_ready(dc_io_ready),
    .io_rdata(dc_io_rdata),
    .io_mem_valid(dc_io_mem_valid),
    .io_mem_write(dc_io_mem_write),
    .io_mem_addr(dc_io_mem_addr),
    .io_mem_wdata(dc_io_mem_wdata),
    .io_mem_wstrb(dc_io_mem_wstrb),
    .io_mem_rword(dc_io_mem_rword),
    .io_mem_rindex(dc_io_mem_rindex),
    .io_mem_rdata(dc_io_mem_rdata),
    .io_mem_done(dc_io_mem_done)
  );
  UartTx tx ( // @[src/main/scala/rv32i/MpySoc.scala 140:18]
    .clock(tx_clock),
    .reset(tx_reset),
    .io_valid(tx_io_valid),
    .io_data(tx_io_data),
    .io_ready(tx_io_ready),
    .io_tx(tx_io_tx)
  );
  UartRxFifo rx ( // @[src/main/scala/rv32i/MpySoc.scala 141:18]
    .clock(rx_clock),
    .reset(rx_reset),
    .io_rx(rx_io_rx),
    .io_valid(rx_io_valid),
    .io_data(rx_io_data),
    .io_take(rx_io_take),
    .io_overflow(rx_io_overflow)
  );
  SpiTx spi ( // @[src/main/scala/rv32i/MpySoc.scala 147:23]
    .clock(spi_clock),
    .reset(spi_reset),
    .io_wvalid(spi_io_wvalid),
    .io_wdata(spi_io_wdata),
    .io_ready(spi_io_ready),
    .io_idle(spi_io_idle),
    .io_sck(spi_io_sck),
    .io_mosi(spi_io_mosi),
    .io_dc(spi_io_dc)
  );
  LcdPins lcdPins ( // @[src/main/scala/rv32i/MpySoc.scala 148:23]
    .clock(lcdPins_clock),
    .reset(lcdPins_reset),
    .io_csOn(lcdPins_io_csOn),
    .io_rstOn(lcdPins_io_rstOn),
    .io_place(lcdPins_io_place),
    .io_sck(lcdPins_io_sck),
    .io_mosi(lcdPins_io_mosi),
    .io_dc(lcdPins_io_dc),
    .io_grp_0_0(lcdPins_io_grp_0_0),
    .io_grp_0_1(lcdPins_io_grp_0_1),
    .io_grp_0_2(lcdPins_io_grp_0_2),
    .io_grp_0_3(lcdPins_io_grp_0_3),
    .io_grp_0_4(lcdPins_io_grp_0_4),
    .io_grp_0_5(lcdPins_io_grp_0_5),
    .io_grp_0_6(lcdPins_io_grp_0_6),
    .io_grp_0_7(lcdPins_io_grp_0_7),
    .io_grp_1_0(lcdPins_io_grp_1_0),
    .io_grp_1_1(lcdPins_io_grp_1_1),
    .io_grp_1_2(lcdPins_io_grp_1_2),
    .io_grp_1_3(lcdPins_io_grp_1_3),
    .io_grp_1_4(lcdPins_io_grp_1_4),
    .io_grp_1_5(lcdPins_io_grp_1_5),
    .io_grp_1_6(lcdPins_io_grp_1_6),
    .io_grp_1_7(lcdPins_io_grp_1_7)
  );
  SpiMaster flash ( // @[src/main/scala/rv32i/MpySoc.scala 167:25]
    .clock(flash_clock),
    .reset(flash_reset),
    .io_wvalid(flash_io_wvalid),
    .io_wdata(flash_io_wdata),
    .io_done(flash_io_done),
    .io_rdata(flash_io_rdata),
    .io_sck(flash_io_sck),
    .io_mosi(flash_io_mosi),
    .io_miso(flash_io_miso)
  );
  UartTx tx1 ( // @[src/main/scala/rv32i/MpySoc.scala 177:19]
    .clock(tx1_clock),
    .reset(tx1_reset),
    .io_valid(tx1_io_valid),
    .io_data(tx1_io_data),
    .io_ready(tx1_io_ready),
    .io_tx(tx1_io_tx)
  );
  UartRxFifo rx1 ( // @[src/main/scala/rv32i/MpySoc.scala 178:19]
    .clock(rx1_clock),
    .reset(rx1_reset),
    .io_rx(rx1_io_rx),
    .io_valid(rx1_io_valid),
    .io_data(rx1_io_data),
    .io_take(rx1_io_take),
    .io_overflow(rx1_io_overflow)
  );
  Video vidData_v ( // @[src/main/scala/rv32i/MpySoc.scala 201:19]
    .clock(vidData_v_clock),
    .reset(vidData_v_reset),
    .io_pixClk(vidData_v_io_pixClk),
    .io_pixRst(vidData_v_io_pixRst),
    .io_sel(vidData_v_io_sel),
    .io_we(vidData_v_io_we),
    .io_addr(vidData_v_io_addr),
    .io_wdata(vidData_v_io_wdata),
    .io_rdata(vidData_v_io_rdata),
    .io_tmds_0(vidData_v_io_tmds_0),
    .io_tmds_1(vidData_v_io_tmds_1),
    .io_tmds_2(vidData_v_io_tmds_2)
  );
  assign rom_romIWord_en = 1'h1;
  assign rom_romIWord_addr = romIAt;
  assign rom_romIWord_data = rom[rom_romIWord_addr]; // @[src/main/scala/rv32i/MpySoc.scala 79:16]
  assign rom_romDWord_en = 1'h1;
  assign rom_romDWord_addr = romDAt;
  assign rom_romDWord_data = rom[rom_romDWord_addr]; // @[src/main/scala/rv32i/MpySoc.scala 79:16]
  assign io_led = leds; // @[src/main/scala/rv32i/MpySoc.scala 221:13]
  assign io_uartTx = tx_io_tx; // @[src/main/scala/rv32i/MpySoc.scala 222:13]
  assign io_uart1Tx = tx1_io_tx; // @[src/main/scala/rv32i/MpySoc.scala 181:16]
  assign io_lcd_0_0 = lcdPins_io_grp_0_0; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_0_1 = lcdPins_io_grp_0_1; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_0_2 = lcdPins_io_grp_0_2; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_0_3 = lcdPins_io_grp_0_3; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_0_4 = lcdPins_io_grp_0_4; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_0_5 = lcdPins_io_grp_0_5; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_0_6 = lcdPins_io_grp_0_6; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_0_7 = lcdPins_io_grp_0_7; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_1_0 = lcdPins_io_grp_1_0; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_1_1 = lcdPins_io_grp_1_1; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_1_2 = lcdPins_io_grp_1_2; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_1_3 = lcdPins_io_grp_1_3; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_1_4 = lcdPins_io_grp_1_4; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_1_5 = lcdPins_io_grp_1_5; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_1_6 = lcdPins_io_grp_1_6; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_lcd_1_7 = lcdPins_io_grp_1_7; // @[src/main/scala/rv32i/MpySoc.scala 159:10]
  assign io_i2c_sclLow = ~i2cOut[0]; // @[src/main/scala/rv32i/MpySoc.scala 163:20]
  assign io_i2c_sdaLow = ~i2cOut[1]; // @[src/main/scala/rv32i/MpySoc.scala 164:20]
  assign io_sdram_a = ctrl_io_pins_a; // @[src/main/scala/rv32i/MpySoc.scala 100:12]
  assign io_sdram_ba = ctrl_io_pins_ba; // @[src/main/scala/rv32i/MpySoc.scala 100:12]
  assign io_sdram_csN = ctrl_io_pins_csN; // @[src/main/scala/rv32i/MpySoc.scala 100:12]
  assign io_sdram_rasN = ctrl_io_pins_rasN; // @[src/main/scala/rv32i/MpySoc.scala 100:12]
  assign io_sdram_casN = ctrl_io_pins_casN; // @[src/main/scala/rv32i/MpySoc.scala 100:12]
  assign io_sdram_weN = ctrl_io_pins_weN; // @[src/main/scala/rv32i/MpySoc.scala 100:12]
  assign io_sdram_dqm = ctrl_io_pins_dqm; // @[src/main/scala/rv32i/MpySoc.scala 100:12]
  assign io_sdram_dqOut = ctrl_io_pins_dqOut; // @[src/main/scala/rv32i/MpySoc.scala 100:12]
  assign io_sdram_dqOe = ctrl_io_pins_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 100:12]
  assign io_flash_csN = ~flashCtrl; // @[src/main/scala/rv32i/MpySoc.scala 173:20]
  assign io_flash_sck = flash_io_sck; // @[src/main/scala/rv32i/MpySoc.scala 174:17]
  assign io_flash_mosi = flash_io_mosi; // @[src/main/scala/rv32i/MpySoc.scala 175:17]
  assign io_tmds_0 = vidData_v_io_tmds_0; // @[src/main/scala/rv32i/MpySoc.scala 208:14]
  assign io_tmds_1 = vidData_v_io_tmds_1; // @[src/main/scala/rv32i/MpySoc.scala 208:14]
  assign io_tmds_2 = vidData_v_io_tmds_2; // @[src/main/scala/rv32i/MpySoc.scala 208:14]
  assign core_clock = clock;
  assign core_reset = reset;
  assign core_io_imem_data = _core_io_imem_data_T_1 ? rom_romIWord_data : _core_io_imem_data_T_4; // @[src/main/scala/rv32i/MpySoc.scala 111:28]
  assign core_io_imem_ready = _core_io_imem_data_T_1 ? romIOk : _core_io_imem_ready_T_4; // @[src/main/scala/rv32i/MpySoc.scala 112:28]
  assign core_io_dmem_ready = _dc_io_en_T_1 ? dc_io_ready : _core_io_dmem_ready_T_5; // @[src/main/scala/rv32i/MpySoc.scala 126:28]
  assign core_io_dmem_rdata = _dc_io_en_T_1 ? dc_io_rdata : _core_io_dmem_rdata_T_7; // @[src/main/scala/rv32i/MpySoc.scala 219:28]
  assign core_io_timerIrq = clint_io_mtip; // @[src/main/scala/rv32i/MpySoc.scala 73:20]
  assign clint_clock = clock;
  assign clint_reset = reset;
  assign clint_io_reg = core_io_dmem_addr[15:0]; // @[src/main/scala/rv32i/MpySoc.scala 128:25]
  assign clint_io_we = core_io_dmem_we & isClint; // @[src/main/scala/rv32i/MpySoc.scala 129:37]
  assign clint_io_wdata = core_io_dmem_wdata; // @[src/main/scala/rv32i/MpySoc.scala 130:18]
  assign clint_io_wstrb = core_io_dmem_wstrb; // @[src/main/scala/rv32i/MpySoc.scala 131:18]
  assign ctrl_clock = clock;
  assign ctrl_reset = reset;
  assign ctrl_io_req_valid = arb_io_out_valid; // @[src/main/scala/rv32i/MpySoc.scala 97:14]
  assign ctrl_io_req_write = arb_io_out_write; // @[src/main/scala/rv32i/MpySoc.scala 97:14]
  assign ctrl_io_req_addr = arb_io_out_addr; // @[src/main/scala/rv32i/MpySoc.scala 97:14]
  assign ctrl_io_req_wdata = arb_io_out_wdata; // @[src/main/scala/rv32i/MpySoc.scala 97:14]
  assign ctrl_io_req_wstrb = arb_io_out_wstrb; // @[src/main/scala/rv32i/MpySoc.scala 97:14]
  assign ctrl_io_pins_dqIn = io_sdram_dqIn; // @[src/main/scala/rv32i/MpySoc.scala 100:12]
  assign arb_clock = clock;
  assign arb_reset = reset;
  assign arb_io_d_valid = dc_io_mem_valid; // @[src/main/scala/rv32i/MpySoc.scala 99:13]
  assign arb_io_d_write = dc_io_mem_write; // @[src/main/scala/rv32i/MpySoc.scala 99:13]
  assign arb_io_d_addr = dc_io_mem_addr; // @[src/main/scala/rv32i/MpySoc.scala 99:13]
  assign arb_io_d_wdata = dc_io_mem_wdata; // @[src/main/scala/rv32i/MpySoc.scala 99:13]
  assign arb_io_d_wstrb = dc_io_mem_wstrb; // @[src/main/scala/rv32i/MpySoc.scala 99:13]
  assign arb_io_i_valid = ic_io_mem_valid; // @[src/main/scala/rv32i/MpySoc.scala 98:13]
  assign arb_io_i_addr = ic_io_mem_addr; // @[src/main/scala/rv32i/MpySoc.scala 98:13]
  assign arb_io_out_rword = ctrl_io_req_rword; // @[src/main/scala/rv32i/MpySoc.scala 97:14]
  assign arb_io_out_rindex = ctrl_io_req_rindex; // @[src/main/scala/rv32i/MpySoc.scala 97:14]
  assign arb_io_out_rdata = ctrl_io_req_rdata; // @[src/main/scala/rv32i/MpySoc.scala 97:14]
  assign arb_io_out_done = ctrl_io_req_done; // @[src/main/scala/rv32i/MpySoc.scala 97:14]
  assign ic_clock = clock;
  assign ic_reset = reset;
  assign ic_io_en = core_io_imem_addr[31:25] == 7'h40; // @[src/main/scala/rv32i/MpySoc.scala 76:57]
  assign ic_io_addr = core_io_imem_addr[24:0]; // @[src/main/scala/rv32i/MpySoc.scala 106:26]
  assign ic_io_nextAddr = core_io_imem_nextAddr[24:0]; // @[src/main/scala/rv32i/MpySoc.scala 107:42]
  assign ic_io_mem_rword = arb_io_i_rword; // @[src/main/scala/rv32i/MpySoc.scala 98:13]
  assign ic_io_mem_rindex = arb_io_i_rindex; // @[src/main/scala/rv32i/MpySoc.scala 98:13]
  assign ic_io_mem_rdata = arb_io_i_rdata; // @[src/main/scala/rv32i/MpySoc.scala 98:13]
  assign ic_io_mem_done = arb_io_i_done; // @[src/main/scala/rv32i/MpySoc.scala 98:13]
  assign dc_clock = clock;
  assign dc_reset = reset;
  assign dc_io_en = access & _dc_io_en_T_1; // @[src/main/scala/rv32i/MpySoc.scala 120:28]
  assign dc_io_addr = core_io_dmem_addr[24:0]; // @[src/main/scala/rv32i/MpySoc.scala 121:25]
  assign dc_io_nextAddr = core_io_dmem_nextAddr[24:0]; // @[src/main/scala/rv32i/MpySoc.scala 122:42]
  assign dc_io_write = core_io_dmem_we; // @[src/main/scala/rv32i/MpySoc.scala 123:18]
  assign dc_io_wdata = core_io_dmem_wdata; // @[src/main/scala/rv32i/MpySoc.scala 124:18]
  assign dc_io_wstrb = core_io_dmem_wstrb; // @[src/main/scala/rv32i/MpySoc.scala 125:18]
  assign dc_io_mem_rword = arb_io_d_rword; // @[src/main/scala/rv32i/MpySoc.scala 99:13]
  assign dc_io_mem_rindex = arb_io_d_rindex; // @[src/main/scala/rv32i/MpySoc.scala 99:13]
  assign dc_io_mem_rdata = arb_io_d_rdata; // @[src/main/scala/rv32i/MpySoc.scala 99:13]
  assign dc_io_mem_done = arb_io_d_done; // @[src/main/scala/rv32i/MpySoc.scala 99:13]
  assign tx_clock = clock;
  assign tx_reset = reset;
  assign tx_io_valid = ioWrite & ioReg == 6'h4; // @[src/main/scala/rv32i/MpySoc.scala 142:26]
  assign tx_io_data = core_io_dmem_wdata[7:0]; // @[src/main/scala/rv32i/MpySoc.scala 143:36]
  assign rx_clock = clock;
  assign rx_reset = reset;
  assign rx_io_rx = io_uartRx; // @[src/main/scala/rv32i/MpySoc.scala 144:15]
  assign rx_io_take = ioRead & ioReg == 6'hc; // @[src/main/scala/rv32i/MpySoc.scala 145:25]
  assign spi_clock = clock;
  assign spi_reset = reset;
  assign spi_io_wvalid = ioWrite & ioReg == 6'h10; // @[src/main/scala/rv32i/MpySoc.scala 151:28]
  assign spi_io_wdata = core_io_dmem_wdata[8:0]; // @[src/main/scala/rv32i/MpySoc.scala 152:38]
  assign lcdPins_clock = clock;
  assign lcdPins_reset = reset;
  assign lcdPins_io_csOn = lcdCtrl[0]; // @[src/main/scala/rv32i/MpySoc.scala 153:30]
  assign lcdPins_io_rstOn = lcdCtrl[1]; // @[src/main/scala/rv32i/MpySoc.scala 154:30]
  assign lcdPins_io_place = lcdCtrl[3:2]; // @[src/main/scala/rv32i/MpySoc.scala 155:30]
  assign lcdPins_io_sck = spi_io_sck; // @[src/main/scala/rv32i/MpySoc.scala 156:20]
  assign lcdPins_io_mosi = spi_io_mosi; // @[src/main/scala/rv32i/MpySoc.scala 157:20]
  assign lcdPins_io_dc = spi_io_dc; // @[src/main/scala/rv32i/MpySoc.scala 158:20]
  assign flash_clock = clock;
  assign flash_reset = reset;
  assign flash_io_wvalid = ioWrite & ioReg == 6'h20; // @[src/main/scala/rv32i/MpySoc.scala 170:30]
  assign flash_io_wdata = core_io_dmem_wdata[7:0]; // @[src/main/scala/rv32i/MpySoc.scala 171:40]
  assign flash_io_miso = io_flash_miso; // @[src/main/scala/rv32i/MpySoc.scala 172:19]
  assign tx1_clock = clock;
  assign tx1_reset = reset;
  assign tx1_io_valid = ioWrite & ioReg == 6'h2c; // @[src/main/scala/rv32i/MpySoc.scala 179:27]
  assign tx1_io_data = core_io_dmem_wdata[7:0]; // @[src/main/scala/rv32i/MpySoc.scala 180:37]
  assign rx1_clock = clock;
  assign rx1_reset = reset;
  assign rx1_io_rx = io_uart1Rx; // @[src/main/scala/rv32i/MpySoc.scala 182:16]
  assign rx1_io_take = ioRead & ioReg == 6'h34; // @[src/main/scala/rv32i/MpySoc.scala 183:26]
  assign vidData_v_clock = clock;
  assign vidData_v_reset = reset;
  assign vidData_v_io_pixClk = io_pixClk; // @[src/main/scala/rv32i/MpySoc.scala 202:17]
  assign vidData_v_io_pixRst = io_pixRst; // @[src/main/scala/rv32i/MpySoc.scala 203:17]
  assign vidData_v_io_sel = isVid & access; // @[src/main/scala/rv32i/MpySoc.scala 204:26]
  assign vidData_v_io_we = core_io_dmem_we; // @[src/main/scala/rv32i/MpySoc.scala 205:17]
  assign vidData_v_io_addr = core_io_dmem_addr[15:0]; // @[src/main/scala/rv32i/MpySoc.scala 206:24]
  assign vidData_v_io_wdata = core_io_dmem_wdata; // @[src/main/scala/rv32i/MpySoc.scala 207:17]
  always @(posedge clock) begin
    romIAt <= core_io_imem_nextAddr[11:2]; // @[src/main/scala/rv32i/MpySoc.scala 85:45]
    romDAt <= core_io_dmem_nextAddr[11:2]; // @[src/main/scala/rv32i/MpySoc.scala 86:45]
    romIOk_REG <= core_io_imem_nextAddr; // @[src/main/scala/rv32i/MpySoc.scala 89:23]
    romDOk_REG <= core_io_dmem_nextAddr[31:2]; // @[src/main/scala/rv32i/MpySoc.scala 90:45]
    if (reset) begin // @[src/main/scala/rv32i/MpySoc.scala 138:21]
      leds <= 3'h0; // @[src/main/scala/rv32i/MpySoc.scala 138:21]
    end else if (ioWrite & ioReg == 6'h0) begin // @[src/main/scala/rv32i/MpySoc.scala 139:36]
      leds <= core_io_dmem_wdata[2:0]; // @[src/main/scala/rv32i/MpySoc.scala 139:43]
    end
    if (reset) begin // @[src/main/scala/rv32i/MpySoc.scala 149:24]
      lcdCtrl <= 4'h0; // @[src/main/scala/rv32i/MpySoc.scala 149:24]
    end else if (ioWrite & ioReg == 6'h14) begin // @[src/main/scala/rv32i/MpySoc.scala 150:40]
      lcdCtrl <= core_io_dmem_wdata[3:0]; // @[src/main/scala/rv32i/MpySoc.scala 150:50]
    end
    if (reset) begin // @[src/main/scala/rv32i/MpySoc.scala 161:23]
      i2cOut <= 2'h3; // @[src/main/scala/rv32i/MpySoc.scala 161:23]
    end else if (ioWrite & ioReg == 6'h1c) begin // @[src/main/scala/rv32i/MpySoc.scala 162:36]
      i2cOut <= core_io_dmem_wdata[1:0]; // @[src/main/scala/rv32i/MpySoc.scala 162:45]
    end
    if (reset) begin // @[src/main/scala/rv32i/MpySoc.scala 165:30]
      i2cIn_REG <= 2'h3; // @[src/main/scala/rv32i/MpySoc.scala 165:30]
    end else begin
      i2cIn_REG <= _i2cIn_T; // @[src/main/scala/rv32i/MpySoc.scala 165:30]
    end
    if (reset) begin // @[src/main/scala/rv32i/MpySoc.scala 165:22]
      i2cIn <= 2'h3; // @[src/main/scala/rv32i/MpySoc.scala 165:22]
    end else begin
      i2cIn <= i2cIn_REG; // @[src/main/scala/rv32i/MpySoc.scala 165:22]
    end
    if (reset) begin // @[src/main/scala/rv32i/MpySoc.scala 168:26]
      flashCtrl <= 1'h0; // @[src/main/scala/rv32i/MpySoc.scala 168:26]
    end else if (ioWrite & ioReg == 6'h28) begin // @[src/main/scala/rv32i/MpySoc.scala 169:42]
      flashCtrl <= core_io_dmem_wdata[0]; // @[src/main/scala/rv32i/MpySoc.scala 169:54]
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
  integer initvar;
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  romIAt = _RAND_0[9:0];
  _RAND_1 = {1{`RANDOM}};
  romDAt = _RAND_1[9:0];
  _RAND_2 = {1{`RANDOM}};
  romIOk_REG = _RAND_2[31:0];
  _RAND_3 = {1{`RANDOM}};
  romDOk_REG = _RAND_3[29:0];
  _RAND_4 = {1{`RANDOM}};
  leds = _RAND_4[2:0];
  _RAND_5 = {1{`RANDOM}};
  lcdCtrl = _RAND_5[3:0];
  _RAND_6 = {1{`RANDOM}};
  i2cOut = _RAND_6[1:0];
  _RAND_7 = {1{`RANDOM}};
  i2cIn_REG = _RAND_7[1:0];
  _RAND_8 = {1{`RANDOM}};
  i2cIn = _RAND_8[1:0];
  _RAND_9 = {1{`RANDOM}};
  flashCtrl = _RAND_9[0:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
// boot ROM image: outside the SYNTHESIS guard, so that Yosys loads it into the block RAM
initial begin
  rom[0] = 32'd2181038391;
  rom[1] = 32'd4278255891;
  rom[2] = 151;
  rom[3] = 12615911;
  rom[4] = 111;
  rom[5] = 32'd4261478675;
  rom[6] = 1125923;
  rom[7] = 8465443;
  rom[8] = 9513507;
  rom[9] = 18950179;
  rom[10] = 19998243;
  rom[11] = 21046307;
  rom[12] = 1299;
  rom[13] = 268436919;
  rom[14] = 4195859;
  rom[15] = 12951587;
  rom[16] = 13633171;
  rom[17] = 1591;
  rom[18] = 2089158163;
  rom[19] = 40896275;
  rom[20] = 8759171;
  rom[21] = 1570707;
  rom[22] = 32'd4261907683;
  rom[23] = 1377555;
  rom[24] = 10880947;
  rom[25] = 267843219;
  rom[26] = 14000675;
  rom[27] = 509571;
  rom[28] = 32'd4276424931;
  rom[29] = 32'd2147484983;
  rom[30] = 32'd2779055543;
  rom[31] = 11870243;
  rom[32] = 1050131;
  rom[33] = 11945651;
  rom[34] = 2496275;
  rom[35] = 10946355;
  rom[36] = 23484307;
  rom[37] = 1447443;
  rom[38] = 14098467;
  rom[39] = 32'd4261905635;
  rom[40] = 32'd2147484983;
  rom[41] = 337411;
  rom[42] = 32'd2779055543;
  rom[43] = 917904483;
  rom[44] = 1050131;
  rom[45] = 2496275;
  rom[46] = 10946483;
  rom[47] = 501763;
  rom[48] = 11945651;
  rom[49] = 819466851;
  rom[50] = 23484051;
  rom[51] = 1447443;
  rom[52] = 32'd4261839587;
  rom[53] = 1427;
  rom[54] = 1555;
  rom[55] = 32'd2180908727;
  rom[56] = 32'd2654438711;
  rom[57] = 32'd2610234643;
  rom[58] = 67383;
  rom[59] = 1073743799;
  rom[60] = 12961843;
  rom[61] = 17211427;
  rom[62] = 15074867;
  rom[63] = 4621971;
  rom[64] = 10847667;
  rom[65] = 32'd4277540579;
  rom[66] = 1555;
  rom[67] = 1939;
  rom[68] = 1427;
  rom[69] = 32'd2180908855;
  rom[70] = 94373523;
  rom[71] = 14090403;
  rom[72] = 204474003;
  rom[73] = 14091043;
  rom[74] = 26295;
  rom[75] = 32'd2684782611;
  rom[76] = 32'd4278257847;
  rom[77] = 32'd4294477971;
  rom[78] = 12780215;
  rom[79] = 32'd4290773779;
  rom[80] = 66487;
  rom[81] = 32'd4294905399;
  rom[82] = 366691;
  rom[83] = 525971;
  rom[84] = 6654051;
  rom[85] = 20971631;
  rom[86] = 16139955;
  rom[87] = 6657635;
  rom[88] = 18282163;
  rom[89] = 5695155;
  rom[90] = 470659;
  rom[91] = 652123235;
  rom[92] = 32'd4291134867;
  rom[93] = 4654867;
  rom[94] = 7833523;
  rom[95] = 10880563;
  rom[96] = 32'd4257584355;
  rom[97] = 1299;
  rom[98] = 116393491;
  rom[99] = 268436919;
  rom[100] = 5815;
  rom[101] = 32'd2286323347;
  rom[102] = 27264787;
  rom[103] = 8759171;
  rom[104] = 1570707;
  rom[105] = 32'd4261907683;
  rom[106] = 1377555;
  rom[107] = 10913715;
  rom[108] = 267810323;
  rom[109] = 12952099;
  rom[110] = 509443;
  rom[111] = 32'd4276424931;
  rom[112] = 67110163;
  rom[113] = 151;
  rom[114] = 1216381159;
  rom[115] = 1299;
  rom[116] = 33555987;
  rom[117] = 268436919;
  rom[118] = 5815;
  rom[119] = 32'd2314634899;
  rom[120] = 18876179;
  rom[121] = 8759171;
  rom[122] = 1570707;
  rom[123] = 32'd4261907683;
  rom[124] = 1377555;
  rom[125] = 10913715;
  rom[126] = 267810323;
  rom[127] = 12952099;
  rom[128] = 509443;
  rom[129] = 32'd4276424931;
  rom[130] = 268436791;
  rom[131] = 1050003;
  rom[132] = 45425699;
  rom[133] = 179307923;
  rom[134] = 45424675;
  rom[135] = 38086019;
  rom[136] = 1439123;
  rom[137] = 32'd4261776611;
  rom[138] = 268436791;
  rom[139] = 33890307;
  rom[140] = 33891363;
  rom[141] = 33604919;
  rom[142] = 32'd4286915971;
  rom[143] = 52430355;
  rom[144] = 32'd4286916227;
  rom[145] = 1085703859;
  rom[146] = 32'd4274449635;
  rom[147] = 268436791;
  rom[148] = 1050003;
  rom[149] = 45425699;
  rom[150] = 3147155;
  rom[151] = 45424675;
  rom[152] = 38086019;
  rom[153] = 1439123;
  rom[154] = 32'd4261776611;
  rom[155] = 268436791;
  rom[156] = 33890307;
  rom[157] = 16778643;
  rom[158] = 45424675;
  rom[159] = 38086019;
  rom[160] = 1439123;
  rom[161] = 32'd4261776611;
  rom[162] = 268436791;
  rom[163] = 33890307;
  rom[164] = 33890339;
  rom[165] = 38086019;
  rom[166] = 1439123;
  rom[167] = 32'd4261776611;
  rom[168] = 268436791;
  rom[169] = 33890307;
  rom[170] = 33890339;
  rom[171] = 38086019;
  rom[172] = 1439123;
  rom[173] = 32'd4261776611;
  rom[174] = 268437943;
  rom[175] = 34185219;
  rom[176] = 151;
  rom[177] = 1073774823;
  rom[178] = 330003;
  rom[179] = 151;
  rom[180] = 1061191911;
  rom[181] = 328723;
  rom[182] = 151;
  rom[183] = 1048608999;
  rom[184] = 328851;
  rom[185] = 151;
  rom[186] = 1036026087;
  rom[187] = 827938231;
  rom[188] = 81102483;
  rom[189] = 349771363;
  rom[190] = 329491;
  rom[191] = 32'd4290774327;
  rom[192] = 32'd4294247699;
  rom[193] = 10749235;
  rom[194] = 23418131;
  rom[195] = 1072694675;
  rom[196] = 246769763;
  rom[197] = 3437843;
  rom[198] = 235213923;
  rom[199] = 32'd2147484983;
  rom[200] = 245829731;
  rom[201] = 2323;
  rom[202] = 2381075;
  rom[203] = 33884771;
  rom[204] = 2430227;
  rom[205] = 32'd2147486135;
  rom[206] = 20253235;
  rom[207] = 151;
  rom[208] = 943751399;
  rom[209] = 11116579;
  rom[210] = 33117587;
  rom[211] = 1644819;
  rom[212] = 12150195;
  rom[213] = 4819347;
  rom[214] = 11880755;
  rom[215] = 32'd4283011299;
  rom[216] = 268437943;
  rom[217] = 34186275;
  rom[218] = 244914787;
  rom[219] = 263443;
  rom[220] = 151;
  rom[221] = 767590631;
  rom[222] = 1299;
  rom[223] = 33555987;
  rom[224] = 1463;
  rom[225] = 2131068307;
  rom[226] = 45090451;
  rom[227] = 9021187;
  rom[228] = 1537811;
  rom[229] = 32'd4261874915;
  rom[230] = 1377555;
  rom[231] = 10848051;
  rom[232] = 267810323;
  rom[233] = 13214243;
  rom[234] = 476675;
  rom[235] = 32'd4275376355;
  rom[236] = 268436791;
  rom[237] = 2098579;
  rom[238] = 11870243;
  rom[239] = 32'd2147484983;
  rom[240] = 327911;
  rom[241] = 111;
  rom[242] = 32'd2147485111;
  rom[243] = 501251;
  rom[244] = 12019123;
  rom[245] = 5431;
  rom[246] = 32'd2205484307;
  rom[247] = 151;
  rom[248] = 163610855;
  rom[249] = 32'd2180908343;
  rom[250] = 468483;
  rom[251] = 1085605299;
  rom[252] = 5431;
  rom[253] = 32'd2275738899;
  rom[254] = 151;
  rom[255] = 134250727;
  rom[256] = 268436791;
  rom[257] = 33891363;
  rom[258] = 5431;
  rom[259] = 32'd2352284947;
  rom[260] = 1050039;
  rom[261] = 263699;
  rom[262] = 460435;
  rom[263] = 151;
  rom[264] = 96501991;
  rom[265] = 337411;
  rom[266] = 5431;
  rom[267] = 32'd2205484307;
  rom[268] = 32'd2147485111;
  rom[269] = 32'd2779055799;
  rom[270] = 151;
  rom[271] = 67141863;
  rom[272] = 34186275;
  rom[273] = 5431;
  rom[274] = 32'd2219115795;
  rom[275] = 1050039;
  rom[276] = 591379;
  rom[277] = 151;
  rom[278] = 37781735;
  rom[279] = 5431;
  rom[280] = 32'd2189755667;
  rom[281] = 1050039;
  rom[282] = 591379;
  rom[283] = 296595;
  rom[284] = 151;
  rom[285] = 8421607;
  rom[286] = 32'd4278255891;
  rom[287] = 1123875;
  rom[288] = 8463395;
  rom[289] = 9511459;
  rom[290] = 427027;
  rom[291] = 394387;
  rom[292] = 1555;
  rom[293] = 13633299;
  rom[294] = 268437175;
  rom[295] = 6071;
  rom[296] = 32'd2266466195;
  rom[297] = 8390675;
  rom[298] = 8824963;
  rom[299] = 1636499;
  rom[300] = 32'd4261973219;
  rom[301] = 1443347;
  rom[302] = 13076659;
  rom[303] = 267876115;
  rom[304] = 15114787;
  rom[305] = 575235;
  rom[306] = 32'd4278587619;
  rom[307] = 345603;
  rom[308] = 33948771;
  rom[309] = 268437175;
  rom[310] = 8824579;
  rom[311] = 1537811;
  rom[312] = 32'd4261874915;
  rom[313] = 267810323;
  rom[314] = 13017635;
  rom[315] = 1394179;
  rom[316] = 1377555;
  rom[317] = 32'd4261810915;
  rom[318] = 1299;
  rom[319] = 33556115;
  rom[320] = 268437047;
  rom[321] = 5943;
  rom[322] = 32'd2254898963;
  rom[323] = 4196243;
  rom[324] = 8792067;
  rom[325] = 1603603;
  rom[326] = 32'd4261940451;
  rom[327] = 1377555;
  rom[328] = 10946611;
  rom[329] = 267843219;
  rom[330] = 14033443;
  rom[331] = 542339;
  rom[332] = 32'd4277473507;
  rom[333] = 361747;
  rom[334] = 151;
  rom[335] = 557875431;
  rom[336] = 1299;
  rom[337] = 60818963;
  rom[338] = 268436919;
  rom[339] = 5815;
  rom[340] = 32'd2370209427;
  rom[341] = 2098963;
  rom[342] = 8759171;
  rom[343] = 1570707;
  rom[344] = 32'd4261907683;
  rom[345] = 1377555;
  rom[346] = 10913715;
  rom[347] = 267810323;
  rom[348] = 12952099;
  rom[349] = 509443;
  rom[350] = 32'd4276424931;
  rom[351] = 296211;
  rom[352] = 151;
  rom[353] = 482377959;
  rom[354] = 1299;
  rom[355] = 46138899;
  rom[356] = 268436919;
  rom[357] = 5815;
  rom[358] = 32'd2177271443;
  rom[359] = 11536147;
  rom[360] = 8759171;
  rom[361] = 1570707;
  rom[362] = 32'd4261907683;
  rom[363] = 1377555;
  rom[364] = 10913715;
  rom[365] = 267810323;
  rom[366] = 12952099;
  rom[367] = 509443;
  rom[368] = 32'd4276424931;
  rom[369] = 263443;
  rom[370] = 151;
  rom[371] = 406880487;
  rom[372] = 1299;
  rom[373] = 13633043;
  rom[374] = 268436919;
  rom[375] = 5815;
  rom[376] = 32'd2260108947;
  rom[377] = 2098963;
  rom[378] = 8759171;
  rom[379] = 1570707;
  rom[380] = 32'd4261907683;
  rom[381] = 1377555;
  rom[382] = 10913715;
  rom[383] = 267810323;
  rom[384] = 12952099;
  rom[385] = 509443;
  rom[386] = 32'd4276424931;
  rom[387] = 268436791;
  rom[388] = 1050003;
  rom[389] = 33605175;
  rom[390] = 202423;
  rom[391] = 32'd3557197459;
  rom[392] = 11870243;
  rom[393] = 32'd4286981891;
  rom[394] = 32'd4286982019;
  rom[395] = 1088915379;
  rom[396] = 32'd4275563747;
  rom[397] = 335907;
  rom[398] = 32'd4286981891;
  rom[399] = 32'd4286982019;
  rom[400] = 1088915379;
  rom[401] = 32'd4275563747;
  rom[402] = 32'd4255117423;
  rom[403] = 32'd4278255891;
  rom[404] = 1427;
  rom[405] = 32'd3435976247;
  rom[406] = 32'd3436578323;
  rom[407] = 10487443;
  rom[408] = 5310227;
  rom[409] = 9439123;
  rom[410] = 329747;
  rom[411] = 46478643;
  rom[412] = 3495187;
  rom[413] = 47515827;
  rom[414] = 1092094131;
  rom[415] = 50915475;
  rom[416] = 11993779;
  rom[417] = 1410451;
  rom[418] = 17989667;
  rom[419] = 32'd4245155555;
  rom[420] = 5309715;
  rom[421] = 268437047;
  rom[422] = 32'd4294280595;
  rom[423] = 11863731;
  rom[424] = 444035;
  rom[425] = 8791811;
  rom[426] = 1537811;
  rom[427] = 32'd4261874915;
  rom[428] = 14033443;
  rom[429] = 32'd4261778147;
  rom[430] = 16843027;
  rom[431] = 32871;
  rom[432] = 268436791;
  rom[433] = 33890339;
  rom[434] = 38086019;
  rom[435] = 1439123;
  rom[436] = 32'd4261776611;
  rom[437] = 268436919;
  rom[438] = 33924355;
  rom[439] = 33923107;
  rom[440] = 38118915;
  rom[441] = 1472019;
  rom[442] = 32'd4261809379;
  rom[443] = 268437047;
  rom[444] = 33957251;
  rom[445] = 33955875;
  rom[446] = 38151811;
  rom[447] = 1504915;
  rom[448] = 32'd4261842147;
  rom[449] = 268437175;
  rom[450] = 33990147;
  rom[451] = 33988643;
  rom[452] = 38184707;
  rom[453] = 1537811;
  rom[454] = 32'd4261874915;
  rom[455] = 267744531;
  rom[456] = 25531795;
  rom[457] = 17159571;
  rom[458] = 10872115;
  rom[459] = 268436919;
  rom[460] = 33924483;
  rom[461] = 25564691;
  rom[462] = 8803859;
  rom[463] = 12936499;
  rom[464] = 25531795;
  rom[465] = 11887923;
  rom[466] = 32871;
  rom[467] = 1427;
  rom[468] = 50333331;
  rom[469] = 268437047;
  rom[470] = 5943;
  rom[471] = 32'd2263287571;
  rom[472] = 2099091;
  rom[473] = 8792067;
  rom[474] = 1603603;
  rom[475] = 32'd4261940451;
  rom[476] = 1410451;
  rom[477] = 11995187;
  rom[478] = 267843219;
  rom[479] = 14033443;
  rom[480] = 542339;
  rom[481] = 32'd4277506275;
  rom[482] = 29361939;
  rom[483] = 5559;
  rom[484] = 32'd2334492051;
  rom[485] = 268437047;
  rom[486] = 460435;
  rom[487] = 15030067;
  rom[488] = 16217875;
  rom[489] = 15042355;
  rom[490] = 476931;
  rom[491] = 8791939;
  rom[492] = 1570707;
  rom[493] = 32'd4261907683;
  rom[494] = 15082019;
  rom[495] = 32'd4291200787;
  rom[496] = 32'd4228291811;
  rom[497] = 32871;
  rom[498] = 1130957325;
  rom[499] = 1735742277;
  rom[500] = 1345155681;
  rom[501] = 1377857394;
  rom[502] = 1228026710;
  rom[503] = 1646282317;
  rom[504] = 544501615;
  rom[505] = 978145106;
  rom[506] = 1380209440;
  rom[507] = 2116929;
  rom[508] = 1954112032;
  rom[509] = 539784037;
  rom[510] = 1667590243;
  rom[511] = 1836413803;
  rom[512] = 996896544;
  rom[513] = 1635021600;
  rom[514] = 1852404850;
  rom[515] = 1766662247;
  rom[516] = 1349481059;
  rom[517] = 1869116537;
  rom[518] = 658798;
  rom[519] = 2019893292;
  rom[520] = 1952671088;
  rom[521] = 2122853;
  rom[522] = 1734438249;
  rom[523] = 1751326821;
  rom[524] = 1936417637;
  rom[525] = 1627417973;
  rom[526] = 1701995620;
  rom[527] = 1948283763;
  rom[528] = 7631717;
  rom[529] = 1293971310;
  rom[530] = 1869767529;
  rom[531] = 1752463696;
  rom[532] = 1763733103;
  rom[533] = 1701273965;
  rom[534] = 544106784;
  rom[535] = 543516788;
  rom[536] = 1935764582;
  rom[537] = 1629487208;
  rom[538] = 218112116;
  rom[539] = 2016411658;
  rom[540] = 1644825856;
  rom[541] = 980709231;
  rom[542] = 1633943584;
  rom[543] = 1948279156;
  rom[544] = 7631717;
  rom[545] = 673213295;
  rom[546] = 1293955635;
  rom[547] = 1629504105;
  rom[548] = 1701995620;
  rom[549] = 1814066035;
  rom[550] = 1936027241;
  rom[551] = 536879148;
  rom[552] = 541223243;
  rom[553] = 1635017060;
  rom[554] = 1713388329;
  rom[555] = 1752392044;
  rom[556] = 825229344;
  rom[557] = 892613426;
  rom[558] = 959985462;
  rom[559] = 1684234849;
  rom[560] = 1644193381;
  rom[561] = 1763730529;
  rom[562] = 1701273965;
  rom[563] = 1634035744;
  rom[564] = 7497060;
  rom[565] = 8250;
  rom[566] = 0;
  rom[567] = 0;
  rom[568] = 0;
  rom[569] = 0;
  rom[570] = 0;
  rom[571] = 0;
  rom[572] = 0;
  rom[573] = 0;
  rom[574] = 0;
  rom[575] = 0;
  rom[576] = 0;
  rom[577] = 0;
  rom[578] = 0;
  rom[579] = 0;
  rom[580] = 0;
  rom[581] = 0;
  rom[582] = 0;
  rom[583] = 0;
  rom[584] = 0;
  rom[585] = 0;
  rom[586] = 0;
  rom[587] = 0;
  rom[588] = 0;
  rom[589] = 0;
  rom[590] = 0;
  rom[591] = 0;
  rom[592] = 0;
  rom[593] = 0;
  rom[594] = 0;
  rom[595] = 0;
  rom[596] = 0;
  rom[597] = 0;
  rom[598] = 0;
  rom[599] = 0;
  rom[600] = 0;
  rom[601] = 0;
  rom[602] = 0;
  rom[603] = 0;
  rom[604] = 0;
  rom[605] = 0;
  rom[606] = 0;
  rom[607] = 0;
  rom[608] = 0;
  rom[609] = 0;
  rom[610] = 0;
  rom[611] = 0;
  rom[612] = 0;
  rom[613] = 0;
  rom[614] = 0;
  rom[615] = 0;
  rom[616] = 0;
  rom[617] = 0;
  rom[618] = 0;
  rom[619] = 0;
  rom[620] = 0;
  rom[621] = 0;
  rom[622] = 0;
  rom[623] = 0;
  rom[624] = 0;
  rom[625] = 0;
  rom[626] = 0;
  rom[627] = 0;
  rom[628] = 0;
  rom[629] = 0;
  rom[630] = 0;
  rom[631] = 0;
  rom[632] = 0;
  rom[633] = 0;
  rom[634] = 0;
  rom[635] = 0;
  rom[636] = 0;
  rom[637] = 0;
  rom[638] = 0;
  rom[639] = 0;
  rom[640] = 0;
  rom[641] = 0;
  rom[642] = 0;
  rom[643] = 0;
  rom[644] = 0;
  rom[645] = 0;
  rom[646] = 0;
  rom[647] = 0;
  rom[648] = 0;
  rom[649] = 0;
  rom[650] = 0;
  rom[651] = 0;
  rom[652] = 0;
  rom[653] = 0;
  rom[654] = 0;
  rom[655] = 0;
  rom[656] = 0;
  rom[657] = 0;
  rom[658] = 0;
  rom[659] = 0;
  rom[660] = 0;
  rom[661] = 0;
  rom[662] = 0;
  rom[663] = 0;
  rom[664] = 0;
  rom[665] = 0;
  rom[666] = 0;
  rom[667] = 0;
  rom[668] = 0;
  rom[669] = 0;
  rom[670] = 0;
  rom[671] = 0;
  rom[672] = 0;
  rom[673] = 0;
  rom[674] = 0;
  rom[675] = 0;
  rom[676] = 0;
  rom[677] = 0;
  rom[678] = 0;
  rom[679] = 0;
  rom[680] = 0;
  rom[681] = 0;
  rom[682] = 0;
  rom[683] = 0;
  rom[684] = 0;
  rom[685] = 0;
  rom[686] = 0;
  rom[687] = 0;
  rom[688] = 0;
  rom[689] = 0;
  rom[690] = 0;
  rom[691] = 0;
  rom[692] = 0;
  rom[693] = 0;
  rom[694] = 0;
  rom[695] = 0;
  rom[696] = 0;
  rom[697] = 0;
  rom[698] = 0;
  rom[699] = 0;
  rom[700] = 0;
  rom[701] = 0;
  rom[702] = 0;
  rom[703] = 0;
  rom[704] = 0;
  rom[705] = 0;
  rom[706] = 0;
  rom[707] = 0;
  rom[708] = 0;
  rom[709] = 0;
  rom[710] = 0;
  rom[711] = 0;
  rom[712] = 0;
  rom[713] = 0;
  rom[714] = 0;
  rom[715] = 0;
  rom[716] = 0;
  rom[717] = 0;
  rom[718] = 0;
  rom[719] = 0;
  rom[720] = 0;
  rom[721] = 0;
  rom[722] = 0;
  rom[723] = 0;
  rom[724] = 0;
  rom[725] = 0;
  rom[726] = 0;
  rom[727] = 0;
  rom[728] = 0;
  rom[729] = 0;
  rom[730] = 0;
  rom[731] = 0;
  rom[732] = 0;
  rom[733] = 0;
  rom[734] = 0;
  rom[735] = 0;
  rom[736] = 0;
  rom[737] = 0;
  rom[738] = 0;
  rom[739] = 0;
  rom[740] = 0;
  rom[741] = 0;
  rom[742] = 0;
  rom[743] = 0;
  rom[744] = 0;
  rom[745] = 0;
  rom[746] = 0;
  rom[747] = 0;
  rom[748] = 0;
  rom[749] = 0;
  rom[750] = 0;
  rom[751] = 0;
  rom[752] = 0;
  rom[753] = 0;
  rom[754] = 0;
  rom[755] = 0;
  rom[756] = 0;
  rom[757] = 0;
  rom[758] = 0;
  rom[759] = 0;
  rom[760] = 0;
  rom[761] = 0;
  rom[762] = 0;
  rom[763] = 0;
  rom[764] = 0;
  rom[765] = 0;
  rom[766] = 0;
  rom[767] = 0;
  rom[768] = 0;
  rom[769] = 0;
  rom[770] = 0;
  rom[771] = 0;
  rom[772] = 0;
  rom[773] = 0;
  rom[774] = 0;
  rom[775] = 0;
  rom[776] = 0;
  rom[777] = 0;
  rom[778] = 0;
  rom[779] = 0;
  rom[780] = 0;
  rom[781] = 0;
  rom[782] = 0;
  rom[783] = 0;
  rom[784] = 0;
  rom[785] = 0;
  rom[786] = 0;
  rom[787] = 0;
  rom[788] = 0;
  rom[789] = 0;
  rom[790] = 0;
  rom[791] = 0;
  rom[792] = 0;
  rom[793] = 0;
  rom[794] = 0;
  rom[795] = 0;
  rom[796] = 0;
  rom[797] = 0;
  rom[798] = 0;
  rom[799] = 0;
  rom[800] = 0;
  rom[801] = 0;
  rom[802] = 0;
  rom[803] = 0;
  rom[804] = 0;
  rom[805] = 0;
  rom[806] = 0;
  rom[807] = 0;
  rom[808] = 0;
  rom[809] = 0;
  rom[810] = 0;
  rom[811] = 0;
  rom[812] = 0;
  rom[813] = 0;
  rom[814] = 0;
  rom[815] = 0;
  rom[816] = 0;
  rom[817] = 0;
  rom[818] = 0;
  rom[819] = 0;
  rom[820] = 0;
  rom[821] = 0;
  rom[822] = 0;
  rom[823] = 0;
  rom[824] = 0;
  rom[825] = 0;
  rom[826] = 0;
  rom[827] = 0;
  rom[828] = 0;
  rom[829] = 0;
  rom[830] = 0;
  rom[831] = 0;
  rom[832] = 0;
  rom[833] = 0;
  rom[834] = 0;
  rom[835] = 0;
  rom[836] = 0;
  rom[837] = 0;
  rom[838] = 0;
  rom[839] = 0;
  rom[840] = 0;
  rom[841] = 0;
  rom[842] = 0;
  rom[843] = 0;
  rom[844] = 0;
  rom[845] = 0;
  rom[846] = 0;
  rom[847] = 0;
  rom[848] = 0;
  rom[849] = 0;
  rom[850] = 0;
  rom[851] = 0;
  rom[852] = 0;
  rom[853] = 0;
  rom[854] = 0;
  rom[855] = 0;
  rom[856] = 0;
  rom[857] = 0;
  rom[858] = 0;
  rom[859] = 0;
  rom[860] = 0;
  rom[861] = 0;
  rom[862] = 0;
  rom[863] = 0;
  rom[864] = 0;
  rom[865] = 0;
  rom[866] = 0;
  rom[867] = 0;
  rom[868] = 0;
  rom[869] = 0;
  rom[870] = 0;
  rom[871] = 0;
  rom[872] = 0;
  rom[873] = 0;
  rom[874] = 0;
  rom[875] = 0;
  rom[876] = 0;
  rom[877] = 0;
  rom[878] = 0;
  rom[879] = 0;
  rom[880] = 0;
  rom[881] = 0;
  rom[882] = 0;
  rom[883] = 0;
  rom[884] = 0;
  rom[885] = 0;
  rom[886] = 0;
  rom[887] = 0;
  rom[888] = 0;
  rom[889] = 0;
  rom[890] = 0;
  rom[891] = 0;
  rom[892] = 0;
  rom[893] = 0;
  rom[894] = 0;
  rom[895] = 0;
  rom[896] = 0;
  rom[897] = 0;
  rom[898] = 0;
  rom[899] = 0;
  rom[900] = 0;
  rom[901] = 0;
  rom[902] = 0;
  rom[903] = 0;
  rom[904] = 0;
  rom[905] = 0;
  rom[906] = 0;
  rom[907] = 0;
  rom[908] = 0;
  rom[909] = 0;
  rom[910] = 0;
  rom[911] = 0;
  rom[912] = 0;
  rom[913] = 0;
  rom[914] = 0;
  rom[915] = 0;
  rom[916] = 0;
  rom[917] = 0;
  rom[918] = 0;
  rom[919] = 0;
  rom[920] = 0;
  rom[921] = 0;
  rom[922] = 0;
  rom[923] = 0;
  rom[924] = 0;
  rom[925] = 0;
  rom[926] = 0;
  rom[927] = 0;
  rom[928] = 0;
  rom[929] = 0;
  rom[930] = 0;
  rom[931] = 0;
  rom[932] = 0;
  rom[933] = 0;
  rom[934] = 0;
  rom[935] = 0;
  rom[936] = 0;
  rom[937] = 0;
  rom[938] = 0;
  rom[939] = 0;
  rom[940] = 0;
  rom[941] = 0;
  rom[942] = 0;
  rom[943] = 0;
  rom[944] = 0;
  rom[945] = 0;
  rom[946] = 0;
  rom[947] = 0;
  rom[948] = 0;
  rom[949] = 0;
  rom[950] = 0;
  rom[951] = 0;
  rom[952] = 0;
  rom[953] = 0;
  rom[954] = 0;
  rom[955] = 0;
  rom[956] = 0;
  rom[957] = 0;
  rom[958] = 0;
  rom[959] = 0;
  rom[960] = 0;
  rom[961] = 0;
  rom[962] = 0;
  rom[963] = 0;
  rom[964] = 0;
  rom[965] = 0;
  rom[966] = 0;
  rom[967] = 0;
  rom[968] = 0;
  rom[969] = 0;
  rom[970] = 0;
  rom[971] = 0;
  rom[972] = 0;
  rom[973] = 0;
  rom[974] = 0;
  rom[975] = 0;
  rom[976] = 0;
  rom[977] = 0;
  rom[978] = 0;
  rom[979] = 0;
  rom[980] = 0;
  rom[981] = 0;
  rom[982] = 0;
  rom[983] = 0;
  rom[984] = 0;
  rom[985] = 0;
  rom[986] = 0;
  rom[987] = 0;
  rom[988] = 0;
  rom[989] = 0;
  rom[990] = 0;
  rom[991] = 0;
  rom[992] = 0;
  rom[993] = 0;
  rom[994] = 0;
  rom[995] = 0;
  rom[996] = 0;
  rom[997] = 0;
  rom[998] = 0;
  rom[999] = 0;
  rom[1000] = 0;
  rom[1001] = 0;
  rom[1002] = 0;
  rom[1003] = 0;
  rom[1004] = 0;
  rom[1005] = 0;
  rom[1006] = 0;
  rom[1007] = 0;
  rom[1008] = 0;
  rom[1009] = 0;
  rom[1010] = 0;
  rom[1011] = 0;
  rom[1012] = 0;
  rom[1013] = 0;
  rom[1014] = 0;
  rom[1015] = 0;
  rom[1016] = 0;
  rom[1017] = 0;
  rom[1018] = 0;
  rom[1019] = 0;
  rom[1020] = 0;
  rom[1021] = 0;
  rom[1022] = 0;
  rom[1023] = 0;
end
endmodule
module TmdsSerializer(
  input        clock,
  input  [9:0] io_words_0, // @[src/main/scala/rv32i/Hdmi.scala 281:14]
  input  [9:0] io_words_1, // @[src/main/scala/rv32i/Hdmi.scala 281:14]
  input  [9:0] io_words_2, // @[src/main/scala/rv32i/Hdmi.scala 281:14]
  input        io_pixToggle, // @[src/main/scala/rv32i/Hdmi.scala 281:14]
  output       io_p_0, // @[src/main/scala/rv32i/Hdmi.scala 281:14]
  output       io_p_1, // @[src/main/scala/rv32i/Hdmi.scala 281:14]
  output       io_p_2, // @[src/main/scala/rv32i/Hdmi.scala 281:14]
  output       io_p_3, // @[src/main/scala/rv32i/Hdmi.scala 281:14]
  output       io_n_0, // @[src/main/scala/rv32i/Hdmi.scala 281:14]
  output       io_n_1, // @[src/main/scala/rv32i/Hdmi.scala 281:14]
  output       io_n_2, // @[src/main/scala/rv32i/Hdmi.scala 281:14]
  output       io_n_3 // @[src/main/scala/rv32i/Hdmi.scala 281:14]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
  reg [31:0] _RAND_9;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
  reg [31:0] _RAND_12;
  reg [31:0] _RAND_13;
  reg [31:0] _RAND_14;
  reg [31:0] _RAND_15;
  reg [31:0] _RAND_16;
  reg [31:0] _RAND_17;
  reg [31:0] _RAND_18;
  reg [31:0] _RAND_19;
  reg [31:0] _RAND_20;
  reg [31:0] _RAND_21;
  reg [31:0] _RAND_22;
  reg [31:0] _RAND_23;
  reg [31:0] _RAND_24;
  reg [31:0] _RAND_25;
  reg [31:0] _RAND_26;
  reg [31:0] _RAND_27;
`endif // RANDOMIZE_REG_INIT
  wire  oddr_p0_D0; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p0_D1; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p0_SCLK; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p0_RST; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p0_Q; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_n0_D0; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n0_D1; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n0_SCLK; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n0_RST; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n0_Q; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_p1_D0; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p1_D1; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p1_SCLK; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p1_RST; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p1_Q; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_n1_D0; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n1_D1; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n1_SCLK; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n1_RST; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n1_Q; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_p2_D0; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p2_D1; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p2_SCLK; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p2_RST; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p2_Q; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_n2_D0; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n2_D1; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n2_SCLK; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n2_RST; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n2_Q; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_p3_D0; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p3_D1; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p3_SCLK; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p3_RST; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_p3_Q; // @[src/main/scala/rv32i/Hdmi.scala 314:23]
  wire  oddr_n3_D0; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n3_D1; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n3_SCLK; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n3_RST; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  wire  oddr_n3_Q; // @[src/main/scala/rv32i/Hdmi.scala 315:23]
  reg  shs_t1_0; // @[src/main/scala/rv32i/Hdmi.scala 300:23]
  reg  shs_t2_0; // @[src/main/scala/rv32i/Hdmi.scala 301:23]
  reg  shs_e_0; // @[src/main/scala/rv32i/Hdmi.scala 302:23]
  reg [4:0] shs_ring_0; // @[src/main/scala/rv32i/Hdmi.scala 303:23]
  wire [4:0] _shs_ring_0_T_2 = {shs_ring_0[0],shs_ring_0[4:1]}; // @[src/main/scala/rv32i/Hdmi.scala 304:33]
  reg [9:0] sh_0; // @[src/main/scala/rv32i/Hdmi.scala 305:21]
  wire [9:0] _shs_sh_0_T_3 = {sh_0[1:0],sh_0[9:2]}; // @[src/main/scala/rv32i/Hdmi.scala 306:36]
  reg  shs_t1_1; // @[src/main/scala/rv32i/Hdmi.scala 300:23]
  reg  shs_t2_1; // @[src/main/scala/rv32i/Hdmi.scala 301:23]
  reg  shs_e_1; // @[src/main/scala/rv32i/Hdmi.scala 302:23]
  reg [4:0] shs_ring_1; // @[src/main/scala/rv32i/Hdmi.scala 303:23]
  wire [4:0] _shs_ring_1_T_2 = {shs_ring_1[0],shs_ring_1[4:1]}; // @[src/main/scala/rv32i/Hdmi.scala 304:33]
  reg [9:0] sh_1; // @[src/main/scala/rv32i/Hdmi.scala 305:21]
  wire [9:0] _shs_sh_1_T_3 = {sh_1[1:0],sh_1[9:2]}; // @[src/main/scala/rv32i/Hdmi.scala 306:36]
  reg  shs_t1_2; // @[src/main/scala/rv32i/Hdmi.scala 300:23]
  reg  shs_t2_2; // @[src/main/scala/rv32i/Hdmi.scala 301:23]
  reg  shs_e_2; // @[src/main/scala/rv32i/Hdmi.scala 302:23]
  reg [4:0] shs_ring_2; // @[src/main/scala/rv32i/Hdmi.scala 303:23]
  wire [4:0] _shs_ring_2_T_2 = {shs_ring_2[0],shs_ring_2[4:1]}; // @[src/main/scala/rv32i/Hdmi.scala 304:33]
  reg [9:0] sh_2; // @[src/main/scala/rv32i/Hdmi.scala 305:21]
  wire [9:0] _shs_sh_2_T_3 = {sh_2[1:0],sh_2[9:2]}; // @[src/main/scala/rv32i/Hdmi.scala 306:36]
  reg  shs_t1_3; // @[src/main/scala/rv32i/Hdmi.scala 300:23]
  reg  shs_t2_3; // @[src/main/scala/rv32i/Hdmi.scala 301:23]
  reg  shs_e_3; // @[src/main/scala/rv32i/Hdmi.scala 302:23]
  reg [4:0] shs_ring_3; // @[src/main/scala/rv32i/Hdmi.scala 303:23]
  wire [4:0] _shs_ring_3_T_2 = {shs_ring_3[0],shs_ring_3[4:1]}; // @[src/main/scala/rv32i/Hdmi.scala 304:33]
  reg [9:0] sh_3; // @[src/main/scala/rv32i/Hdmi.scala 305:21]
  wire [9:0] _shs_sh_3_T_3 = {sh_3[1:0],sh_3[9:2]}; // @[src/main/scala/rv32i/Hdmi.scala 306:36]
  reg [1:0] bits_p0; // @[src/main/scala/rv32i/Hdmi.scala 311:21]
  reg [1:0] bits_n0; // @[src/main/scala/rv32i/Hdmi.scala 312:21]
  reg [1:0] bits_p1; // @[src/main/scala/rv32i/Hdmi.scala 311:21]
  reg [1:0] bits_n1; // @[src/main/scala/rv32i/Hdmi.scala 312:21]
  reg [1:0] bits_p2; // @[src/main/scala/rv32i/Hdmi.scala 311:21]
  reg [1:0] bits_n2; // @[src/main/scala/rv32i/Hdmi.scala 312:21]
  reg [1:0] bits_p3; // @[src/main/scala/rv32i/Hdmi.scala 311:21]
  reg [1:0] bits_n3; // @[src/main/scala/rv32i/Hdmi.scala 312:21]
  ODDRX1F oddr_p0 ( // @[src/main/scala/rv32i/Hdmi.scala 314:23]
    .D0(oddr_p0_D0),
    .D1(oddr_p0_D1),
    .SCLK(oddr_p0_SCLK),
    .RST(oddr_p0_RST),
    .Q(oddr_p0_Q)
  );
  ODDRX1F oddr_n0 ( // @[src/main/scala/rv32i/Hdmi.scala 315:23]
    .D0(oddr_n0_D0),
    .D1(oddr_n0_D1),
    .SCLK(oddr_n0_SCLK),
    .RST(oddr_n0_RST),
    .Q(oddr_n0_Q)
  );
  ODDRX1F oddr_p1 ( // @[src/main/scala/rv32i/Hdmi.scala 314:23]
    .D0(oddr_p1_D0),
    .D1(oddr_p1_D1),
    .SCLK(oddr_p1_SCLK),
    .RST(oddr_p1_RST),
    .Q(oddr_p1_Q)
  );
  ODDRX1F oddr_n1 ( // @[src/main/scala/rv32i/Hdmi.scala 315:23]
    .D0(oddr_n1_D0),
    .D1(oddr_n1_D1),
    .SCLK(oddr_n1_SCLK),
    .RST(oddr_n1_RST),
    .Q(oddr_n1_Q)
  );
  ODDRX1F oddr_p2 ( // @[src/main/scala/rv32i/Hdmi.scala 314:23]
    .D0(oddr_p2_D0),
    .D1(oddr_p2_D1),
    .SCLK(oddr_p2_SCLK),
    .RST(oddr_p2_RST),
    .Q(oddr_p2_Q)
  );
  ODDRX1F oddr_n2 ( // @[src/main/scala/rv32i/Hdmi.scala 315:23]
    .D0(oddr_n2_D0),
    .D1(oddr_n2_D1),
    .SCLK(oddr_n2_SCLK),
    .RST(oddr_n2_RST),
    .Q(oddr_n2_Q)
  );
  ODDRX1F oddr_p3 ( // @[src/main/scala/rv32i/Hdmi.scala 314:23]
    .D0(oddr_p3_D0),
    .D1(oddr_p3_D1),
    .SCLK(oddr_p3_SCLK),
    .RST(oddr_p3_RST),
    .Q(oddr_p3_Q)
  );
  ODDRX1F oddr_n3 ( // @[src/main/scala/rv32i/Hdmi.scala 315:23]
    .D0(oddr_n3_D0),
    .D1(oddr_n3_D1),
    .SCLK(oddr_n3_SCLK),
    .RST(oddr_n3_RST),
    .Q(oddr_n3_Q)
  );
  assign io_p_0 = oddr_p0_Q; // @[src/main/scala/rv32i/Hdmi.scala 319:15]
  assign io_p_1 = oddr_p1_Q; // @[src/main/scala/rv32i/Hdmi.scala 319:15]
  assign io_p_2 = oddr_p2_Q; // @[src/main/scala/rv32i/Hdmi.scala 319:15]
  assign io_p_3 = oddr_p3_Q; // @[src/main/scala/rv32i/Hdmi.scala 319:15]
  assign io_n_0 = oddr_n0_Q; // @[src/main/scala/rv32i/Hdmi.scala 320:15]
  assign io_n_1 = oddr_n1_Q; // @[src/main/scala/rv32i/Hdmi.scala 320:15]
  assign io_n_2 = oddr_n2_Q; // @[src/main/scala/rv32i/Hdmi.scala 320:15]
  assign io_n_3 = oddr_n3_Q; // @[src/main/scala/rv32i/Hdmi.scala 320:15]
  assign oddr_p0_D0 = bits_p0[0]; // @[src/main/scala/rv32i/Hdmi.scala 317:22]
  assign oddr_p0_D1 = bits_p0[1]; // @[src/main/scala/rv32i/Hdmi.scala 317:42]
  assign oddr_p0_SCLK = clock; // @[src/main/scala/rv32i/Hdmi.scala 316:44]
  assign oddr_p0_RST = 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 316:63]
  assign oddr_n0_D0 = bits_n0[0]; // @[src/main/scala/rv32i/Hdmi.scala 318:22]
  assign oddr_n0_D1 = bits_n0[1]; // @[src/main/scala/rv32i/Hdmi.scala 318:42]
  assign oddr_n0_SCLK = clock; // @[src/main/scala/rv32i/Hdmi.scala 316:44]
  assign oddr_n0_RST = 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 316:63]
  assign oddr_p1_D0 = bits_p1[0]; // @[src/main/scala/rv32i/Hdmi.scala 317:22]
  assign oddr_p1_D1 = bits_p1[1]; // @[src/main/scala/rv32i/Hdmi.scala 317:42]
  assign oddr_p1_SCLK = clock; // @[src/main/scala/rv32i/Hdmi.scala 316:44]
  assign oddr_p1_RST = 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 316:63]
  assign oddr_n1_D0 = bits_n1[0]; // @[src/main/scala/rv32i/Hdmi.scala 318:22]
  assign oddr_n1_D1 = bits_n1[1]; // @[src/main/scala/rv32i/Hdmi.scala 318:42]
  assign oddr_n1_SCLK = clock; // @[src/main/scala/rv32i/Hdmi.scala 316:44]
  assign oddr_n1_RST = 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 316:63]
  assign oddr_p2_D0 = bits_p2[0]; // @[src/main/scala/rv32i/Hdmi.scala 317:22]
  assign oddr_p2_D1 = bits_p2[1]; // @[src/main/scala/rv32i/Hdmi.scala 317:42]
  assign oddr_p2_SCLK = clock; // @[src/main/scala/rv32i/Hdmi.scala 316:44]
  assign oddr_p2_RST = 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 316:63]
  assign oddr_n2_D0 = bits_n2[0]; // @[src/main/scala/rv32i/Hdmi.scala 318:22]
  assign oddr_n2_D1 = bits_n2[1]; // @[src/main/scala/rv32i/Hdmi.scala 318:42]
  assign oddr_n2_SCLK = clock; // @[src/main/scala/rv32i/Hdmi.scala 316:44]
  assign oddr_n2_RST = 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 316:63]
  assign oddr_p3_D0 = bits_p3[0]; // @[src/main/scala/rv32i/Hdmi.scala 317:22]
  assign oddr_p3_D1 = bits_p3[1]; // @[src/main/scala/rv32i/Hdmi.scala 317:42]
  assign oddr_p3_SCLK = clock; // @[src/main/scala/rv32i/Hdmi.scala 316:44]
  assign oddr_p3_RST = 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 316:63]
  assign oddr_n3_D0 = bits_n3[0]; // @[src/main/scala/rv32i/Hdmi.scala 318:22]
  assign oddr_n3_D1 = bits_n3[1]; // @[src/main/scala/rv32i/Hdmi.scala 318:42]
  assign oddr_n3_SCLK = clock; // @[src/main/scala/rv32i/Hdmi.scala 316:44]
  assign oddr_n3_RST = 1'h0; // @[src/main/scala/rv32i/Hdmi.scala 316:63]
  always @(posedge clock) begin
    shs_t1_0 <= io_pixToggle; // @[src/main/scala/rv32i/Hdmi.scala 300:{23,23,23}]
    shs_t2_0 <= shs_t1_0; // @[src/main/scala/rv32i/Hdmi.scala 301:{23,23,23}]
    shs_e_0 <= shs_t1_0 != shs_t2_0; // @[src/main/scala/rv32i/Hdmi.scala 302:54]
    if (shs_e_0) begin // @[src/main/scala/rv32i/Hdmi.scala 304:16]
      shs_ring_0 <= 5'h1;
    end else begin
      shs_ring_0 <= _shs_ring_0_T_2;
    end
    if (shs_ring_0[0]) begin // @[src/main/scala/rv32i/Hdmi.scala 306:14]
      sh_0 <= io_words_0;
    end else begin
      sh_0 <= _shs_sh_0_T_3;
    end
    shs_t1_1 <= ~io_pixToggle; // @[src/main/scala/rv32i/Hdmi.scala 300:46]
    shs_t2_1 <= shs_t1_1; // @[src/main/scala/rv32i/Hdmi.scala 301:{23,23,23}]
    shs_e_1 <= shs_t1_1 != shs_t2_1; // @[src/main/scala/rv32i/Hdmi.scala 302:54]
    if (shs_e_1) begin // @[src/main/scala/rv32i/Hdmi.scala 304:16]
      shs_ring_1 <= 5'h1;
    end else begin
      shs_ring_1 <= _shs_ring_1_T_2;
    end
    if (shs_ring_1[0]) begin // @[src/main/scala/rv32i/Hdmi.scala 306:14]
      sh_1 <= io_words_1;
    end else begin
      sh_1 <= _shs_sh_1_T_3;
    end
    shs_t1_2 <= io_pixToggle; // @[src/main/scala/rv32i/Hdmi.scala 300:{23,23,23}]
    shs_t2_2 <= ~shs_t1_2; // @[src/main/scala/rv32i/Hdmi.scala 301:36]
    shs_e_2 <= shs_t1_2 == shs_t2_2; // @[src/main/scala/rv32i/Hdmi.scala 302:39]
    if (shs_e_2) begin // @[src/main/scala/rv32i/Hdmi.scala 304:16]
      shs_ring_2 <= 5'h1;
    end else begin
      shs_ring_2 <= _shs_ring_2_T_2;
    end
    if (shs_ring_2[0]) begin // @[src/main/scala/rv32i/Hdmi.scala 306:14]
      sh_2 <= io_words_2;
    end else begin
      sh_2 <= _shs_sh_2_T_3;
    end
    shs_t1_3 <= ~io_pixToggle; // @[src/main/scala/rv32i/Hdmi.scala 300:46]
    shs_t2_3 <= ~shs_t1_3; // @[src/main/scala/rv32i/Hdmi.scala 301:36]
    shs_e_3 <= shs_t1_3 == shs_t2_3; // @[src/main/scala/rv32i/Hdmi.scala 302:39]
    if (shs_e_3) begin // @[src/main/scala/rv32i/Hdmi.scala 304:16]
      shs_ring_3 <= 5'h1;
    end else begin
      shs_ring_3 <= _shs_ring_3_T_2;
    end
    if (shs_ring_3[0]) begin // @[src/main/scala/rv32i/Hdmi.scala 306:14]
      sh_3 <= 10'h1f;
    end else begin
      sh_3 <= _shs_sh_3_T_3;
    end
    bits_p0 <= sh_0[1:0]; // @[src/main/scala/rv32i/Hdmi.scala 311:24]
    bits_n0 <= ~sh_0[1:0]; // @[src/main/scala/rv32i/Hdmi.scala 312:22]
    bits_p1 <= sh_1[1:0]; // @[src/main/scala/rv32i/Hdmi.scala 311:24]
    bits_n1 <= ~sh_1[1:0]; // @[src/main/scala/rv32i/Hdmi.scala 312:22]
    bits_p2 <= sh_2[1:0]; // @[src/main/scala/rv32i/Hdmi.scala 311:24]
    bits_n2 <= ~sh_2[1:0]; // @[src/main/scala/rv32i/Hdmi.scala 312:22]
    bits_p3 <= sh_3[1:0]; // @[src/main/scala/rv32i/Hdmi.scala 311:24]
    bits_n3 <= ~sh_3[1:0]; // @[src/main/scala/rv32i/Hdmi.scala 312:22]
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  shs_t1_0 = _RAND_0[0:0];
  _RAND_1 = {1{`RANDOM}};
  shs_t2_0 = _RAND_1[0:0];
  _RAND_2 = {1{`RANDOM}};
  shs_e_0 = _RAND_2[0:0];
  _RAND_3 = {1{`RANDOM}};
  shs_ring_0 = _RAND_3[4:0];
  _RAND_4 = {1{`RANDOM}};
  sh_0 = _RAND_4[9:0];
  _RAND_5 = {1{`RANDOM}};
  shs_t1_1 = _RAND_5[0:0];
  _RAND_6 = {1{`RANDOM}};
  shs_t2_1 = _RAND_6[0:0];
  _RAND_7 = {1{`RANDOM}};
  shs_e_1 = _RAND_7[0:0];
  _RAND_8 = {1{`RANDOM}};
  shs_ring_1 = _RAND_8[4:0];
  _RAND_9 = {1{`RANDOM}};
  sh_1 = _RAND_9[9:0];
  _RAND_10 = {1{`RANDOM}};
  shs_t1_2 = _RAND_10[0:0];
  _RAND_11 = {1{`RANDOM}};
  shs_t2_2 = _RAND_11[0:0];
  _RAND_12 = {1{`RANDOM}};
  shs_e_2 = _RAND_12[0:0];
  _RAND_13 = {1{`RANDOM}};
  shs_ring_2 = _RAND_13[4:0];
  _RAND_14 = {1{`RANDOM}};
  sh_2 = _RAND_14[9:0];
  _RAND_15 = {1{`RANDOM}};
  shs_t1_3 = _RAND_15[0:0];
  _RAND_16 = {1{`RANDOM}};
  shs_t2_3 = _RAND_16[0:0];
  _RAND_17 = {1{`RANDOM}};
  shs_e_3 = _RAND_17[0:0];
  _RAND_18 = {1{`RANDOM}};
  shs_ring_3 = _RAND_18[4:0];
  _RAND_19 = {1{`RANDOM}};
  sh_3 = _RAND_19[9:0];
  _RAND_20 = {1{`RANDOM}};
  bits_p0 = _RAND_20[1:0];
  _RAND_21 = {1{`RANDOM}};
  bits_n0 = _RAND_21[1:0];
  _RAND_22 = {1{`RANDOM}};
  bits_p1 = _RAND_22[1:0];
  _RAND_23 = {1{`RANDOM}};
  bits_n1 = _RAND_23[1:0];
  _RAND_24 = {1{`RANDOM}};
  bits_p2 = _RAND_24[1:0];
  _RAND_25 = {1{`RANDOM}};
  bits_n2 = _RAND_25[1:0];
  _RAND_26 = {1{`RANDOM}};
  bits_p3 = _RAND_26[1:0];
  _RAND_27 = {1{`RANDOM}};
  bits_n3 = _RAND_27[1:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module MpyTop(
  input         clk_i, // @[src/main/scala/rv32i/MpySoc.scala 250:19]
  output        led_r, // @[src/main/scala/rv32i/MpySoc.scala 251:19]
  output        led_g, // @[src/main/scala/rv32i/MpySoc.scala 252:19]
  output        led_b, // @[src/main/scala/rv32i/MpySoc.scala 253:19]
  output        uart_tx, // @[src/main/scala/rv32i/MpySoc.scala 254:19]
  input         uart_rx, // @[src/main/scala/rv32i/MpySoc.scala 255:19]
  inout         i2c_scl, // @[src/main/scala/rv32i/MpySoc.scala 256:19]
  inout         i2c_sda, // @[src/main/scala/rv32i/MpySoc.scala 257:19]
  output        io_P7, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_R6, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_T4, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_T3, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_T6, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_R5, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_R4, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_R3, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_P1, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_N1, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_M1, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_K1, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_N3, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_M2, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_L2, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        io_G2, // @[src/main/scala/rv32i/MpySoc.scala 258:54]
  output        sdram_clk, // @[src/main/scala/rv32i/MpySoc.scala 259:22]
  output [12:0] sdram_a, // @[src/main/scala/rv32i/MpySoc.scala 260:22]
  output [1:0]  sdram_ba, // @[src/main/scala/rv32i/MpySoc.scala 261:22]
  output        sdram_cs_n, // @[src/main/scala/rv32i/MpySoc.scala 262:22]
  output        sdram_ras_n, // @[src/main/scala/rv32i/MpySoc.scala 263:23]
  output        sdram_cas_n, // @[src/main/scala/rv32i/MpySoc.scala 264:23]
  output        sdram_we_n, // @[src/main/scala/rv32i/MpySoc.scala 265:22]
  output        sdram_cke, // @[src/main/scala/rv32i/MpySoc.scala 266:22]
  output [1:0]  sdram_dm, // @[src/main/scala/rv32i/MpySoc.scala 267:22]
  inout         sdram_dq_0, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_1, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_2, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_3, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_4, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_5, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_6, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_7, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_8, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_9, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_10, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_11, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_12, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_13, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_14, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  inout         sdram_dq_15, // @[src/main/scala/rv32i/MpySoc.scala 268:44]
  output        flash_cs_n, // @[src/main/scala/rv32i/MpySoc.scala 269:22]
  output        flash_mosi, // @[src/main/scala/rv32i/MpySoc.scala 270:22]
  input         flash_miso, // @[src/main/scala/rv32i/MpySoc.scala 271:22]
  output        esp_tx, // @[src/main/scala/rv32i/MpySoc.scala 272:22]
  input         esp_rx, // @[src/main/scala/rv32i/MpySoc.scala 273:22]
  output        hdmi_p_0, // @[src/main/scala/rv32i/MpySoc.scala 275:39]
  output        hdmi_p_1, // @[src/main/scala/rv32i/MpySoc.scala 275:39]
  output        hdmi_p_2, // @[src/main/scala/rv32i/MpySoc.scala 275:39]
  output        hdmi_p_3, // @[src/main/scala/rv32i/MpySoc.scala 275:39]
  output        hdmi_n_0, // @[src/main/scala/rv32i/MpySoc.scala 276:39]
  output        hdmi_n_1, // @[src/main/scala/rv32i/MpySoc.scala 276:39]
  output        hdmi_n_2, // @[src/main/scala/rv32i/MpySoc.scala 276:39]
  output        hdmi_n_3 // @[src/main/scala/rv32i/MpySoc.scala 276:39]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
`endif // RANDOMIZE_REG_INIT
  wire  soc_clock; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_reset; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire [2:0] soc_io_led; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_uartTx; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_uartRx; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_uart1Tx; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_uart1Rx; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_0_0; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_0_1; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_0_2; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_0_3; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_0_4; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_0_5; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_0_6; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_0_7; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_1_0; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_1_1; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_1_2; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_1_3; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_1_4; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_1_5; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_1_6; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_lcd_1_7; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_i2c_sclLow; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_i2c_sdaLow; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_i2c_scl; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_i2c_sda; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire [12:0] soc_io_sdram_a; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire [1:0] soc_io_sdram_ba; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_sdram_csN; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_sdram_rasN; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_sdram_casN; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_sdram_weN; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire [1:0] soc_io_sdram_dqm; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire [15:0] soc_io_sdram_dqOut; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire [15:0] soc_io_sdram_dqIn; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_flash_csN; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_flash_sck; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_flash_mosi; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_flash_miso; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_pixClk; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  soc_io_pixRst; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire [9:0] soc_io_tmds_0; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire [9:0] soc_io_tmds_1; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire [9:0] soc_io_tmds_2; // @[src/main/scala/rv32i/MpySoc.scala 283:11]
  wire  pll_clkin; // @[src/main/scala/rv32i/MpySoc.scala 287:19]
  wire  pll_clk5x; // @[src/main/scala/rv32i/MpySoc.scala 287:19]
  wire  pll_clkpix; // @[src/main/scala/rv32i/MpySoc.scala 287:19]
  wire  pll_locked; // @[src/main/scala/rv32i/MpySoc.scala 287:19]
  wire  ser_clock; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire [9:0] ser_io_words_0; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire [9:0] ser_io_words_1; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire [9:0] ser_io_words_2; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire  ser_io_pixToggle; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire  ser_io_p_0; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire  ser_io_p_1; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire  ser_io_p_2; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire  ser_io_p_3; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire  ser_io_n_0; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire  ser_io_n_1; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire  ser_io_n_2; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire  ser_io_n_3; // @[src/main/scala/rv32i/MpySoc.scala 292:62]
  wire  soc_io_i2c_scl_scl_buf_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_i2c_scl_scl_buf_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_i2c_scl_scl_buf_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_i2c_sda_sda_buf_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_i2c_sda_sda_buf_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_i2c_sda_sda_buf_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  clkOut_D0; // @[src/main/scala/rv32i/MpySoc.scala 314:22]
  wire  clkOut_D1; // @[src/main/scala/rv32i/MpySoc.scala 314:22]
  wire  clkOut_SCLK; // @[src/main/scala/rv32i/MpySoc.scala 314:22]
  wire  clkOut_RST; // @[src/main/scala/rv32i/MpySoc.scala 314:22]
  wire  clkOut_Q; // @[src/main/scala/rv32i/MpySoc.scala 314:22]
  wire  soc_io_sdram_dqIn_dq_buf_0_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_0_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_0_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_1_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_1_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_1_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_2_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_2_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_2_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_3_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_3_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_3_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_4_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_4_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_4_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_5_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_5_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_5_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_6_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_6_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_6_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_7_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_7_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_7_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_8_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_8_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_8_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_9_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_9_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_9_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_10_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_10_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_10_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_11_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_11_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_11_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_12_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_12_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_12_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_13_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_13_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_13_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_14_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_14_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_14_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_15_I; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_15_T; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  soc_io_sdram_dqIn_dq_buf_15_O; // @[src/main/scala/rv32i/MpySoc.scala 304:20]
  wire  mclk_USRMCLKI; // @[src/main/scala/rv32i/MpySoc.scala 326:20]
  wire  mclk_USRMCLKTS; // @[src/main/scala/rv32i/MpySoc.scala 326:20]
  reg [3:0] porCount; // @[src/main/scala/rv32i/MpySoc.scala 278:61]
  wire  porDone = &porCount; // @[src/main/scala/rv32i/MpySoc.scala 279:27]
  wire  _T = ~porDone; // @[src/main/scala/rv32i/MpySoc.scala 280:44]
  wire [3:0] _porCount_T_1 = porCount + 4'h1; // @[src/main/scala/rv32i/MpySoc.scala 280:77]
  reg  pixRst_REG; // @[src/main/scala/rv32i/MpySoc.scala 289:75]
  reg  pixRst; // @[src/main/scala/rv32i/MpySoc.scala 289:67]
  reg  ser_io_pixToggle_t; // @[src/main/scala/rv32i/MpySoc.scala 294:82]
  wire [7:0] soc_io_sdram_dqIn_lo = {soc_io_sdram_dqIn_dq_buf_7_O,soc_io_sdram_dqIn_dq_buf_6_O,
    soc_io_sdram_dqIn_dq_buf_5_O,soc_io_sdram_dqIn_dq_buf_4_O,soc_io_sdram_dqIn_dq_buf_3_O,soc_io_sdram_dqIn_dq_buf_2_O,
    soc_io_sdram_dqIn_dq_buf_1_O,soc_io_sdram_dqIn_dq_buf_0_O}; // @[src/main/scala/rv32i/MpySoc.scala 323:16]
  wire [7:0] soc_io_sdram_dqIn_hi = {soc_io_sdram_dqIn_dq_buf_15_O,soc_io_sdram_dqIn_dq_buf_14_O,
    soc_io_sdram_dqIn_dq_buf_13_O,soc_io_sdram_dqIn_dq_buf_12_O,soc_io_sdram_dqIn_dq_buf_11_O,
    soc_io_sdram_dqIn_dq_buf_10_O,soc_io_sdram_dqIn_dq_buf_9_O,soc_io_sdram_dqIn_dq_buf_8_O}; // @[src/main/scala/rv32i/MpySoc.scala 323:16]
  MpySoC soc ( // @[src/main/scala/rv32i/MpySoc.scala 283:11]
    .clock(soc_clock),
    .reset(soc_reset),
    .io_led(soc_io_led),
    .io_uartTx(soc_io_uartTx),
    .io_uartRx(soc_io_uartRx),
    .io_uart1Tx(soc_io_uart1Tx),
    .io_uart1Rx(soc_io_uart1Rx),
    .io_lcd_0_0(soc_io_lcd_0_0),
    .io_lcd_0_1(soc_io_lcd_0_1),
    .io_lcd_0_2(soc_io_lcd_0_2),
    .io_lcd_0_3(soc_io_lcd_0_3),
    .io_lcd_0_4(soc_io_lcd_0_4),
    .io_lcd_0_5(soc_io_lcd_0_5),
    .io_lcd_0_6(soc_io_lcd_0_6),
    .io_lcd_0_7(soc_io_lcd_0_7),
    .io_lcd_1_0(soc_io_lcd_1_0),
    .io_lcd_1_1(soc_io_lcd_1_1),
    .io_lcd_1_2(soc_io_lcd_1_2),
    .io_lcd_1_3(soc_io_lcd_1_3),
    .io_lcd_1_4(soc_io_lcd_1_4),
    .io_lcd_1_5(soc_io_lcd_1_5),
    .io_lcd_1_6(soc_io_lcd_1_6),
    .io_lcd_1_7(soc_io_lcd_1_7),
    .io_i2c_sclLow(soc_io_i2c_sclLow),
    .io_i2c_sdaLow(soc_io_i2c_sdaLow),
    .io_i2c_scl(soc_io_i2c_scl),
    .io_i2c_sda(soc_io_i2c_sda),
    .io_sdram_a(soc_io_sdram_a),
    .io_sdram_ba(soc_io_sdram_ba),
    .io_sdram_csN(soc_io_sdram_csN),
    .io_sdram_rasN(soc_io_sdram_rasN),
    .io_sdram_casN(soc_io_sdram_casN),
    .io_sdram_weN(soc_io_sdram_weN),
    .io_sdram_dqm(soc_io_sdram_dqm),
    .io_sdram_dqOut(soc_io_sdram_dqOut),
    .io_sdram_dqOe(soc_io_sdram_dqOe),
    .io_sdram_dqIn(soc_io_sdram_dqIn),
    .io_flash_csN(soc_io_flash_csN),
    .io_flash_sck(soc_io_flash_sck),
    .io_flash_mosi(soc_io_flash_mosi),
    .io_flash_miso(soc_io_flash_miso),
    .io_pixClk(soc_io_pixClk),
    .io_pixRst(soc_io_pixRst),
    .io_tmds_0(soc_io_tmds_0),
    .io_tmds_1(soc_io_tmds_1),
    .io_tmds_2(soc_io_tmds_2)
  );
  HdmiPll pll ( // @[src/main/scala/rv32i/MpySoc.scala 287:19]
    .clkin(pll_clkin),
    .clk5x(pll_clk5x),
    .clkpix(pll_clkpix),
    .locked(pll_locked)
  );
  TmdsSerializer ser ( // @[src/main/scala/rv32i/MpySoc.scala 292:62]
    .clock(ser_clock),
    .io_words_0(ser_io_words_0),
    .io_words_1(ser_io_words_1),
    .io_words_2(ser_io_words_2),
    .io_pixToggle(ser_io_pixToggle),
    .io_p_0(ser_io_p_0),
    .io_p_1(ser_io_p_1),
    .io_p_2(ser_io_p_2),
    .io_p_3(ser_io_p_3),
    .io_n_0(ser_io_n_0),
    .io_n_1(ser_io_n_1),
    .io_n_2(ser_io_n_2),
    .io_n_3(ser_io_n_3)
  );
  BB soc_io_i2c_scl_scl_buf ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_i2c_scl_scl_buf_I),
    .T(soc_io_i2c_scl_scl_buf_T),
    .O(soc_io_i2c_scl_scl_buf_O),
    .B(i2c_scl)
  );
  BB soc_io_i2c_sda_sda_buf ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_i2c_sda_sda_buf_I),
    .T(soc_io_i2c_sda_sda_buf_T),
    .O(soc_io_i2c_sda_sda_buf_O),
    .B(i2c_sda)
  );
  ODDRX1F clkOut ( // @[src/main/scala/rv32i/MpySoc.scala 314:22]
    .D0(clkOut_D0),
    .D1(clkOut_D1),
    .SCLK(clkOut_SCLK),
    .RST(clkOut_RST),
    .Q(clkOut_Q)
  );
  BB soc_io_sdram_dqIn_dq_buf_0 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_0_I),
    .T(soc_io_sdram_dqIn_dq_buf_0_T),
    .O(soc_io_sdram_dqIn_dq_buf_0_O),
    .B(sdram_dq_0)
  );
  BB soc_io_sdram_dqIn_dq_buf_1 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_1_I),
    .T(soc_io_sdram_dqIn_dq_buf_1_T),
    .O(soc_io_sdram_dqIn_dq_buf_1_O),
    .B(sdram_dq_1)
  );
  BB soc_io_sdram_dqIn_dq_buf_2 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_2_I),
    .T(soc_io_sdram_dqIn_dq_buf_2_T),
    .O(soc_io_sdram_dqIn_dq_buf_2_O),
    .B(sdram_dq_2)
  );
  BB soc_io_sdram_dqIn_dq_buf_3 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_3_I),
    .T(soc_io_sdram_dqIn_dq_buf_3_T),
    .O(soc_io_sdram_dqIn_dq_buf_3_O),
    .B(sdram_dq_3)
  );
  BB soc_io_sdram_dqIn_dq_buf_4 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_4_I),
    .T(soc_io_sdram_dqIn_dq_buf_4_T),
    .O(soc_io_sdram_dqIn_dq_buf_4_O),
    .B(sdram_dq_4)
  );
  BB soc_io_sdram_dqIn_dq_buf_5 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_5_I),
    .T(soc_io_sdram_dqIn_dq_buf_5_T),
    .O(soc_io_sdram_dqIn_dq_buf_5_O),
    .B(sdram_dq_5)
  );
  BB soc_io_sdram_dqIn_dq_buf_6 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_6_I),
    .T(soc_io_sdram_dqIn_dq_buf_6_T),
    .O(soc_io_sdram_dqIn_dq_buf_6_O),
    .B(sdram_dq_6)
  );
  BB soc_io_sdram_dqIn_dq_buf_7 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_7_I),
    .T(soc_io_sdram_dqIn_dq_buf_7_T),
    .O(soc_io_sdram_dqIn_dq_buf_7_O),
    .B(sdram_dq_7)
  );
  BB soc_io_sdram_dqIn_dq_buf_8 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_8_I),
    .T(soc_io_sdram_dqIn_dq_buf_8_T),
    .O(soc_io_sdram_dqIn_dq_buf_8_O),
    .B(sdram_dq_8)
  );
  BB soc_io_sdram_dqIn_dq_buf_9 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_9_I),
    .T(soc_io_sdram_dqIn_dq_buf_9_T),
    .O(soc_io_sdram_dqIn_dq_buf_9_O),
    .B(sdram_dq_9)
  );
  BB soc_io_sdram_dqIn_dq_buf_10 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_10_I),
    .T(soc_io_sdram_dqIn_dq_buf_10_T),
    .O(soc_io_sdram_dqIn_dq_buf_10_O),
    .B(sdram_dq_10)
  );
  BB soc_io_sdram_dqIn_dq_buf_11 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_11_I),
    .T(soc_io_sdram_dqIn_dq_buf_11_T),
    .O(soc_io_sdram_dqIn_dq_buf_11_O),
    .B(sdram_dq_11)
  );
  BB soc_io_sdram_dqIn_dq_buf_12 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_12_I),
    .T(soc_io_sdram_dqIn_dq_buf_12_T),
    .O(soc_io_sdram_dqIn_dq_buf_12_O),
    .B(sdram_dq_12)
  );
  BB soc_io_sdram_dqIn_dq_buf_13 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_13_I),
    .T(soc_io_sdram_dqIn_dq_buf_13_T),
    .O(soc_io_sdram_dqIn_dq_buf_13_O),
    .B(sdram_dq_13)
  );
  BB soc_io_sdram_dqIn_dq_buf_14 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_14_I),
    .T(soc_io_sdram_dqIn_dq_buf_14_T),
    .O(soc_io_sdram_dqIn_dq_buf_14_O),
    .B(sdram_dq_14)
  );
  BB soc_io_sdram_dqIn_dq_buf_15 ( // @[src/main/scala/rv32i/MpySoc.scala 304:20]
    .I(soc_io_sdram_dqIn_dq_buf_15_I),
    .T(soc_io_sdram_dqIn_dq_buf_15_T),
    .O(soc_io_sdram_dqIn_dq_buf_15_O),
    .B(sdram_dq_15)
  );
  USRMCLK mclk ( // @[src/main/scala/rv32i/MpySoc.scala 326:20]
    .USRMCLKI(mclk_USRMCLKI),
    .USRMCLKTS(mclk_USRMCLKTS)
  );
  assign led_r = soc_io_led[0]; // @[src/main/scala/rv32i/MpySoc.scala 298:22]
  assign led_g = soc_io_led[1]; // @[src/main/scala/rv32i/MpySoc.scala 299:22]
  assign led_b = soc_io_led[2]; // @[src/main/scala/rv32i/MpySoc.scala 300:22]
  assign uart_tx = soc_io_uartTx; // @[src/main/scala/rv32i/MpySoc.scala 297:11]
  assign io_P7 = soc_io_lcd_0_0; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_R6 = soc_io_lcd_0_1; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_T4 = soc_io_lcd_0_2; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_T3 = soc_io_lcd_0_3; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_T6 = soc_io_lcd_0_4; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_R5 = soc_io_lcd_0_5; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_R4 = soc_io_lcd_0_6; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_R3 = soc_io_lcd_0_7; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_P1 = soc_io_lcd_1_0; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_N1 = soc_io_lcd_1_1; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_M1 = soc_io_lcd_1_2; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_K1 = soc_io_lcd_1_3; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_N3 = soc_io_lcd_1_4; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_M2 = soc_io_lcd_1_5; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_L2 = soc_io_lcd_1_6; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign io_G2 = soc_io_lcd_1_7; // @[src/main/scala/rv32i/MpySoc.scala 301:78]
  assign sdram_clk = clkOut_Q; // @[src/main/scala/rv32i/MpySoc.scala 319:13]
  assign sdram_a = soc_io_sdram_a; // @[src/main/scala/rv32i/MpySoc.scala 321:11]
  assign sdram_ba = soc_io_sdram_ba; // @[src/main/scala/rv32i/MpySoc.scala 321:28]
  assign sdram_cs_n = soc_io_sdram_csN; // @[src/main/scala/rv32i/MpySoc.scala 321:48]
  assign sdram_ras_n = soc_io_sdram_rasN; // @[src/main/scala/rv32i/MpySoc.scala 321:70]
  assign sdram_cas_n = soc_io_sdram_casN; // @[src/main/scala/rv32i/MpySoc.scala 321:93]
  assign sdram_we_n = soc_io_sdram_weN; // @[src/main/scala/rv32i/MpySoc.scala 322:14]
  assign sdram_cke = 1'h1; // @[src/main/scala/rv32i/MpySoc.scala 322:34]
  assign sdram_dm = soc_io_sdram_dqm; // @[src/main/scala/rv32i/MpySoc.scala 322:53]
  assign flash_cs_n = soc_io_flash_csN; // @[src/main/scala/rv32i/MpySoc.scala 329:14]
  assign flash_mosi = soc_io_flash_mosi; // @[src/main/scala/rv32i/MpySoc.scala 330:14]
  assign esp_tx = soc_io_uart1Tx; // @[src/main/scala/rv32i/MpySoc.scala 332:10]
  assign hdmi_p_0 = ser_io_p_0; // @[src/main/scala/rv32i/MpySoc.scala 295:36]
  assign hdmi_p_1 = ser_io_p_1; // @[src/main/scala/rv32i/MpySoc.scala 295:36]
  assign hdmi_p_2 = ser_io_p_2; // @[src/main/scala/rv32i/MpySoc.scala 295:36]
  assign hdmi_p_3 = ser_io_p_3; // @[src/main/scala/rv32i/MpySoc.scala 295:36]
  assign hdmi_n_0 = ser_io_n_0; // @[src/main/scala/rv32i/MpySoc.scala 295:62]
  assign hdmi_n_1 = ser_io_n_1; // @[src/main/scala/rv32i/MpySoc.scala 295:62]
  assign hdmi_n_2 = ser_io_n_2; // @[src/main/scala/rv32i/MpySoc.scala 295:62]
  assign hdmi_n_3 = ser_io_n_3; // @[src/main/scala/rv32i/MpySoc.scala 295:62]
  assign soc_clock = clk_i;
  assign soc_reset = ~porDone; // @[src/main/scala/rv32i/MpySoc.scala 282:38]
  assign soc_io_uartRx = uart_rx; // @[src/main/scala/rv32i/MpySoc.scala 296:17]
  assign soc_io_uart1Rx = esp_rx; // @[src/main/scala/rv32i/MpySoc.scala 333:18]
  assign soc_io_i2c_scl = soc_io_i2c_scl_scl_buf_O; // @[src/main/scala/rv32i/MpySoc.scala 310:18]
  assign soc_io_i2c_sda = soc_io_i2c_sda_sda_buf_O; // @[src/main/scala/rv32i/MpySoc.scala 311:18]
  assign soc_io_sdram_dqIn = {soc_io_sdram_dqIn_hi,soc_io_sdram_dqIn_lo}; // @[src/main/scala/rv32i/MpySoc.scala 323:16]
  assign soc_io_flash_miso = flash_miso; // @[src/main/scala/rv32i/MpySoc.scala 331:21]
  assign soc_io_pixClk = pll_clkpix; // @[src/main/scala/rv32i/MpySoc.scala 290:17]
  assign soc_io_pixRst = pixRst; // @[src/main/scala/rv32i/MpySoc.scala 291:17]
  assign pll_clkin = clk_i; // @[src/main/scala/rv32i/MpySoc.scala 288:16]
  assign ser_clock = pll_clk5x;
  assign ser_io_words_0 = soc_io_tmds_0; // @[src/main/scala/rv32i/MpySoc.scala 293:16]
  assign ser_io_words_1 = soc_io_tmds_1; // @[src/main/scala/rv32i/MpySoc.scala 293:16]
  assign ser_io_words_2 = soc_io_tmds_2; // @[src/main/scala/rv32i/MpySoc.scala 293:16]
  assign ser_io_pixToggle = ser_io_pixToggle_t; // @[src/main/scala/rv32i/MpySoc.scala 294:20]
  assign soc_io_i2c_scl_scl_buf_I = 1'h0; // @[src/main/scala/rv32i/MpySoc.scala 305:13]
  assign soc_io_i2c_scl_scl_buf_T = ~soc_io_i2c_sclLow; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_i2c_sda_sda_buf_I = 1'h0; // @[src/main/scala/rv32i/MpySoc.scala 305:13]
  assign soc_io_i2c_sda_sda_buf_T = ~soc_io_i2c_sdaLow; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign clkOut_D0 = 1'h0; // @[src/main/scala/rv32i/MpySoc.scala 315:16]
  assign clkOut_D1 = 1'h1; // @[src/main/scala/rv32i/MpySoc.scala 316:16]
  assign clkOut_SCLK = clk_i; // @[src/main/scala/rv32i/MpySoc.scala 317:18]
  assign clkOut_RST = 1'h0; // @[src/main/scala/rv32i/MpySoc.scala 318:17]
  assign soc_io_sdram_dqIn_dq_buf_0_I = soc_io_sdram_dqOut[0]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_0_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_1_I = soc_io_sdram_dqOut[1]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_1_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_2_I = soc_io_sdram_dqOut[2]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_2_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_3_I = soc_io_sdram_dqOut[3]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_3_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_4_I = soc_io_sdram_dqOut[4]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_4_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_5_I = soc_io_sdram_dqOut[5]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_5_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_6_I = soc_io_sdram_dqOut[6]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_6_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_7_I = soc_io_sdram_dqOut[7]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_7_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_8_I = soc_io_sdram_dqOut[8]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_8_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_9_I = soc_io_sdram_dqOut[9]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_9_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_10_I = soc_io_sdram_dqOut[10]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_10_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_11_I = soc_io_sdram_dqOut[11]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_11_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_12_I = soc_io_sdram_dqOut[12]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_12_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_13_I = soc_io_sdram_dqOut[13]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_13_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_14_I = soc_io_sdram_dqOut[14]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_14_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign soc_io_sdram_dqIn_dq_buf_15_I = soc_io_sdram_dqOut[15]; // @[src/main/scala/rv32i/MpySoc.scala 323:73]
  assign soc_io_sdram_dqIn_dq_buf_15_T = ~soc_io_sdram_dqOe; // @[src/main/scala/rv32i/MpySoc.scala 306:16]
  assign mclk_USRMCLKI = soc_io_flash_sck; // @[src/main/scala/rv32i/MpySoc.scala 327:21]
  assign mclk_USRMCLKTS = 1'h0; // @[src/main/scala/rv32i/MpySoc.scala 328:21]
  always @(posedge clk_i) begin
    if (~porDone) begin // @[src/main/scala/rv32i/MpySoc.scala 280:54]
      porCount <= _porCount_T_1; // @[src/main/scala/rv32i/MpySoc.scala 280:65]
    end
  end
  always @(posedge pll_clkpix) begin
    pixRst_REG <= ~pll_locked | _T; // @[src/main/scala/rv32i/MpySoc.scala 289:91]
    pixRst <= pixRst_REG; // @[src/main/scala/rv32i/MpySoc.scala 289:67]
    ser_io_pixToggle_t <= ~ser_io_pixToggle_t; // @[src/main/scala/rv32i/MpySoc.scala 294:98]
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_REG_INIT
  _RAND_0 = {1{`RANDOM}};
  porCount = _RAND_0[3:0];
  _RAND_1 = {1{`RANDOM}};
  pixRst_REG = _RAND_1[0:0];
  _RAND_2 = {1{`RANDOM}};
  pixRst = _RAND_2[0:0];
  _RAND_3 = {1{`RANDOM}};
  ser_io_pixToggle_t = _RAND_3[0:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule

module FbRam(input wclk, input we, input [12:0] waddr, input [31:0] wdata,
             input rclk, input [12:0] raddr, output reg [31:0] rdata);
  reg [31:0] mem [0:7199];
  always @(posedge wclk) if (we && waddr < 7200) mem[waddr] <= wdata;
  always @(posedge rclk) rdata <= mem[raddr];
endmodule
module HdmiPll(input clkin, output clk5x, output clkpix, output locked);
(* FREQUENCY_PIN_CLKI="25" *)
(* FREQUENCY_PIN_CLKOP="370" *)
(* FREQUENCY_PIN_CLKOS="74" *)
(* ICP_CURRENT="12" *) (* LPF_RESISTOR="8" *) (* MFG_ENABLE_FILTEROPAMP="1" *) (* MFG_GMCREF_SEL="2" *)
EHXPLLL #(
  .PLLRST_ENA("DISABLED"), .INTFB_WAKE("DISABLED"), .STDBY_ENABLE("DISABLED"), .DPHASE_SOURCE("DISABLED"),
  .OUTDIVIDER_MUXA("DIVA"), .OUTDIVIDER_MUXB("DIVB"), .OUTDIVIDER_MUXC("DIVC"), .OUTDIVIDER_MUXD("DIVD"),
  .CLKI_DIV(5), .CLKOP_ENABLE("ENABLED"), .CLKOP_DIV(2), .CLKOP_CPHASE(1), .CLKOP_FPHASE(0),
  .CLKOS_ENABLE("ENABLED"), .CLKOS_DIV(10), .CLKOS_CPHASE(1), .CLKOS_FPHASE(0),
  .FEEDBK_PATH("CLKOP"), .CLKFB_DIV(74)
) pll_i (
  .RST(1'b0), .STDBY(1'b0), .CLKI(clkin), .CLKOP(clk5x), .CLKOS(clkpix), .CLKFB(clk5x), .CLKINTFB(),
  .PHASESEL0(1'b0), .PHASESEL1(1'b0), .PHASEDIR(1'b1), .PHASESTEP(1'b1), .PHASELOADREG(1'b1),
  .PLLWAKESYNC(1'b0), .ENCLKOP(1'b0), .LOCK(locked)
);
endmodule
