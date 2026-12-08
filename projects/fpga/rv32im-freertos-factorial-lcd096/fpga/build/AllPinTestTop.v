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
module PinTest(
  input        clock,
  input        reset,
  output       io_pins_0, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_1, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_2, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_3, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_4, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_5, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_6, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_7, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_8, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_9, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_10, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_11, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_12, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_13, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_14, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_15, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_16, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_17, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_18, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_19, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_20, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_21, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_22, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_23, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_24, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_25, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_26, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_27, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_28, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_29, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_30, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_31, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_32, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_33, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_34, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_35, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_36, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_37, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_38, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_39, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_40, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_41, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_42, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_43, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_44, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_45, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_46, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_47, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_48, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_49, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_50, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_51, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_52, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_53, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_54, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_55, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_56, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_57, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_58, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_59, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_60, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_61, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_62, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_63, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_64, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_65, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_66, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_67, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_68, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_69, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_70, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_71, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_72, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_73, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_74, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_75, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_76, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_77, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_78, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_79, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_80, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_81, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_82, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_83, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_84, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_85, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_86, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_87, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_88, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_89, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_90, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_91, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_92, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_93, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_94, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_95, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_pins_96, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output [2:0] io_led, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  output       io_uartTx, // @[src/main/scala/rv32i/PinTest.scala 46:14]
  input        io_uartRx // @[src/main/scala/rv32i/PinTest.scala 46:14]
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
  reg [31:0] _RAND_61;
  reg [31:0] _RAND_62;
  reg [31:0] _RAND_63;
  reg [31:0] _RAND_64;
  reg [31:0] _RAND_65;
  reg [31:0] _RAND_66;
  reg [31:0] _RAND_67;
  reg [31:0] _RAND_68;
  reg [31:0] _RAND_69;
  reg [31:0] _RAND_70;
  reg [31:0] _RAND_71;
  reg [31:0] _RAND_72;
  reg [31:0] _RAND_73;
  reg [31:0] _RAND_74;
  reg [31:0] _RAND_75;
  reg [31:0] _RAND_76;
  reg [31:0] _RAND_77;
  reg [31:0] _RAND_78;
  reg [31:0] _RAND_79;
  reg [31:0] _RAND_80;
  reg [31:0] _RAND_81;
  reg [31:0] _RAND_82;
  reg [31:0] _RAND_83;
  reg [31:0] _RAND_84;
  reg [31:0] _RAND_85;
  reg [31:0] _RAND_86;
  reg [31:0] _RAND_87;
  reg [31:0] _RAND_88;
  reg [31:0] _RAND_89;
  reg [31:0] _RAND_90;
  reg [31:0] _RAND_91;
  reg [31:0] _RAND_92;
  reg [31:0] _RAND_93;
  reg [31:0] _RAND_94;
  reg [31:0] _RAND_95;
  reg [31:0] _RAND_96;
  reg [31:0] _RAND_97;
  reg [31:0] _RAND_98;
  reg [31:0] _RAND_99;
  reg [31:0] _RAND_100;
  reg [31:0] _RAND_101;
  reg [31:0] _RAND_102;
  reg [31:0] _RAND_103;
  reg [31:0] _RAND_104;
  reg [31:0] _RAND_105;
  reg [31:0] _RAND_106;
`endif // RANDOMIZE_REG_INIT
  wire  tx_clock; // @[src/main/scala/rv32i/PinTest.scala 69:18]
  wire  tx_reset; // @[src/main/scala/rv32i/PinTest.scala 69:18]
  wire  tx_io_valid; // @[src/main/scala/rv32i/PinTest.scala 69:18]
  wire [7:0] tx_io_data; // @[src/main/scala/rv32i/PinTest.scala 69:18]
  wire  tx_io_ready; // @[src/main/scala/rv32i/PinTest.scala 69:18]
  wire  tx_io_tx; // @[src/main/scala/rv32i/PinTest.scala 69:18]
  wire  rx_clock; // @[src/main/scala/rv32i/PinTest.scala 70:18]
  wire  rx_reset; // @[src/main/scala/rv32i/PinTest.scala 70:18]
  wire  rx_io_rx; // @[src/main/scala/rv32i/PinTest.scala 70:18]
  wire  rx_io_valid; // @[src/main/scala/rv32i/PinTest.scala 70:18]
  wire [7:0] rx_io_data; // @[src/main/scala/rv32i/PinTest.scala 70:18]
  wire  rx_io_take; // @[src/main/scala/rv32i/PinTest.scala 70:18]
  reg [12:0] ptr; // @[src/main/scala/rv32i/PinTest.scala 74:25]
  reg  printing; // @[src/main/scala/rv32i/PinTest.scala 75:25]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo = ptr[0] ? 8'ha : 8'hd; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_1 = ptr[0] ? 8'h43 : 8'h69; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_3 = ptr[0] ? 8'h53 : 8'h45; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_4 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_3 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_1; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_4 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_2 = ptr[0] ? 8'h67 : 8'h75; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_7 = ptr[0] ? 8'h72 : 8'h61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_1 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_7 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_2; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_2 = ptr[0] ? 8'h50 : 8'h2d; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_4 = ptr[0] ? 8'h6f : 8'h72; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_5 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_4 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_2; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_6 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_5 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_1; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_6 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_3 = ptr[0] ? 8'h68 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_11 = ptr[0] ? 8'h61 : 8'h65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_3 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_11 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_4 = ptr[0] ? 8'h65 : 8'h64; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_10 = ptr[0] ? 8'h20 : 8'h72; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_11 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_10 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_1 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_11 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_5 = ptr[0] ? 8'h65 : 8'h74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_14 = ptr[0] ? 8'h74 : 8'h73; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_2 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_14 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3 = ptr[0] ? 8'h20 : 8'h3a; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_5 = ptr[0] ? 8'h68 : 8'h74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_6 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_5 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_7 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_6 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_2; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_8 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_7 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_1; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_8 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_4 = ptr[0] ? 8'h20 : 8'h65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_16 = ptr[0] ? 8'h37 : 8'h39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_6 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_16 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 = ptr[0] ? 8'h73 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_19 = ptr[0] ? 8'h67 : 8'h69; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_20 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_19 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_7; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_4 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_20 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_6; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_8 = ptr[0] ? 8'h61 : 8'h6e; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_23 = ptr[0] ? 8'h20 : 8'h6c; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_5 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_23 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_6 = ptr[0] ? 8'h69 : 8'h70; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_13 = ptr[0] ? 8'h73 : 8'h6e; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_14 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_13 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_6; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_15 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_14 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_1 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_15 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 = ptr[0] ? 8'h6f : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_27 = ptr[0] ? 8'h20 : 8'h66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_27 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_8 = ptr[0] ? 8'h32 : 8'h50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19 = ptr[0] ? 8'h20 : 8'h2c; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_20 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_2 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 = ptr[0] ? 8'h33 : 8'h50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_3 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_9; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_4 = ptr[0] ? 8'h34 : 8'h50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_7 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19 : ch_lo_lo_lo_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_8 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_7 : ch_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_9 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_8 : ch_lo_lo_lo_lo_lo_lo_lo_lo_2; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_10 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_9 : ch_lo_lo_lo_lo_lo_lo_lo_lo_1; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo = ptr[5] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_10 : ch_lo_lo_lo_lo_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_5 = ptr[0] ? 8'h35 : 8'h50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_10 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_11 = ptr[0] ? 8'h36 : 8'h50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_33 = ptr[0] ? 8'h28 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_34 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_33 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_10 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_34 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_10; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_12 = ptr[0] ? 8'h6f : 8'h6e; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_37 = ptr[0] ? 8'h20 : 8'h74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_11 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_37 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_12; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_12 = ptr[0] ? 8'h38 : 8'h52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_30 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_12; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_31 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_30 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_5 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_31 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_10
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_13 = ptr[0] ? 8'h6c : 8'h66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_41 = ptr[0] ? 8'h73 : 8'h61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_13 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_41 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_13; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_14 = ptr[0] ? 8'h20 : 8'h68; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_35 = ptr[0] ? 8'h68 : 8'h63; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_36 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_35 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_14; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_6 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_36 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_13
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_15 = ptr[0] ? 8'h70 : 8'h69; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_7 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_15; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_8 = ptr[0] ? 8'h6c : 8'h65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_16 = ptr[0] ? 8'h63 : 8'h65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_17 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_16 : ch_lo_lo_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_18 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_17 : ch_lo_lo_lo_lo_lo_lo_lo_lo_7; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_19 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_18 : ch_lo_lo_lo_lo_lo_lo_lo_lo_6; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_1 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_19 : ch_lo_lo_lo_lo_lo_lo_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_14 = ptr[0] ? 8'h29 : 8'h74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_46 = ptr[0] ? 8'hd : 8'h2e; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_16 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_46 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_14; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_17 = ptr[0] ? 8'h42 : 8'ha; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_44 = ptr[0] ? 8'h61 : 8'h6f; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_45 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_44 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_17; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_9 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_45 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_16
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_18 = ptr[0] ? 8'h64 : 8'h72; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_10 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_18; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_24 = ptr[0] ? 8'h20 : 8'h6e; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_25 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_24 : 8'h65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_26 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_25 : ch_lo_lo_lo_lo_lo_lo_lo_lo_10; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_2 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_26 : ch_lo_lo_lo_lo_lo_lo_lo_lo_9; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_52 = ptr[0] ? 8'h69 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_12 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_52 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_30 = ptr[0] ? 8'h75 : 8'h4d; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_31 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_30 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_3 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_31 : ch_lo_lo_lo_lo_lo_lo_lo_lo_12; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_14 = ptr[0] ? 8'h65 : 8'h73; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_34 = ptr[0] ? 8'h4c : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_4 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_34 : ch_lo_lo_lo_lo_lo_lo_lo_lo_14; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_5 = ptr[0] ? 8'h62 : 8'h61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_7 = ptr[0] ? 8'h73 : 8'h27; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_8 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_7 : ch_lo_lo_lo_lo_lo_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_9 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_8 : ch_lo_lo_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_10 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_9 : ch_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_11 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_10 : ch_lo_lo_lo_lo_lo_lo_lo_2; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_12 = ptr[5] ? _ch_lo_lo_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_lo_lo_1; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo = ptr[6] ? _ch_lo_lo_lo_lo_lo_lo_T_12 : ch_lo_lo_lo_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_6 = ptr[0] ? 8'h70 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29 = ptr[0] ? 8'h6e : 8'h69; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_15 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_6; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_16 = ptr[0] ? 8'h6d : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_53 = ptr[0] ? 8'h70 : 8'h61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_54 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_53 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_16; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_20 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_54 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_15; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_57 = ptr[0] ? 8'h44 : 8'h48; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_21 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_57 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_22 = ptr[0] ? 8'h49 : 8'h4d; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_60 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_22; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_61 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_60 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_21; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_15 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_61 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_18 = ptr[0] ? 8'h63 : 8'h6f; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_61 = ptr[0] ? 8'h65 : 8'h6b; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_23 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_61 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_18; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_65 = ptr[0] ? 8'h74 : 8'h61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_66 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_65 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_16 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_66 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_23; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_25 = ptr[0] ? 8'h74 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_69 = ptr[0] ? 8'h65 : 8'h68; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_17 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_69 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_25; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_41 = ptr[0] ? 8'h70 : 8'h6f; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_42 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_41 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_25; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_43 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_42 : ch_lo_lo_lo_lo_lo_lo_lo_lo_17; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_44 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_43 : ch_lo_lo_lo_lo_lo_lo_lo_lo_16; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_6 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_44 : ch_lo_lo_lo_lo_lo_lo_lo_lo_15; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_19 = ptr[0] ? 8'h2e : 8'h29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66 = ptr[0] ? 8'h50 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_26 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_27 = ptr[0] ? 8'h2c : 8'h32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_75 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_27; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_19 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_75 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_26; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_28 = ptr[0] ? 8'h2c : 8'h33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_20 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_28; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_21 = ptr[0] ? 8'h2c : 8'h35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_50 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_21; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_51 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_50 : ch_lo_lo_lo_lo_lo_lo_lo_lo_20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_7 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_51 : ch_lo_lo_lo_lo_lo_lo_lo_lo_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_29 = ptr[0] ? 8'h3a : 8'h36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_82 = ptr[0] ? 8'h63 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_22 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_82 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_23 = ptr[0] ? 8'h6c : 8'h6f; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_55 = ptr[0] ? 8'h6d : 8'h75; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_56 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_55 : ch_lo_lo_lo_lo_lo_lo_lo_lo_23; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_8 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_56 : ch_lo_lo_lo_lo_lo_lo_lo_lo_22; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_59 = ptr[0] ? 8'h72 : 8'h66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_9 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_59 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_10 = ptr[0] ? 8'h6d : 8'h6f; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_20 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_25 : ch_lo_lo_lo_lo_lo_lo_lo_10; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_21 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_20 : ch_lo_lo_lo_lo_lo_lo_lo_9; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_22 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_21 : ch_lo_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_23 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_22 : ch_lo_lo_lo_lo_lo_lo_lo_7; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_1 = ptr[5] ? _ch_lo_lo_lo_lo_lo_lo_T_23 : ch_lo_lo_lo_lo_lo_lo_lo_6; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_72 = ptr[0] ? 8'h6c : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_30 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_72 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_69; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_31 = ptr[0] ? 8'h66 : 8'h65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_88 = ptr[0] ? 8'h2c : 8'h74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_89 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_88 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_25 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_89 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_32 = ptr[0] ? 8'h72 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_92 = ptr[0] ? 8'h77 : 8'h6f; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_26 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_92 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_27 = ptr[0] ? 8'h41 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_65 = ptr[0] ? 8'h3d : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_66 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_65 : ch_lo_lo_lo_lo_lo_lo_lo_lo_27; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_67 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_66 : ch_lo_lo_lo_lo_lo_lo_lo_lo_26; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_11 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_67 : ch_lo_lo_lo_lo_lo_lo_lo_lo_25; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_72 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_4 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_12 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_72 : ch_lo_lo_lo_lo_lo_lo_lo_lo_17; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_30 = ptr[0] ? 8'h20 : 8'h77; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_13 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_5 : ch_lo_lo_lo_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_30 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_6 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_31 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_30 : ch_lo_lo_lo_lo_lo_lo_lo_13; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_32 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_31 : ch_lo_lo_lo_lo_lo_lo_lo_12; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_2 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_32 : ch_lo_lo_lo_lo_lo_lo_lo_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_101 = ptr[0] ? 8'h61 : 8'h6d; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_31 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_101 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_32 = ptr[0] ? 8'h20 : 8'h70; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_80 = ptr[0] ? 8'h69 : 8'h6c; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_81 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_80 : ch_lo_lo_lo_lo_lo_lo_lo_lo_32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_15 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_81 : ch_lo_lo_lo_lo_lo_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_84 = ptr[0] ? 8'h20 : 8'h73; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_16 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_84 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_14; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_17 = ptr[0] ? 8'h69 : 8'h66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_37 = ptr[0] ? 8'h73 : 8'h72; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_38 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_37 : ch_lo_lo_lo_lo_lo_lo_lo_17; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_39 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_38 : ch_lo_lo_lo_lo_lo_lo_lo_16; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_3 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_39 : ch_lo_lo_lo_lo_lo_lo_lo_15; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_34 = ptr[0] ? 8'h2e : 8'h74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_18 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66 : ch_lo_lo_lo_lo_lo_lo_lo_lo_34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_19 = ptr[0] ? 8'h3a : 8'h34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_44 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_32 : ch_lo_lo_lo_lo_lo_lo_lo_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_4 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_44 : ch_lo_lo_lo_lo_lo_lo_lo_18; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_47 = ptr[0] ? 8'h66 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_5 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_92; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_8 = ptr[0] ? 8'h20 : 8'h6d; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_9 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_8 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_10 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : ch_lo_lo_lo_lo_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_11 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_10 : ch_lo_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_12 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_13 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_12 : ch_lo_lo_lo_lo_lo_lo_2; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_14 = ptr[6] ? _ch_lo_lo_lo_lo_lo_T_13 : ch_lo_lo_lo_lo_lo_lo_1; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo = ptr[7] ? _ch_lo_lo_lo_lo_lo_T_14 : ch_lo_lo_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_21 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_4 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_22 = ptr[0] ? 8'h6f : 8'h74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_80 = ptr[0] ? 8'h2c : 8'h70; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_81 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_80 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_22; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_35 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_81 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_21; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_36 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_31 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_72; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_109 = ptr[0] ? 8'h72 : 8'h6f; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_110 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_109 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_111 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_110 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_35 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_111 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_38 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_19 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_39 = ptr[0] ? 8'h74 : 8'h68; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_116 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_82 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_36 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_116 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_38 = ptr[0] ? 8'h2e : 8'h6e; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_96 = ptr[0] ? 8'h48 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_97 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_96 : ch_lo_lo_lo_lo_lo_lo_lo_lo_38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_98 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_97 : _ch_lo_lo_lo_lo_lo_lo_lo_T_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_99 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_98 : ch_lo_lo_lo_lo_lo_lo_lo_lo_36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_21 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_99 : ch_lo_lo_lo_lo_lo_lo_lo_lo_35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_25 = ptr[0] ? 8'h47 : 8'h49; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_93 = ptr[0] ? 8'h20 : 8'h48; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_93 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_25; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_42 = ptr[0] ? 8'h20 : 8'h3d; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_124 = ptr[0] ? 8'h2e : 8'h33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_125 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_124 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_39 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_125 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 = ptr[0] ? 8'h20 : 8'h33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_128 = ptr[0] ? 8'h2c : 8'h56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_40 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_128 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_104 = ptr[0] ? 8'h57 : 8'h4f; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_105 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_104 : _ch_lo_lo_lo_lo_lo_lo_lo_T_34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_106 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_105 : ch_lo_lo_lo_lo_lo_lo_lo_lo_40; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_22 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_106 : ch_lo_lo_lo_lo_lo_lo_lo_lo_39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_132 = ptr[0] ? 8'h30 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_42 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_132 : _ch_lo_lo_lo_lo_lo_lo_lo_T_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_43 = ptr[0] ? 8'h56 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_111 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_46 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_23 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_111 : ch_lo_lo_lo_lo_lo_lo_lo_lo_42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_44 = ptr[0] ? 8'h4b : 8'ha; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_114 = ptr[0] ? 8'h79 : 8'h65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_24 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_114 : ch_lo_lo_lo_lo_lo_lo_lo_lo_44; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_25 = ptr[0] ? 8'h3a : 8'h73; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_56 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_3 : ch_lo_lo_lo_lo_lo_lo_lo_25; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_57 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_56 : ch_lo_lo_lo_lo_lo_lo_lo_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_58 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_57 : ch_lo_lo_lo_lo_lo_lo_lo_23; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_59 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_58 : ch_lo_lo_lo_lo_lo_lo_lo_22; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_7 = ptr[5] ? _ch_lo_lo_lo_lo_lo_lo_T_59 : ch_lo_lo_lo_lo_lo_lo_lo_21; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_99 = ptr[0] ? 8'h61 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_45 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_99 :
    _ch_lo_lo_lo_lo_lo_lo_lo_T_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_139 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_96 : 8'h6c; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_45 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_139 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_45; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_47 = ptr[0] ? 8'h20 : 8'h7c; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_120 = ptr[0] ? 8'h20 : 8'h30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_121 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_120 : ch_lo_lo_lo_lo_lo_lo_lo_lo_47; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_122 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_121 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_26 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_122 : ch_lo_lo_lo_lo_lo_lo_lo_lo_45; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_146 = ptr[0] ? 8'h6c : 8'h61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_48 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_146 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_126 = ptr[0] ? 8'h4f : 8'h4c; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_127 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_126 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_23; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_27 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_127 : ch_lo_lo_lo_lo_lo_lo_lo_lo_48; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_50 = ptr[0] ? 8'h20 : 8'h57; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_28 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_47 : ch_lo_lo_lo_lo_lo_lo_lo_lo_50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_29 = ptr[0] ? 8'h70 : 8'h73; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_65 = ptr[0] ? 8'h63 : 8'h61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_66 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_65 : ch_lo_lo_lo_lo_lo_lo_lo_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_67 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_66 : ch_lo_lo_lo_lo_lo_lo_lo_28; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_68 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_67 : ch_lo_lo_lo_lo_lo_lo_lo_27; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_8 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_68 : ch_lo_lo_lo_lo_lo_lo_lo_26; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_51 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_42 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_52 = ptr[0] ? 8'h6e : 8'h6f; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_136 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_4 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_30 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_136 : ch_lo_lo_lo_lo_lo_lo_lo_lo_51; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_31 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_24 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_6; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_32 = ptr[0] ? 8'h49 : 8'h48; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_73 = ptr[0] ? 8'h48 : 8'h47; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_74 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_73 : ch_lo_lo_lo_lo_lo_lo_lo_32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_75 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_9 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_75 : ch_lo_lo_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_33 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_37 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_99; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_34 = ptr[0] ? 8'h20 : 8'h61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_79 = ptr[0] ? 8'h69 : 8'h74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_80 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_79 : ch_lo_lo_lo_lo_lo_lo_lo_34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_10 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_80 : ch_lo_lo_lo_lo_lo_lo_lo_33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_35 = ptr[0] ? 8'h65 : 8'h6d; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_11 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19 : ch_lo_lo_lo_lo_lo_lo_lo_35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_12 = ptr[0] ? 8'h20 : 8'h31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_23 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_84 : ch_lo_lo_lo_lo_lo_lo_12; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_24 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_23 : ch_lo_lo_lo_lo_lo_lo_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_25 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_24 : ch_lo_lo_lo_lo_lo_lo_10; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_26 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_25 : ch_lo_lo_lo_lo_lo_lo_9; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_27 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_26 : ch_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_1 = ptr[6] ? _ch_lo_lo_lo_lo_lo_T_27 : ch_lo_lo_lo_lo_lo_lo_7; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_50 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_35 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_51 = ptr[0] ? 8'h7c : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_158 = ptr[0] ? 8'h6e : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_159 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_158 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_51; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_55 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_159 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_52 = ptr[0] ? 8'h2f : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_56 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_6 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_151 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_158 : _ch_lo_lo_lo_lo_lo_lo_lo_T_65
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_152 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_151 : ch_lo_lo_lo_lo_lo_lo_lo_lo_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_36 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_152 : ch_lo_lo_lo_lo_lo_lo_lo_lo_55; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_53 = ptr[0] ? 8'h78 : 8'h65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_58 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_37 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_53; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_59 = ptr[0] ? 8'h20 : 8'h2f; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_156 = ptr[0] ? 8'h72 : 8'h70; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_157 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_156 : ch_lo_lo_lo_lo_lo_lo_lo_lo_59; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_37 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_157 : ch_lo_lo_lo_lo_lo_lo_lo_lo_58; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_60 = ptr[0] ? 8'h76 : 8'h65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_160 = ptr[0] ? 8'h6f : 8'h69; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_38 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_160 : ch_lo_lo_lo_lo_lo_lo_lo_lo_60; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_39 = ptr[0] ? 8'h73 : 8'h75; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_91 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_6 : ch_lo_lo_lo_lo_lo_lo_lo_39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_92 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_91 : ch_lo_lo_lo_lo_lo_lo_lo_38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_93 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_92 : ch_lo_lo_lo_lo_lo_lo_lo_37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_13 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_93 : ch_lo_lo_lo_lo_lo_lo_lo_36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_61 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_165 = ptr[0] ? 8'h64 : 8'h6c; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_166 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_165 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_69
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_40 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_166 : ch_lo_lo_lo_lo_lo_lo_lo_lo_61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_169 = ptr[0] ? 8'h3f : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_41 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_169 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_51; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_99 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_3 : _ch_lo_lo_lo_lo_lo_lo_lo_T_65
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_100 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_99 : ch_lo_lo_lo_lo_lo_lo_lo_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_14 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_100 : ch_lo_lo_lo_lo_lo_lo_lo_40; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_173 = ptr[0] ? 8'hd : 8'h70; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_43 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_173 : ch_lo_lo_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_44 = ptr[0] ? 8'h0 : 8'ha; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_105 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_6 : ch_lo_lo_lo_lo_lo_lo_lo_44; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_15 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_105 : ch_lo_lo_lo_lo_lo_lo_lo_43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_108 = ptr[0] ? 8'h31 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_16 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_108 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_36 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_16; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_37 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_36 : ch_lo_lo_lo_lo_lo_lo_15; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_38 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_37 : ch_lo_lo_lo_lo_lo_lo_14; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_2 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_38 : ch_lo_lo_lo_lo_lo_lo_13; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_65 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_16; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_66 = ptr[0] ? 8'h32 : 8'h46; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_180 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_46 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_180 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_115 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_116 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_115 : _ch_lo_lo_lo_lo_lo_lo_T_74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_18 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_lo_lo_46; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_68 = ptr[0] ? 8'h20 : 8'h32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_187 = ptr[0] ? 8'h6f : 8'h63; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_49 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_187 : ch_lo_lo_lo_lo_lo_lo_lo_lo_68; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_50 = ptr[0] ? 8'h75 : 8'h6c; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_120 = ptr[0] ? 8'h6e : 8'h6d; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_121 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_120 : ch_lo_lo_lo_lo_lo_lo_lo_50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_19 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_121 : ch_lo_lo_lo_lo_lo_lo_lo_49; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_20 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : _ch_lo_lo_lo_lo_lo_lo_T_108; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_46 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : ch_lo_lo_lo_lo_lo_lo_20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_47 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_46 : ch_lo_lo_lo_lo_lo_lo_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_3 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_47 : ch_lo_lo_lo_lo_lo_lo_18; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_53 = ptr[0] ? 8'h65 : 8'h6c; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_129 = ptr[0] ? 8'h74 : 8'h66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_130 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_129 : ch_lo_lo_lo_lo_lo_lo_lo_53; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_22 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_130 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_21; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_23 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_4 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_52 = ptr[0] ? 8'hd : 8'h41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_53 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_52 : ch_lo_lo_lo_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_54 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_53 : ch_lo_lo_lo_lo_lo_lo_23; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_4 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_54 : ch_lo_lo_lo_lo_lo_lo_22; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_58 = ptr[0] ? 8'h32 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_59 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_58 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_5 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_59 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_11 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_65 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_12 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_13 = ptr[4] ? _ch_lo_lo_lo_lo_T_12 : ch_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_14 = ptr[5] ? _ch_lo_lo_lo_lo_T_13 : ch_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_15 = ptr[6] ? _ch_lo_lo_lo_lo_T_14 : ch_lo_lo_lo_lo_lo_2; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_16 = ptr[7] ? _ch_lo_lo_lo_lo_T_15 : ch_lo_lo_lo_lo_lo_1; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo = ptr[8] ? _ch_lo_lo_lo_lo_T_16 : ch_lo_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_8 = ptr[0] ? 8'h31 : 8'h44; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_28 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_56 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_28; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_188 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_49 : _ch_lo_lo_lo_lo_lo_lo_T_115; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_70 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_188 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_193 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : _ch_lo_lo_lo_lo_lo_T_58; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_71 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_193 : _ch_lo_lo_lo_lo_lo_lo_T_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_203 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_21 : _ch_lo_lo_lo_lo_lo_T_9; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_204 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_203 : ch_lo_lo_lo_lo_lo_lo_lo_lo_71; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_56 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_204 : ch_lo_lo_lo_lo_lo_lo_lo_lo_70; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_74 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_23 : _ch_lo_lo_lo_lo_lo_lo_T_130; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_211 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_105 : _ch_lo_lo_lo_lo_lo_T_53; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_57 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_211 : ch_lo_lo_lo_lo_lo_lo_lo_lo_74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_209 = ptr[0] ? 8'h33 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_77 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_209 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_58 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_lo_77; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_60 = ptr[0] ? 8'h31 : 8'h43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_147 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_60; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_148 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_147 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_149 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_148 : ch_lo_lo_lo_lo_lo_lo_lo_58; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_150 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_149 : ch_lo_lo_lo_lo_lo_lo_lo_57; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_28 = ptr[5] ? _ch_lo_lo_lo_lo_lo_lo_T_150 : ch_lo_lo_lo_lo_lo_lo_lo_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_61 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_19 : _ch_lo_lo_lo_lo_lo_lo_T_116; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_83 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_209; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_62 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : ch_lo_lo_lo_lo_lo_lo_lo_lo_83; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_159 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_22 : ch_lo_lo_lo_lo_lo_lo_lo_62; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_29 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_159 : ch_lo_lo_lo_lo_lo_lo_lo_61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_164 = ptr[0] ? 8'h34 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_165 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_164 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_166 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_165 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_30 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_166 : _ch_lo_lo_lo_lo_lo_T_54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_70 = ptr[0] ? 8'h31 : 8'h42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_32 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_70; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_73 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_74 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_73 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_75 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_76 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_75 : ch_lo_lo_lo_lo_lo_lo_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_8 = ptr[6] ? _ch_lo_lo_lo_lo_lo_T_76 : ch_lo_lo_lo_lo_lo_lo_28; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_256 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : _ch_lo_lo_lo_lo_lo_lo_T_164; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_257 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_256 : _ch_lo_lo_lo_lo_lo_lo_T_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_71 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_257 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_188; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_184 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_74 : _ch_lo_lo_lo_lo_lo_lo_lo_T_203; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_34 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_184 : ch_lo_lo_lo_lo_lo_lo_lo_71; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_274 = ptr[0] ? 8'h35 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_76 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_274 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_191 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_76; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_35 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_191 : _ch_lo_lo_lo_lo_lo_lo_lo_T_211; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_79 = ptr[0] ? 8'h33 : 8'h42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_196 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_79; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_36 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_196 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_86 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_lo_36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_87 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_86 : ch_lo_lo_lo_lo_lo_lo_35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_9 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_87 : ch_lo_lo_lo_lo_lo_lo_34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_102 = ptr[0] ? 8'h37 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_82 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : ch_lo_lo_lo_lo_lo_lo_lo_lo_102; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_207 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : ch_lo_lo_lo_lo_lo_lo_lo_82; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_39 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_207 : ch_lo_lo_lo_lo_lo_lo_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_10 = ptr[4] ? ch_lo_lo_lo_lo_lo_4 : ch_lo_lo_lo_lo_lo_lo_39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_220 = ptr[0] ? 8'h36 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_221 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_220 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_43 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_221 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_11 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_lo_43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_90 = ptr[0] ? 8'h34 : 8'h42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_46 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_90; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_12 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_46; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_28 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_188 : ch_lo_lo_lo_lo_lo_12; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_29 = ptr[4] ? _ch_lo_lo_lo_lo_T_28 : ch_lo_lo_lo_lo_lo_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_30 = ptr[5] ? _ch_lo_lo_lo_lo_T_29 : ch_lo_lo_lo_lo_lo_10; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_31 = ptr[6] ? _ch_lo_lo_lo_lo_T_30 : ch_lo_lo_lo_lo_lo_9; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_1 = ptr[7] ? _ch_lo_lo_lo_lo_T_31 : ch_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_78 = ptr[0] ? 8'h39 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_263 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_78; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_105 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_263 : _ch_lo_lo_lo_lo_lo_lo_T_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_91 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_203 : ch_lo_lo_lo_lo_lo_lo_lo_lo_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_49 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_lo_57 : ch_lo_lo_lo_lo_lo_lo_lo_91; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_111 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_102 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_95 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_lo_111; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_97 = ptr[0] ? 8'h35 : 8'h42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_245 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_97; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_246 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_245 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_50 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_246 : ch_lo_lo_lo_lo_lo_lo_lo_95; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_123 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_lo_61 : ch_lo_lo_lo_lo_lo_lo_50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_15 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_123 : ch_lo_lo_lo_lo_lo_lo_49; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_115 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_120 : _ch_lo_lo_lo_lo_lo_lo_T_108; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_335 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_10 : _ch_lo_lo_lo_lo_lo_lo_lo_T_59; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_101 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_335 : ch_lo_lo_lo_lo_lo_lo_lo_lo_115; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_262 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_36 : ch_lo_lo_lo_lo_lo_lo_lo_lo_17; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_54 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_262 : ch_lo_lo_lo_lo_lo_lo_lo_101; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_104 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_32 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_88; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_267 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_27 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_92; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_55 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_267 : ch_lo_lo_lo_lo_lo_lo_lo_104; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_270 = ptr[0] ? 8'h70 : 8'h0; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_56 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_270 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_130 = ptr[1] ? 8'h20 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_131 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_130 : ch_lo_lo_lo_lo_lo_lo_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_132 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_131 : ch_lo_lo_lo_lo_lo_lo_55; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_16 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_132 : ch_lo_lo_lo_lo_lo_lo_54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_119 = ptr[0] ? 8'h20 : 8'h38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_347 = ptr[0] ? 8'h66 : 8'h6f; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_107 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_347 : ch_lo_lo_lo_lo_lo_lo_lo_lo_119; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_275 = ptr[0] ? 8'h3a : 8'h37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_276 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_275 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_78; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_58 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_276 : ch_lo_lo_lo_lo_lo_lo_lo_107; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_109 = ptr[0] ? 8'h42 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_279 = ptr[0] ? 8'h20 : 8'h36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_59 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_279 : ch_lo_lo_lo_lo_lo_lo_lo_109; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_138 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_25 : _ch_lo_lo_lo_lo_lo_lo_lo_T_96; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_139 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_138 : ch_lo_lo_lo_lo_lo_lo_59; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_17 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_139 : ch_lo_lo_lo_lo_lo_lo_58; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_61 = ptr[1] ? 8'h20 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_93; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_144 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_82 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_18 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_144 : ch_lo_lo_lo_lo_lo_lo_61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_40 = ptr[1] ? 8'h31 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_41 = ptr[2] ? _ch_lo_lo_lo_lo_T_40 : _ch_lo_lo_lo_lo_lo_lo_lo_T_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_42 = ptr[3] ? _ch_lo_lo_lo_lo_T_41 : ch_lo_lo_lo_lo_lo_18; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_43 = ptr[4] ? _ch_lo_lo_lo_lo_T_42 : ch_lo_lo_lo_lo_lo_17; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_44 = ptr[5] ? _ch_lo_lo_lo_lo_T_43 : ch_lo_lo_lo_lo_lo_16; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_2 = ptr[6] ? _ch_lo_lo_lo_lo_T_44 : ch_lo_lo_lo_lo_lo_15; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_120 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_4 : _ch_lo_lo_lo_lo_lo_lo_T_47; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_355 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_5 : _ch_lo_lo_lo_lo_lo_T_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_111 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_355 : ch_lo_lo_lo_lo_lo_lo_lo_lo_120; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_112 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_53 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_291 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19 : _ch_lo_lo_lo_lo_lo_lo_T_129; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_292 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_291 : ch_lo_lo_lo_lo_lo_lo_lo_112; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_64 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_292 : ch_lo_lo_lo_lo_lo_lo_lo_111; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_114 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_30 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_297 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_44 : _ch_lo_lo_lo_lo_lo_T_52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_65 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_297 : ch_lo_lo_lo_lo_lo_lo_lo_114; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_155 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_78; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_156 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_155 : ch_lo_lo_lo_lo_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_157 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_156 : ch_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_21 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_157 : ch_lo_lo_lo_lo_lo_lo_64; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_117 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_16 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_27; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_305 = ptr[0] ? 8'h37 : 8'h42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_306 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_305 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_68 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_306 : ch_lo_lo_lo_lo_lo_lo_lo_117; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_69 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_32 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_163 = ptr[1] ? 8'h20 : _ch_lo_lo_lo_lo_lo_lo_T_73; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_164 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_163 : ch_lo_lo_lo_lo_lo_lo_69; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_22 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_164 : ch_lo_lo_lo_lo_lo_lo_68; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_71 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_68 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_169 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_50 : _ch_lo_lo_lo_lo_lo_lo_lo_T_187; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_23 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_169 : ch_lo_lo_lo_lo_lo_lo_71; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_24 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_108 : _ch_lo_lo_lo_lo_lo_lo_T_120; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_52 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_59 : ch_lo_lo_lo_lo_lo_lo_lo_lo_68; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_53 = ptr[2] ? _ch_lo_lo_lo_lo_T_52 : ch_lo_lo_lo_lo_lo_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_54 = ptr[3] ? _ch_lo_lo_lo_lo_T_53 : ch_lo_lo_lo_lo_lo_23; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_55 = ptr[4] ? _ch_lo_lo_lo_lo_T_54 : ch_lo_lo_lo_lo_lo_22; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_3 = ptr[5] ? _ch_lo_lo_lo_lo_T_55 : ch_lo_lo_lo_lo_lo_21; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_74 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_30 : _ch_lo_lo_lo_lo_lo_lo_T_20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_180 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_26 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_89; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_26 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_180 : ch_lo_lo_lo_lo_lo_lo_74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_77 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo : ch_lo_lo_lo_lo_lo_lo_lo_lo_27; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_185 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29 : _ch_lo_lo_lo_lo_lo_lo_T_270; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_27 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_185 : ch_lo_lo_lo_lo_lo_lo_77; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_62 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_78 : _ch_lo_lo_lo_lo_lo_lo_lo_T_347; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_63 = ptr[2] ? _ch_lo_lo_lo_lo_T_62 : ch_lo_lo_lo_lo_lo_lo_lo_lo_115; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_64 = ptr[3] ? _ch_lo_lo_lo_lo_T_63 : ch_lo_lo_lo_lo_lo_27; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_4 = ptr[4] ? _ch_lo_lo_lo_lo_T_64 : ch_lo_lo_lo_lo_lo_26; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_80 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_109 : _ch_lo_lo_lo_lo_lo_lo_T_275; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_194 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_96 : ch_lo_lo_lo_lo_lo_lo_lo_lo_119; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_30 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_194 : ch_lo_lo_lo_lo_lo_lo_80; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_70 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_8 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_71 = ptr[2] ? _ch_lo_lo_lo_lo_T_70 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_5 = ptr[3] ? _ch_lo_lo_lo_lo_T_71 : ch_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_33 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_23 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_82; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_76 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_24 : _ch_lo_lo_lo_lo_lo_lo_lo_T_55; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_6 = ptr[2] ? _ch_lo_lo_lo_lo_T_76 : ch_lo_lo_lo_lo_lo_33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_35 = ptr[0] ? 8'h33 : 8'h31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_7 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : ch_lo_lo_lo_lo_lo_35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_12 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : ch_lo_lo_lo_lo_7; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_13 = ptr[3] ? _ch_lo_lo_lo_T_12 : ch_lo_lo_lo_lo_6; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_14 = ptr[4] ? _ch_lo_lo_lo_T_13 : ch_lo_lo_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_15 = ptr[5] ? _ch_lo_lo_lo_T_14 : ch_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_16 = ptr[6] ? _ch_lo_lo_lo_T_15 : ch_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_17 = ptr[7] ? _ch_lo_lo_lo_T_16 : ch_lo_lo_lo_lo_2; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_18 = ptr[8] ? _ch_lo_lo_lo_T_17 : ch_lo_lo_lo_lo_1; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo = ptr[9] ? _ch_lo_lo_lo_T_18 : ch_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_127 = ptr[2] ? _ch_lo_lo_lo_lo_T_40 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_386 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_lo_lo_lo_127; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_126 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_386 : ch_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_40 = ptr[0] ? 8'h31 : 8'h45; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_90 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_40; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_130 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_90; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_127 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_188 : ch_lo_lo_lo_lo_lo_lo_lo_lo_130; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_128 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_20 : _ch_lo_lo_lo_lo_lo_lo_T_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_345 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_203 : ch_lo_lo_lo_lo_lo_lo_lo_128; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_346 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_345 : ch_lo_lo_lo_lo_lo_lo_lo_127; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_84 = ptr[5] ? _ch_lo_lo_lo_lo_lo_lo_T_346 : ch_lo_lo_lo_lo_lo_lo_lo_126; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_331 = ptr[0] ? 8'hd : 8'h42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_137 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_331 : ch_lo_lo_lo_lo_lo_lo_lo_lo_30
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_409 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_105 : ch_lo_lo_lo_lo_lo_lo_lo_lo_137; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_131 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_409 : ch_lo_lo_lo_lo_lo_lo_lo_lo_74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_335 = ptr[0] ? 8'h32 : 8'h31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_139 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_335 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_132 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_lo_139; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_134 = ptr[0] ? 8'h32 : 8'h43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_353 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_134; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_354 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_353 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_355 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_354 : ch_lo_lo_lo_lo_lo_lo_lo_132; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_85 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_355 : ch_lo_lo_lo_lo_lo_lo_lo_131; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_87 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_193; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_214 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_22 : ch_lo_lo_lo_lo_lo_lo_87; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_215 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_214 : ch_lo_lo_lo_lo_lo_lo_lo_61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_216 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_215 : ch_lo_lo_lo_lo_lo_lo_85; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_36 = ptr[6] ? _ch_lo_lo_lo_lo_lo_T_216 : ch_lo_lo_lo_lo_lo_lo_84; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_146 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_137 : ch_lo_lo_lo_lo_lo_lo_23; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_438 = ptr[1] ? ch_lo_lo_lo_lo_lo_35 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_439 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_438 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_141 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_439 : ch_lo_lo_lo_lo_lo_lo_lo_lo_146; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_151 = ptr[0] ? 8'h32 : 8'h42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_143 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_151; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_379 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_143; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_380 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_379 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_90 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_380 : ch_lo_lo_lo_lo_lo_lo_lo_141; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_387 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_83 : _ch_lo_lo_lo_lo_lo_lo_T_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_91 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_387 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_188; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_227 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_184 : ch_lo_lo_lo_lo_lo_lo_91; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_37 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_227 : ch_lo_lo_lo_lo_lo_lo_90; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_470 = ptr[0] ? 8'h34 : 8'h31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_152 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_470 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_403 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_152; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_95 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_403 : _ch_lo_lo_lo_lo_lo_lo_lo_T_409; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_155 = ptr[0] ? 8'h32 : 8'h41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_408 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_155; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_96 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_408 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_236 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_lo_96; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_38 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_236 : ch_lo_lo_lo_lo_lo_lo_95; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_243 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : _ch_lo_lo_lo_lo_lo_lo_lo_T_256; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_39 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_243 : ch_lo_lo_lo_lo_lo_lo_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_92 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_146 : ch_lo_lo_lo_lo_lo_lo_22; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_93 = ptr[4] ? _ch_lo_lo_lo_lo_T_92 : ch_lo_lo_lo_lo_lo_39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_94 = ptr[5] ? _ch_lo_lo_lo_lo_T_93 : ch_lo_lo_lo_lo_lo_38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_95 = ptr[6] ? _ch_lo_lo_lo_lo_T_94 : ch_lo_lo_lo_lo_lo_37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_9 = ptr[7] ? _ch_lo_lo_lo_lo_T_95 : ch_lo_lo_lo_lo_lo_36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_374 = ptr[0] ? 8'h35 : 8'h31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_375 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_374 :
    _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_161 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_375 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_161 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_lo_lo_lo_161; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_108 = ptr[0] ? 8'h33 : 8'h41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_164 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_108; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_162 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_lo_164; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_435 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_188 : ch_lo_lo_lo_lo_lo_lo_lo_162; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_105 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_435 : ch_lo_lo_lo_lo_lo_lo_lo_161; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_165 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_82 : _ch_lo_lo_lo_lo_lo_lo_T_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_106 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_203 : ch_lo_lo_lo_lo_lo_lo_lo_165; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_263 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_lo_131 : ch_lo_lo_lo_lo_lo_lo_106; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_43 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_263 : ch_lo_lo_lo_lo_lo_lo_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_393 = ptr[0] ? 8'h36 : 8'h31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_171 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_393 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_171 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_lo_171; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_173 = ptr[0] ? 8'h34 : 8'h41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_457 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_173; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_458 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_457 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_110 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_458 : ch_lo_lo_lo_lo_lo_lo_lo_171; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_44 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_lo_61 : ch_lo_lo_lo_lo_lo_lo_110; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_114 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_263; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_45 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_22 : ch_lo_lo_lo_lo_lo_lo_114; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_103 = ptr[0] ? 8'h37 : 8'h31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_104 = ptr[1] ? _ch_lo_lo_lo_lo_T_103 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_105 = ptr[2] ? _ch_lo_lo_lo_lo_T_104 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_106 = ptr[3] ? _ch_lo_lo_lo_lo_T_105 : ch_lo_lo_lo_lo_lo_lo_lo_lo_146; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_107 = ptr[4] ? _ch_lo_lo_lo_lo_T_106 : ch_lo_lo_lo_lo_lo_45; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_108 = ptr[5] ? _ch_lo_lo_lo_lo_T_107 : ch_lo_lo_lo_lo_lo_44; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_10 = ptr[6] ? _ch_lo_lo_lo_lo_T_108 : ch_lo_lo_lo_lo_lo_43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_178 = ptr[0] ? 8'h35 : 8'h41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_182 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_178; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_488 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_182; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_120 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_488 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_296 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_115 : _ch_lo_lo_lo_lo_lo_lo_T_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_297 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_296 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_188; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_49 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_297 : ch_lo_lo_lo_lo_lo_lo_120; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_124 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_17 : _ch_lo_lo_lo_lo_lo_lo_lo_T_335; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_304 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_104 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_50 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_304 : ch_lo_lo_lo_lo_lo_lo_124; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_127 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_109 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_92; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_51 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_56 : ch_lo_lo_lo_lo_lo_lo_127; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_52 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_108 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_117 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_107 : ch_lo_lo_lo_lo_lo_52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_118 = ptr[3] ? _ch_lo_lo_lo_lo_T_117 : ch_lo_lo_lo_lo_lo_51; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_119 = ptr[4] ? _ch_lo_lo_lo_lo_T_118 : ch_lo_lo_lo_lo_lo_50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_11 = ptr[5] ? _ch_lo_lo_lo_lo_T_119 : ch_lo_lo_lo_lo_lo_49; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_516 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_279 : ch_lo_lo_lo_lo_lo_lo_lo_lo_27; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_130 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_516 : _ch_lo_lo_lo_lo_lo_lo_T_276; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_320 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_61 : _ch_lo_lo_lo_lo_lo_T_138; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_54 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_320 : ch_lo_lo_lo_lo_lo_lo_130; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_55 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_56 : _ch_lo_lo_lo_lo_lo_T_144; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_127 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_120 : _ch_lo_lo_lo_lo_T_40; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_128 = ptr[3] ? _ch_lo_lo_lo_lo_T_127 : ch_lo_lo_lo_lo_lo_55; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_12 = ptr[4] ? _ch_lo_lo_lo_lo_T_128 : ch_lo_lo_lo_lo_lo_54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_58 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_112 : _ch_lo_lo_lo_lo_lo_lo_lo_T_355; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_135 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_114 : _ch_lo_lo_lo_lo_lo_lo_T_291; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_13 = ptr[3] ? _ch_lo_lo_lo_lo_T_135 : ch_lo_lo_lo_lo_lo_58; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_61 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_44 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_331; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_14 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_31 : ch_lo_lo_lo_lo_lo_61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_63 = ptr[0] ? 8'h39 : 8'h31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_15 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : ch_lo_lo_lo_lo_lo_63; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_30 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_117 : ch_lo_lo_lo_lo_15; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_31 = ptr[3] ? _ch_lo_lo_lo_T_30 : ch_lo_lo_lo_lo_14; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_32 = ptr[4] ? _ch_lo_lo_lo_T_31 : ch_lo_lo_lo_lo_13; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_33 = ptr[5] ? _ch_lo_lo_lo_T_32 : ch_lo_lo_lo_lo_12; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_34 = ptr[6] ? _ch_lo_lo_lo_T_33 : ch_lo_lo_lo_lo_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_35 = ptr[7] ? _ch_lo_lo_lo_T_34 : ch_lo_lo_lo_lo_10; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_1 = ptr[8] ? _ch_lo_lo_lo_T_35 : ch_lo_lo_lo_lo_9; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_202 = ptr[0] ? 8'h37 : 8'h41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_112 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_202 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_182 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_69 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_112; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_566 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_71 : _ch_lo_lo_lo_lo_lo_T_163; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_196 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_566 : ch_lo_lo_lo_lo_lo_lo_lo_lo_182; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_197 = ptr[2] ? ch_lo_lo_lo_lo_lo_24 : _ch_lo_lo_lo_lo_lo_T_169; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_539 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_20 : _ch_lo_lo_lo_lo_T_52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_540 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_539 : ch_lo_lo_lo_lo_lo_lo_lo_197; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_140 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_540 : ch_lo_lo_lo_lo_lo_lo_lo_196; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_546 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo : ch_lo_lo_lo_lo_lo_lo_lo_109
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_547 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_546 : ch_lo_lo_lo_lo_lo_lo_lo_lo_26; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_141 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_547 : ch_lo_lo_lo_lo_lo_lo_lo_lo_25; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_552 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_120 : _ch_lo_lo_lo_lo_lo_T_58; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_142 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_552 : _ch_lo_lo_lo_lo_lo_T_185; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_351 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_27 : _ch_lo_lo_lo_lo_lo_lo_T_275; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_352 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_351 : _ch_lo_lo_lo_lo_T_62; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_353 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_352 : ch_lo_lo_lo_lo_lo_lo_142; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_354 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_353 : ch_lo_lo_lo_lo_lo_lo_141; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_64 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_354 : ch_lo_lo_lo_lo_lo_lo_140; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_206 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41 : _ch_lo_lo_lo_lo_lo_T_194; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_563 = ptr[2] ? ch_lo_lo_lo_lo_lo_33 : _ch_lo_lo_lo_lo_T_70; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_145 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_563 : ch_lo_lo_lo_lo_lo_lo_lo_206; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_146 = ptr[2] ? ch_lo_lo_lo_lo_7 : _ch_lo_lo_lo_lo_T_76; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_363 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_203 : ch_lo_lo_lo_lo_lo_lo_146; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_65 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_363 : ch_lo_lo_lo_lo_lo_lo_145; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_584 = ptr[0] ? 8'h31 : 8'h32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_152 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_584 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_67 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_152; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_69 = ptr[0] ? 8'h37 : 8'h50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_153 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_69; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_154 = ptr[2] ? _ch_lo_lo_lo_lo_T_153 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_155 = ptr[3] ? _ch_lo_lo_lo_lo_T_154 : ch_lo_lo_lo_lo_lo_67; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_156 = ptr[4] ? _ch_lo_lo_lo_lo_T_155 : ch_lo_lo_lo_lo_lo_lo_lo_131; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_157 = ptr[5] ? _ch_lo_lo_lo_lo_T_156 : ch_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_17 = ptr[6] ? _ch_lo_lo_lo_lo_T_157 : ch_lo_lo_lo_lo_lo_64; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_217 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_187 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_593 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_121 : ch_lo_lo_lo_lo_lo_lo_lo_217; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_155 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_593 : _ch_lo_lo_lo_lo_lo_lo_T_116; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_388 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_22 : _ch_lo_lo_lo_lo_lo_T_46; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_70 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_388 : ch_lo_lo_lo_lo_lo_lo_155; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_394 = ptr[1] ? 8'h32 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_395 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_394 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_71 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_395 : _ch_lo_lo_lo_lo_lo_T_54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_164 = ptr[0] ? 8'h36 : 8'h52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_73 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_164; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_166 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_73; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_167 = ptr[3] ? _ch_lo_lo_lo_lo_T_166 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_168 = ptr[4] ? _ch_lo_lo_lo_lo_T_167 : ch_lo_lo_lo_lo_lo_71; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_18 = ptr[5] ? _ch_lo_lo_lo_lo_T_168 : ch_lo_lo_lo_lo_lo_70; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_165 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_217 : _ch_lo_lo_lo_lo_lo_lo_T_115; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_75 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_71 : ch_lo_lo_lo_lo_lo_lo_165; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_19 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_184 : ch_lo_lo_lo_lo_lo_75; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_428 = ptr[0] ? 8'h33 : 8'h32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_80 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_428 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_184 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_80; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_20 = ptr[3] ? _ch_lo_lo_lo_lo_T_184 : _ch_lo_lo_lo_lo_lo_lo_lo_T_211; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_83 = ptr[0] ? 8'h34 : 8'h54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_189 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_83; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_21 = ptr[2] ? _ch_lo_lo_lo_lo_T_189 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_47 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_21; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_48 = ptr[4] ? _ch_lo_lo_lo_T_47 : ch_lo_lo_lo_lo_20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_49 = ptr[5] ? _ch_lo_lo_lo_T_48 : ch_lo_lo_lo_lo_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_50 = ptr[6] ? _ch_lo_lo_lo_T_49 : ch_lo_lo_lo_lo_18; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_2 = ptr[7] ? _ch_lo_lo_lo_T_50 : ch_lo_lo_lo_lo_17; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_175 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_62 : _ch_lo_lo_lo_lo_lo_lo_T_593; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_85 = ptr[4] ? ch_lo_lo_lo_lo_lo_4 : ch_lo_lo_lo_lo_lo_lo_175; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_656 = ptr[0] ? 8'h34 : 8'h32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_657 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_656 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_179 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_657 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_86 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_lo_179; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_240 = ptr[0] ? 8'h33 : 8'h54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_182 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_240; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_87 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_182; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_203 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_165 : ch_lo_lo_lo_lo_lo_87; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_204 = ptr[4] ? _ch_lo_lo_lo_lo_T_203 : ch_lo_lo_lo_lo_lo_86; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_24 = ptr[5] ? _ch_lo_lo_lo_lo_T_204 : ch_lo_lo_lo_lo_lo_85; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_90 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_203 : _ch_lo_lo_lo_lo_lo_lo_lo_T_257; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_25 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_lo_57 : ch_lo_lo_lo_lo_lo_90; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_683 = ptr[0] ? 8'h35 : 8'h32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_191 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_683 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_94 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_191; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_96 = ptr[0] ? 8'h32 : 8'h54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_219 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_96; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_220 = ptr[2] ? _ch_lo_lo_lo_lo_T_219 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_26 = ptr[3] ? _ch_lo_lo_lo_lo_T_220 : ch_lo_lo_lo_lo_lo_94; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_62 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_155 : ch_lo_lo_lo_lo_26; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_63 = ptr[5] ? _ch_lo_lo_lo_T_62 : ch_lo_lo_lo_lo_25; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_3 = ptr[6] ? _ch_lo_lo_lo_T_63 : ch_lo_lo_lo_lo_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_100 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_22 : _ch_lo_lo_lo_lo_lo_lo_T_207; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_235 = ptr[0] ? 8'h36 : 8'h32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_236 = ptr[1] ? _ch_lo_lo_lo_lo_T_235 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_237 = ptr[2] ? _ch_lo_lo_lo_lo_T_236 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_238 = ptr[3] ? _ch_lo_lo_lo_lo_T_237 : _ch_lo_lo_lo_lo_lo_T_54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_30 = ptr[4] ? _ch_lo_lo_lo_lo_T_238 : ch_lo_lo_lo_lo_lo_100; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_203 = ptr[0] ? 8'h31 : 8'h52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_105 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_203; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_245 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_31 = ptr[3] ? _ch_lo_lo_lo_lo_T_245 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_73 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_105 : ch_lo_lo_lo_lo_lo_lo_165; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_74 = ptr[4] ? _ch_lo_lo_lo_T_73 : ch_lo_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_4 = ptr[5] ? _ch_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_269 = ptr[0] ? 8'h37 : 8'h32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_37 = ptr[1] ? _ch_lo_lo_lo_lo_T_269 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_82 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_83 = ptr[3] ? _ch_lo_lo_lo_T_82 : _ch_lo_lo_lo_lo_lo_lo_lo_T_211; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_5 = ptr[4] ? _ch_lo_lo_lo_T_83 : _ch_lo_lo_lo_lo_lo_lo_T_184; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_117 = ptr[0] ? 8'h31 : 8'h50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_275 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_117; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_39 = ptr[2] ? _ch_lo_lo_lo_lo_T_275 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_6 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_14 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_101 : _ch_lo_lo_lo_lo_lo_lo_T_593; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_15 = ptr[4] ? _ch_lo_lo_T_14 : ch_lo_lo_lo_6; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_16 = ptr[5] ? _ch_lo_lo_T_15 : ch_lo_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_17 = ptr[6] ? _ch_lo_lo_T_16 : ch_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_18 = ptr[7] ? _ch_lo_lo_T_17 : ch_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_19 = ptr[8] ? _ch_lo_lo_T_18 : ch_lo_lo_lo_2; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_20 = ptr[9] ? _ch_lo_lo_T_19 : ch_lo_lo_lo_1; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo = ptr[10] ? _ch_lo_lo_T_20 : ch_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_210 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_55 : _ch_lo_lo_lo_lo_lo_lo_T_262; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_461 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_58 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_211 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_461 : ch_lo_lo_lo_lo_lo_lo_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_680 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_58 : ch_lo_lo_lo_lo_lo_lo_lo_lo_211; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_252 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_680 : ch_lo_lo_lo_lo_lo_lo_lo_lo_210; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_49 = ptr[0] ? 8'h4e : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_126 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_12 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_49; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_214 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_138 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_126; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_686 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_82 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_9; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_687 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_686 : ch_lo_lo_lo_lo_lo_lo_61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_253 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_687 : ch_lo_lo_lo_lo_lo_lo_lo_lo_214; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_723 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_111 : _ch_lo_lo_lo_lo_T_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_724 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_723 : ch_lo_lo_lo_lo_lo_lo_lo_253; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_210 = ptr[5] ? _ch_lo_lo_lo_lo_lo_lo_T_724 : ch_lo_lo_lo_lo_lo_lo_lo_252; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_257 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_65 : _ch_lo_lo_lo_lo_lo_lo_T_292; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_224 = ptr[0] ? 8'h39 : 8'h32; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_708 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_224; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_258 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_708 : ch_lo_lo_lo_lo_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_730 = ptr[0] ? 8'h31 : 8'h4d; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_731 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_730 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_732 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_731 : ch_lo_lo_lo_lo_lo_lo_lo_117; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_733 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_732 : ch_lo_lo_lo_lo_lo_lo_lo_258; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_211 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_733 : ch_lo_lo_lo_lo_lo_lo_lo_257; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_262 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_740 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_169 : ch_lo_lo_lo_lo_lo_lo_lo_262; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_212 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_740 : _ch_lo_lo_lo_lo_lo_T_164; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_550 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_74 : _ch_lo_lo_lo_lo_T_53; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_551 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_550 : ch_lo_lo_lo_lo_lo_lo_212; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_552 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_551 : ch_lo_lo_lo_lo_lo_lo_211; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_120 = ptr[6] ? _ch_lo_lo_lo_lo_lo_T_552 : ch_lo_lo_lo_lo_lo_lo_210; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_267 = ptr[3] ? ch_lo_lo_lo_lo_lo_27 : _ch_lo_lo_lo_lo_lo_T_180; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_233 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_120 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_209; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_268 = ptr[2] ? _ch_lo_lo_lo_lo_T_62 : ch_lo_lo_lo_lo_lo_lo_lo_lo_233; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_741 = ptr[0] ? 8'h4b : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_269 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_741 : _ch_lo_lo_lo_lo_lo_lo_T_275; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_756 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_96 : ch_lo_lo_lo_lo_lo_lo_12; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_757 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_756 : ch_lo_lo_lo_lo_lo_lo_lo_269; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_758 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_757 : ch_lo_lo_lo_lo_lo_lo_lo_268; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_216 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_758 : ch_lo_lo_lo_lo_lo_lo_lo_267; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_747 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_271 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_747 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_217 = ptr[3] ? ch_lo_lo_lo_lo_6 : ch_lo_lo_lo_lo_lo_lo_lo_271; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_562 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_22 : _ch_lo_lo_lo_T_12; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_563 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_562 : ch_lo_lo_lo_lo_lo_lo_217; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_121 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_563 : ch_lo_lo_lo_lo_lo_lo_216; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_779 = ptr[0] ? 8'h31 : 8'h33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_780 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_779 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_781 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_780 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_221 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_781 : _ch_lo_lo_lo_lo_lo_T_54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_282 = ptr[0] ? 8'h36 : 8'h54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_223 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_282; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_571 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_223; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_572 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_571 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_122 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_572 : ch_lo_lo_lo_lo_lo_lo_221; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_123 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_128 : ch_lo_lo_lo_lo_lo_lo_165; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_297 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_184 : ch_lo_lo_lo_lo_lo_123; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_298 = ptr[5] ? _ch_lo_lo_lo_lo_T_297 : ch_lo_lo_lo_lo_lo_122; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_299 = ptr[6] ? _ch_lo_lo_lo_lo_T_298 : ch_lo_lo_lo_lo_lo_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_45 = ptr[7] ? _ch_lo_lo_lo_lo_T_299 : ch_lo_lo_lo_lo_lo_120; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_534 = ptr[0] ? 8'h32 : 8'h33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_246 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_534 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_783 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_lo_246; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_287 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_783 : _ch_lo_lo_lo_lo_lo_lo_lo_T_409; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_249 = ptr[0] ? 8'h35 : 8'h52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_788 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_249; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_288 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_788 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_813 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_lo_lo_288; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_231 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_813 : ch_lo_lo_lo_lo_lo_lo_lo_287; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_232 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_87 : _ch_lo_lo_lo_lo_lo_lo_T_593; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_599 = ptr[4] ? _ch_lo_lo_lo_lo_T_92 : ch_lo_lo_lo_lo_lo_lo_232; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_127 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_599 : ch_lo_lo_lo_lo_lo_lo_231; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_811 = ptr[1] ? 8'h33 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_297 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_811 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_236 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_lo_lo_297; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_258 = ptr[0] ? 8'h34 : 8'h52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_300 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_258; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_237 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_300; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_608 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_165 : ch_lo_lo_lo_lo_lo_lo_237; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_128 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_608 : ch_lo_lo_lo_lo_lo_lo_236; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_129 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_203 : _ch_lo_lo_lo_lo_lo_lo_T_387; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_311 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_lo_131 : ch_lo_lo_lo_lo_lo_129; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_312 = ptr[5] ? _ch_lo_lo_lo_lo_T_311 : ch_lo_lo_lo_lo_lo_128; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_46 = ptr[6] ? _ch_lo_lo_lo_lo_T_312 : ch_lo_lo_lo_lo_lo_127; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_556 = ptr[0] ? 8'h34 : 8'h33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_260 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_556 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_307 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_lo_260; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_309 = ptr[0] ? 8'h33 : 8'h52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_865 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_309; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_866 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_865 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_246 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_866 : ch_lo_lo_lo_lo_lo_lo_lo_307; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_133 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_155 : ch_lo_lo_lo_lo_lo_lo_246; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_134 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_22 : _ch_lo_lo_lo_lo_lo_T_243; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_319 = ptr[0] ? 8'h35 : 8'h33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_320 = ptr[1] ? _ch_lo_lo_lo_lo_T_319 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_321 = ptr[2] ? _ch_lo_lo_lo_lo_T_320 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_322 = ptr[3] ? _ch_lo_lo_lo_lo_T_321 : ch_lo_lo_lo_lo_lo_lo_lo_lo_146; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_323 = ptr[4] ? _ch_lo_lo_lo_lo_T_322 : ch_lo_lo_lo_lo_lo_134; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_47 = ptr[5] ? _ch_lo_lo_lo_lo_T_323 : ch_lo_lo_lo_lo_lo_133; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_319 = ptr[0] ? 8'h32 : 8'h52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_257 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_319; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_656 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_257; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_138 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_656 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_332 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_165 : ch_lo_lo_lo_lo_lo_lo_165; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_48 = ptr[4] ? _ch_lo_lo_lo_lo_T_332 : ch_lo_lo_lo_lo_lo_138; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_347 = ptr[0] ? 8'h36 : 8'h33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_51 = ptr[1] ? _ch_lo_lo_lo_lo_T_347 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_111 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_51; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_112 = ptr[3] ? _ch_lo_lo_lo_T_111 : _ch_lo_lo_lo_lo_lo_lo_lo_T_409; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_113 = ptr[4] ? _ch_lo_lo_lo_T_112 : _ch_lo_lo_lo_lo_lo_lo_T_184; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_114 = ptr[5] ? _ch_lo_lo_lo_T_113 : ch_lo_lo_lo_lo_48; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_115 = ptr[6] ? _ch_lo_lo_lo_T_114 : ch_lo_lo_lo_lo_47; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_116 = ptr[7] ? _ch_lo_lo_lo_T_115 : ch_lo_lo_lo_lo_46; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_10 = ptr[8] ? _ch_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_45; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_566 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_266 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_566 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_322 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_lo_lo_lo_266; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_918 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_114 : _ch_lo_lo_lo_lo_lo_lo_T_593; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_266 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_918 : ch_lo_lo_lo_lo_lo_lo_lo_322; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_929 = ptr[0] ? 8'h37 : 8'h33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_930 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_929 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_268 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_930 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_689 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_lo_268; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_690 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_689 : _ch_lo_lo_lo_lo_T_92; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_148 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_690 : ch_lo_lo_lo_lo_lo_lo_266; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_153 = ptr[0] ? 8'h33 : 8'h4e; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_276 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_153; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_332 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_lo_276; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_271 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_165 : ch_lo_lo_lo_lo_lo_lo_lo_332; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_699 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_124 : _ch_lo_lo_lo_lo_lo_T_296; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_149 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_699 : ch_lo_lo_lo_lo_lo_lo_271; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_150 = ptr[3] ? ch_lo_lo_lo_lo_lo_51 : _ch_lo_lo_lo_lo_lo_T_304; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_278 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_209 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_151 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_107 : ch_lo_lo_lo_lo_lo_lo_278; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_153 = ptr[0] ? 8'h4d : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_357 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_68 : ch_lo_lo_lo_lo_lo_153; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_358 = ptr[2] ? _ch_lo_lo_lo_lo_T_357 : _ch_lo_lo_lo_lo_lo_lo_T_276; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_359 = ptr[3] ? _ch_lo_lo_lo_lo_T_358 : ch_lo_lo_lo_lo_lo_151; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_360 = ptr[4] ? _ch_lo_lo_lo_lo_T_359 : ch_lo_lo_lo_lo_lo_150; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_361 = ptr[5] ? _ch_lo_lo_lo_lo_T_360 : ch_lo_lo_lo_lo_lo_149; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_53 = ptr[6] ? _ch_lo_lo_lo_lo_T_361 : ch_lo_lo_lo_lo_lo_148; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_971 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_56 : _ch_lo_lo_lo_lo_lo_lo_lo_T_686; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_281 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_971 : _ch_lo_lo_lo_lo_lo_T_320; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_724 = ptr[3] ? ch_lo_lo_lo_lo_lo_58 : _ch_lo_lo_lo_lo_T_127; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_154 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_724 : ch_lo_lo_lo_lo_lo_lo_281; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_155 = ptr[3] ? ch_lo_lo_lo_lo_14 : _ch_lo_lo_lo_lo_T_135; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_351 = ptr[0] ? 8'h39 : 8'h33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_288 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : ch_lo_lo_lo_lo_lo_lo_lo_351; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_156 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_117 : ch_lo_lo_lo_lo_lo_lo_288; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_739 = ptr[0] ? 8'h32 : 8'h4c; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_157 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_739 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_370 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_69 : ch_lo_lo_lo_lo_lo_157; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_371 = ptr[3] ? _ch_lo_lo_lo_lo_T_370 : ch_lo_lo_lo_lo_lo_156; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_372 = ptr[4] ? _ch_lo_lo_lo_lo_T_371 : ch_lo_lo_lo_lo_lo_155; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_54 = ptr[5] ? _ch_lo_lo_lo_lo_T_372 : ch_lo_lo_lo_lo_lo_154; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_291 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_262 : _ch_lo_lo_lo_lo_lo_T_163; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_159 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_197 : ch_lo_lo_lo_lo_lo_lo_291; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_381 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_25 : _ch_lo_lo_lo_lo_lo_lo_T_539; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_55 = ptr[4] ? _ch_lo_lo_lo_lo_T_381 : ch_lo_lo_lo_lo_lo_159; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_387 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_120 : _ch_lo_lo_lo_lo_lo_lo_T_164; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_388 = ptr[2] ? _ch_lo_lo_lo_lo_T_387 : _ch_lo_lo_lo_lo_lo_T_185; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_56 = ptr[3] ? _ch_lo_lo_lo_lo_T_388 : _ch_lo_lo_lo_lo_lo_lo_T_547; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_392 = ptr[0] ? 8'h47 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_393 = ptr[1] ? _ch_lo_lo_lo_lo_T_392 : _ch_lo_lo_lo_lo_lo_lo_T_275; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_57 = ptr[2] ? _ch_lo_lo_lo_lo_T_393 : _ch_lo_lo_lo_lo_T_62; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_58 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_96 : ch_lo_lo_lo_lo_lo_lo_lo_lo_68; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_127 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41 : ch_lo_lo_lo_lo_58; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_128 = ptr[3] ? _ch_lo_lo_lo_T_127 : ch_lo_lo_lo_lo_57; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_129 = ptr[4] ? _ch_lo_lo_lo_T_128 : ch_lo_lo_lo_lo_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_130 = ptr[5] ? _ch_lo_lo_lo_T_129 : ch_lo_lo_lo_lo_55; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_131 = ptr[6] ? _ch_lo_lo_lo_T_130 : ch_lo_lo_lo_lo_54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_11 = ptr[7] ? _ch_lo_lo_lo_T_131 : ch_lo_lo_lo_lo_53; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_357 = ptr[2] ? ch_lo_lo_lo_lo_lo_33 : _ch_lo_lo_lo_lo_lo_lo_lo_T_747; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_301 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_146 : ch_lo_lo_lo_lo_lo_lo_lo_357; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_169 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_184 : ch_lo_lo_lo_lo_lo_lo_301; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1038 = ptr[0] ? 8'h31 : 8'h34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_306 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_1038 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_786 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_306; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_170 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_786 : _ch_lo_lo_lo_lo_lo_lo_lo_T_409; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_309 = ptr[0] ? 8'h37 : 8'h52; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_791 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_309; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_171 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_791 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_407 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_171; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_408 = ptr[4] ? _ch_lo_lo_lo_lo_T_407 : ch_lo_lo_lo_lo_lo_170; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_60 = ptr[5] ? _ch_lo_lo_lo_lo_T_408 : ch_lo_lo_lo_lo_lo_169; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_292 = ptr[0] ? 8'h20 : 8'h34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_367 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_4 : ch_lo_lo_lo_lo_lo_lo_lo_lo_292; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1049 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 : ch_lo_lo_lo_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_311 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1049 : ch_lo_lo_lo_lo_lo_lo_lo_367; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_174 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_124 : ch_lo_lo_lo_lo_lo_lo_311; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_807 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_53 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_175 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_807 : _ch_lo_lo_lo_lo_lo_lo_lo_T_42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_176 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_82 : _ch_lo_lo_lo_lo_lo_lo_T_129; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_416 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_56 : ch_lo_lo_lo_lo_lo_176; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_417 = ptr[3] ? _ch_lo_lo_lo_lo_T_416 : ch_lo_lo_lo_lo_lo_175; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_61 = ptr[4] ? _ch_lo_lo_lo_lo_T_417 : ch_lo_lo_lo_lo_lo_174; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_371 = ptr[0] ? 8'hd : 8'h6e; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_317 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_44 : ch_lo_lo_lo_lo_lo_lo_lo_371; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_178 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_31 : ch_lo_lo_lo_lo_lo_lo_317; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_319 = ptr[0] ? 8'h32 : 8'h34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_179 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : ch_lo_lo_lo_lo_lo_lo_319; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_424 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_117 : ch_lo_lo_lo_lo_lo_179; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_62 = ptr[3] ? _ch_lo_lo_lo_lo_T_424 : ch_lo_lo_lo_lo_lo_178; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_823 = ptr[0] ? 8'h35 : 8'h44; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_181 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_823 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_63 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_69 : ch_lo_lo_lo_lo_lo_181; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_140 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_292 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_141 = ptr[2] ? _ch_lo_lo_lo_T_140 : _ch_lo_lo_lo_lo_lo_T_163; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_142 = ptr[3] ? _ch_lo_lo_lo_T_141 : ch_lo_lo_lo_lo_63; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_143 = ptr[4] ? _ch_lo_lo_lo_T_142 : ch_lo_lo_lo_lo_62; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_144 = ptr[5] ? _ch_lo_lo_lo_T_143 : ch_lo_lo_lo_lo_61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_12 = ptr[6] ? _ch_lo_lo_lo_T_144 : ch_lo_lo_lo_lo_60; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1069 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_59 : ch_lo_lo_lo_lo_lo_lo_lo_lo_292; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_321 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1069 : ch_lo_lo_lo_lo_lo_lo_lo_114; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_831 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_25 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_69; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_832 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_831 : _ch_lo_lo_lo_lo_lo_lo_T_20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_184 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_832 : ch_lo_lo_lo_lo_lo_lo_321; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_324 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19 : _ch_lo_lo_lo_lo_lo_lo_lo_T_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_185 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_130 : ch_lo_lo_lo_lo_lo_lo_324; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_440 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_371 : _ch_lo_lo_lo_lo_lo_lo_lo_T_55; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_441 = ptr[2] ? _ch_lo_lo_lo_lo_T_440 : ch_lo_lo_lo_lo_lo_33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_442 = ptr[3] ? _ch_lo_lo_lo_lo_T_441 : ch_lo_lo_lo_lo_lo_185; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_66 = ptr[4] ? _ch_lo_lo_lo_lo_T_442 : ch_lo_lo_lo_lo_lo_184; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_845 = ptr[0] ? 8'h33 : 8'h34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_846 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_845 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_188 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_846 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_67 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_188; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_330 = ptr[0] ? 8'h34 : 8'h44; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_191 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_330; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_68 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_191; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_153 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_367 : _ch_lo_lo_lo_lo_lo_lo_T_115; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_154 = ptr[3] ? _ch_lo_lo_lo_T_153 : ch_lo_lo_lo_lo_68; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_155 = ptr[4] ? _ch_lo_lo_lo_T_154 : ch_lo_lo_lo_lo_67; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_13 = ptr[5] ? _ch_lo_lo_lo_T_155 : ch_lo_lo_lo_lo_66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1087 = ptr[0] ? 8'h20 : 8'h35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_331 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_1087 : ch_lo_lo_lo_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_194 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_335 : ch_lo_lo_lo_lo_lo_lo_331; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_71 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_43 : ch_lo_lo_lo_lo_lo_194; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_72 = ptr[2] ? ch_lo_lo_lo_lo_lo_176 : _ch_lo_lo_lo_lo_lo_T_807; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_163 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_317 : _ch_lo_lo_lo_lo_lo_lo_lo_T_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_164 = ptr[3] ? _ch_lo_lo_lo_T_163 : ch_lo_lo_lo_lo_72; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_14 = ptr[4] ? _ch_lo_lo_lo_T_164 : ch_lo_lo_lo_lo_71; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_479 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : 8'h34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_75 = ptr[2] ? _ch_lo_lo_lo_lo_T_479 : ch_lo_lo_lo_lo_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_169 = ptr[0] ? 8'h34 : 8'h45; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_170 = ptr[1] ? _ch_lo_lo_lo_T_169 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_171 = ptr[2] ? _ch_lo_lo_lo_T_170 : ch_lo_lo_lo_lo_lo_lo_lo_117; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_15 = ptr[3] ? _ch_lo_lo_lo_T_171 : ch_lo_lo_lo_lo_75; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_33 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_114 : _ch_lo_lo_lo_T_140; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_34 = ptr[3] ? _ch_lo_lo_T_33 : _ch_lo_lo_lo_lo_lo_T_164; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_35 = ptr[4] ? _ch_lo_lo_T_34 : ch_lo_lo_lo_15; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_36 = ptr[5] ? _ch_lo_lo_T_35 : ch_lo_lo_lo_14; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_37 = ptr[6] ? _ch_lo_lo_T_36 : ch_lo_lo_lo_13; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_38 = ptr[7] ? _ch_lo_lo_T_37 : ch_lo_lo_lo_12; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_39 = ptr[8] ? _ch_lo_lo_T_38 : ch_lo_lo_lo_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_1 = ptr[9] ? _ch_lo_lo_T_39 : ch_lo_lo_lo_10; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_156 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_59 : _ch_lo_lo_lo_lo_lo_lo_T_279; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_294 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_156; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_972 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_324 : _ch_lo_lo_lo_lo_lo_T_831; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_378 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_972 : ch_lo_lo_lo_lo_lo_lo_lo_lo_294; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_379 = ptr[2] ? ch_lo_lo_lo_lo_lo_33 : _ch_lo_lo_lo_lo_lo_lo_T_130; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1099 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_105 : _ch_lo_lo_lo_lo_T_440; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1100 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1099 : ch_lo_lo_lo_lo_lo_lo_lo_379; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_336 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_1100 : ch_lo_lo_lo_lo_lo_lo_lo_378; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_622 = ptr[0] ? 8'h35 : 8'h34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_300 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_622 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_382 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_lo_300; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_384 = ptr[0] ? 8'h34 : 8'h46; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1106 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_384; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1107 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1106 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_337 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1107 : ch_lo_lo_lo_lo_lo_lo_lo_382; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_882 = ptr[0] ? 8'h20 : 8'h37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_883 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_882 : ch_lo_lo_lo_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_884 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_883 : ch_lo_lo_lo_lo_lo_lo_lo_367; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_885 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_884 : _ch_lo_lo_lo_lo_lo_lo_T_116; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_886 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_885 : ch_lo_lo_lo_lo_lo_lo_337; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_204 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_886 : ch_lo_lo_lo_lo_lo_lo_336; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_341 = ptr[3] ? ch_lo_lo_lo_lo_lo_175 : ch_lo_lo_lo_lo_lo_lo_124; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_895 = ptr[3] ? ch_lo_lo_lo_lo_lo_178 : _ch_lo_lo_lo_lo_T_416; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_205 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_895 : ch_lo_lo_lo_lo_lo_lo_341; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_308 = ptr[0] ? 8'h36 : 8'h34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_394 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : ch_lo_lo_lo_lo_lo_lo_lo_lo_308; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_345 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_117 : ch_lo_lo_lo_lo_lo_lo_lo_394; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1140 = ptr[0] ? 8'h34 : 8'h47; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_346 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_1140 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_902 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_69 : ch_lo_lo_lo_lo_lo_lo_346; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_206 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_902 : ch_lo_lo_lo_lo_lo_lo_345; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_209 = ptr[0] ? 8'h20 : 8'h39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_497 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_59 : ch_lo_lo_lo_lo_lo_209; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_498 = ptr[2] ? _ch_lo_lo_lo_lo_T_497 : ch_lo_lo_lo_lo_lo_lo_lo_114; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_499 = ptr[3] ? _ch_lo_lo_lo_lo_T_498 : _ch_lo_lo_lo_T_141; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_500 = ptr[4] ? _ch_lo_lo_lo_lo_T_499 : ch_lo_lo_lo_lo_lo_206; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_501 = ptr[5] ? _ch_lo_lo_lo_lo_T_500 : ch_lo_lo_lo_lo_lo_205; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_81 = ptr[6] ? _ch_lo_lo_lo_lo_T_501 : ch_lo_lo_lo_lo_lo_204; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_351 = ptr[3] ? ch_lo_lo_lo_lo_lo_185 : _ch_lo_lo_lo_lo_lo_T_832; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_917 = ptr[0] ? 8'h37 : 8'h34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_918 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_917 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_919 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_918 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_920 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_919 : _ch_lo_lo_lo_lo_T_441; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_210 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_920 : ch_lo_lo_lo_lo_lo_lo_351; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_406 = ptr[0] ? 8'h34 : 8'h4b; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_356 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_406; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_927 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_356; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_211 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_927 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_213 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_335 : ch_lo_lo_lo_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_510 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_120 : ch_lo_lo_lo_lo_lo_213; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_511 = ptr[3] ? _ch_lo_lo_lo_lo_T_510 : _ch_lo_lo_lo_T_153; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_512 = ptr[4] ? _ch_lo_lo_lo_lo_T_511 : ch_lo_lo_lo_lo_lo_211; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_82 = ptr[5] ? _ch_lo_lo_lo_lo_T_512 : ch_lo_lo_lo_lo_lo_210; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1181 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_22 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_361 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1181 : _ch_lo_lo_lo_lo_lo_lo_lo_T_355; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_362 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_72 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_80; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_942 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_37 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_943 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_942 : ch_lo_lo_lo_lo_lo_lo_362; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_215 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_943 : ch_lo_lo_lo_lo_lo_lo_361; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_948 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo : _ch_lo_lo_lo_lo_lo_lo_T_120; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_216 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_948 : _ch_lo_lo_lo_lo_lo_T_169; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_519 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_119 : _ch_lo_lo_lo_lo_lo_lo_T_164; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_520 = ptr[2] ? _ch_lo_lo_lo_lo_T_519 : _ch_lo_lo_lo_lo_lo_T_185; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_521 = ptr[3] ? _ch_lo_lo_lo_lo_T_520 : ch_lo_lo_lo_lo_lo_216; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_83 = ptr[4] ? _ch_lo_lo_lo_lo_T_521 : ch_lo_lo_lo_lo_lo_215; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_957 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_96 : _ch_lo_lo_lo_lo_lo_lo_T_275; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_219 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_957 : _ch_lo_lo_lo_lo_T_62; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_220 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_96 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_528 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41 : ch_lo_lo_lo_lo_lo_220; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_84 = ptr[3] ? _ch_lo_lo_lo_lo_T_528 : ch_lo_lo_lo_lo_lo_219; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_222 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_4 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_85 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_26 : ch_lo_lo_lo_lo_lo_222; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_86 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 : _ch_lo_lo_lo_lo_lo_lo_T_108; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_191 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_335 : ch_lo_lo_lo_lo_86; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_192 = ptr[3] ? _ch_lo_lo_lo_T_191 : ch_lo_lo_lo_lo_85; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_193 = ptr[4] ? _ch_lo_lo_lo_T_192 : ch_lo_lo_lo_lo_84; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_194 = ptr[5] ? _ch_lo_lo_lo_T_193 : ch_lo_lo_lo_lo_83; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_195 = ptr[6] ? _ch_lo_lo_lo_T_194 : ch_lo_lo_lo_lo_82; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_19 = ptr[7] ? _ch_lo_lo_lo_T_195 : ch_lo_lo_lo_lo_81; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_371 = ptr[3] ? ch_lo_lo_lo_lo_72 : _ch_lo_lo_lo_lo_lo_lo_lo_T_43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_374 = ptr[0] ? 8'h39 : 8'h34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_973 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : ch_lo_lo_lo_lo_lo_lo_374; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_974 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_973 : ch_lo_lo_lo_lo_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_975 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_974 : _ch_lo_lo_lo_T_163; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_225 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_975 : ch_lo_lo_lo_lo_lo_lo_371; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1216 = ptr[0] ? 8'h33 : 8'h4b; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1217 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_1216 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_375 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1217 : ch_lo_lo_lo_lo_lo_lo_lo_117; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_226 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_164 : ch_lo_lo_lo_lo_lo_lo_375; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_228 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : _ch_lo_lo_lo_lo_lo_lo_lo_T_470; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_546 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : ch_lo_lo_lo_lo_lo_228; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_547 = ptr[3] ? _ch_lo_lo_lo_lo_T_546 : _ch_lo_lo_T_33; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_548 = ptr[4] ? _ch_lo_lo_lo_lo_T_547 : ch_lo_lo_lo_lo_lo_226; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_88 = ptr[5] ? _ch_lo_lo_lo_lo_T_548 : ch_lo_lo_lo_lo_lo_225; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_997 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_187 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_998 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_997 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_230 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_998 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_231 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_56 : _ch_lo_lo_lo_lo_lo_lo_T_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_232 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_274 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_555 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_347 : _ch_lo_lo_lo_lo_lo_lo_lo_T_120; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_556 = ptr[2] ? _ch_lo_lo_lo_lo_T_555 : ch_lo_lo_lo_lo_lo_232; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_557 = ptr[3] ? _ch_lo_lo_lo_lo_T_556 : ch_lo_lo_lo_lo_lo_231; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_89 = ptr[4] ? _ch_lo_lo_lo_lo_T_557 : ch_lo_lo_lo_lo_lo_230; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_388 = ptr[0] ? 8'h43 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1012 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_292 : ch_lo_lo_lo_lo_lo_lo_388; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_234 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1012 : _ch_lo_lo_lo_lo_lo_lo_T_276; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_90 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_320 : ch_lo_lo_lo_lo_lo_234; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_237 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_32 : ch_lo_lo_lo_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_569 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_164 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_92; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_91 = ptr[2] ? _ch_lo_lo_lo_lo_T_569 : ch_lo_lo_lo_lo_lo_237; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_206 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_111 : ch_lo_lo_lo_lo_91; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_207 = ptr[4] ? _ch_lo_lo_lo_T_206 : ch_lo_lo_lo_lo_90; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_208 = ptr[5] ? _ch_lo_lo_lo_T_207 : ch_lo_lo_lo_lo_89; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_20 = ptr[6] ? _ch_lo_lo_lo_T_208 : ch_lo_lo_lo_lo_88; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1251 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_32 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_80; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_391 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1251 : _ch_lo_lo_lo_lo_lo_lo_T_1181; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_392 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_39 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1028 = ptr[2] ? ch_lo_lo_lo_lo_lo_33 : ch_lo_lo_lo_lo_lo_lo_392; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_240 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1028 : ch_lo_lo_lo_lo_lo_lo_391; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1036 = ptr[0] ? 8'h31 : 8'h35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_242 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_1036 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_581 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_242; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_582 = ptr[3] ? _ch_lo_lo_lo_lo_T_581 : _ch_lo_lo_lo_lo_lo_lo_T_1099; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_94 = ptr[4] ? _ch_lo_lo_lo_lo_T_582 : ch_lo_lo_lo_lo_lo_240; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_398 = ptr[0] ? 8'h33 : 8'h43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1042 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_398; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_244 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1042 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_95 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_244; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_96 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_331 : ch_lo_lo_lo_lo_lo_lo_lo_367; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_218 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_124 : ch_lo_lo_lo_lo_96; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_219 = ptr[4] ? _ch_lo_lo_lo_T_218 : ch_lo_lo_lo_lo_95; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_21 = ptr[5] ? _ch_lo_lo_lo_T_219 : ch_lo_lo_lo_lo_94; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1055 = ptr[0] ? 8'h69 : 8'h72; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1056 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_1055 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_250 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1056 : _ch_lo_lo_lo_lo_lo_lo_lo_T_42; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_403 = ptr[0] ? 8'h68 : 8'h67; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_251 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_37 : ch_lo_lo_lo_lo_lo_lo_403; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_605 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_169 : ch_lo_lo_lo_lo_lo_251; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_99 = ptr[3] ? _ch_lo_lo_lo_lo_T_605 : ch_lo_lo_lo_lo_lo_250; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_100 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_185 : _ch_lo_lo_lo_lo_lo_T_948; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_101 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_68 : _ch_lo_lo_lo_lo_lo_lo_lo_T_274; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_227 = ptr[2] ? _ch_lo_lo_lo_lo_T_62 : ch_lo_lo_lo_lo_101; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_228 = ptr[3] ? _ch_lo_lo_lo_T_227 : ch_lo_lo_lo_lo_100; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_22 = ptr[4] ? _ch_lo_lo_lo_T_228 : ch_lo_lo_lo_lo_99; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1068 = ptr[0] ? 8'h45 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_256 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_1068 : _ch_lo_lo_lo_lo_lo_lo_T_275; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_103 = ptr[2] ? ch_lo_lo_lo_lo_lo_220 : ch_lo_lo_lo_lo_lo_256; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_235 = ptr[2] ? ch_lo_lo_lo_lo_lo_222 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_23 = ptr[3] ? _ch_lo_lo_lo_T_235 : ch_lo_lo_lo_lo_103; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_240 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : _ch_lo_lo_lo_lo_lo_lo_T_220; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_24 = ptr[2] ? _ch_lo_lo_lo_T_240 : ch_lo_lo_lo_lo_lo_lo_lo_lo_26; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_52 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_203 : ch_lo_lo_lo_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_53 = ptr[4] ? _ch_lo_lo_T_52 : ch_lo_lo_lo_23; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_54 = ptr[5] ? _ch_lo_lo_T_53 : ch_lo_lo_lo_22; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_55 = ptr[6] ? _ch_lo_lo_T_54 : ch_lo_lo_lo_21; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_56 = ptr[7] ? _ch_lo_lo_T_55 : ch_lo_lo_lo_20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_2 = ptr[8] ? _ch_lo_lo_T_56 : ch_lo_lo_lo_19; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_434 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_38 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_81; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1280 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_56 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_116; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_406 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1280 : ch_lo_lo_lo_lo_lo_lo_lo_434; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_439 = ptr[0] ? 8'h33 : 8'h35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_408 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : ch_lo_lo_lo_lo_lo_lo_lo_439; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1079 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_117 : ch_lo_lo_lo_lo_lo_lo_408; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1080 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1079 : ch_lo_lo_lo_lo_lo_178; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_260 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1080 : ch_lo_lo_lo_lo_lo_lo_406; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1094 = ptr[0] ? 8'h33 : 8'h46; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_440 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1094 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_410 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_69 : ch_lo_lo_lo_lo_lo_lo_lo_440; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_261 = ptr[3] ? _ch_lo_lo_lo_T_141 : ch_lo_lo_lo_lo_lo_lo_410; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1092 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_59 : _ch_lo_lo_lo_lo_lo_T_882; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_262 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1092 : ch_lo_lo_lo_lo_lo_lo_lo_114; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_638 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_832 : ch_lo_lo_lo_lo_lo_262; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_639 = ptr[4] ? _ch_lo_lo_lo_lo_T_638 : ch_lo_lo_lo_lo_lo_261; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_109 = ptr[5] ? _ch_lo_lo_lo_lo_T_639 : ch_lo_lo_lo_lo_lo_260; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1308 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_403 : _ch_lo_lo_lo_lo_lo_T_1055; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_416 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1308 : ch_lo_lo_lo_lo_lo_lo_324; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1103 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_121 : _ch_lo_lo_lo_lo_lo_T_997; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_265 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1103 : ch_lo_lo_lo_lo_lo_lo_416; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_266 = ptr[2] ? ch_lo_lo_lo_lo_lo_232 : ch_lo_lo_lo_lo_lo_lo_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_267 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_347 : ch_lo_lo_lo_lo_lo_lo_lo_lo_292; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_647 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_276 : ch_lo_lo_lo_lo_lo_267; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_648 = ptr[3] ? _ch_lo_lo_lo_lo_T_647 : ch_lo_lo_lo_lo_lo_266; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_110 = ptr[4] ? _ch_lo_lo_lo_lo_T_648 : ch_lo_lo_lo_lo_lo_265; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_422 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 : _ch_lo_lo_lo_lo_T_392; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_269 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_138 : ch_lo_lo_lo_lo_lo_lo_422; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_655 = ptr[2] ? ch_lo_lo_lo_lo_lo_237 : ch_lo_lo_lo_lo_lo_lo_61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_111 = ptr[3] ? _ch_lo_lo_lo_lo_T_655 : ch_lo_lo_lo_lo_lo_269; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_272 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_78 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_92; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_112 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_120 : ch_lo_lo_lo_lo_lo_272; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_255 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_361 : ch_lo_lo_lo_lo_112; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_256 = ptr[4] ? _ch_lo_lo_lo_T_255 : ch_lo_lo_lo_lo_111; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_257 = ptr[5] ? _ch_lo_lo_lo_T_256 : ch_lo_lo_lo_lo_110; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_27 = ptr[6] ? _ch_lo_lo_lo_T_257 : ch_lo_lo_lo_lo_109; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_426 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_392 : _ch_lo_lo_lo_lo_lo_lo_T_1251; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_275 = ptr[3] ? _ch_lo_lo_lo_lo_T_441 : ch_lo_lo_lo_lo_lo_lo_426; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1138 = ptr[1] ? 8'h35 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_276 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1138 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_673 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_276; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_115 = ptr[4] ? _ch_lo_lo_lo_lo_T_673 : ch_lo_lo_lo_lo_lo_275; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_453 = ptr[0] ? 8'h34 : 8'h4a; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_432 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_453; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_279 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_432; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_116 = ptr[3] ? _ch_lo_lo_lo_T_153 : ch_lo_lo_lo_lo_lo_279; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_267 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_361 : _ch_lo_lo_lo_lo_T_510; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_268 = ptr[4] ? _ch_lo_lo_lo_T_267 : ch_lo_lo_lo_lo_116; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_28 = ptr[5] ? _ch_lo_lo_lo_T_268 : ch_lo_lo_lo_lo_115; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_700 = ptr[0] ? 8'h36 : 8'h35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_701 = ptr[1] ? _ch_lo_lo_lo_lo_T_700 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_121 = ptr[2] ? _ch_lo_lo_lo_lo_T_701 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_277 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_29 = ptr[4] ? _ch_lo_lo_lo_T_277 : ch_lo_lo_lo_lo_lo_275; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_440 = ptr[0] ? 8'h33 : 8'h4a; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_291 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_440; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_124 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_291; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_30 = ptr[3] ? _ch_lo_lo_lo_T_153 : ch_lo_lo_lo_lo_124; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_127 = ptr[1] ? ch_lo_lo_lo_lo_lo_35 : ch_lo_lo_lo_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_31 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_120 : ch_lo_lo_lo_lo_127; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_68 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_361 : ch_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_69 = ptr[4] ? _ch_lo_lo_T_68 : ch_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_70 = ptr[5] ? _ch_lo_lo_T_69 : ch_lo_lo_lo_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_71 = ptr[6] ? _ch_lo_lo_T_70 : ch_lo_lo_lo_28; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_3 = ptr[7] ? _ch_lo_lo_T_71 : ch_lo_lo_lo_27; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1187 = ptr[0] ? 8'h37 : 8'h35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1188 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_1187 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_296 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1188 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_728 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_296; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_130 = ptr[4] ? _ch_lo_lo_lo_lo_T_728 : ch_lo_lo_lo_lo_lo_275; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_459 = ptr[0] ? 8'h32 : 8'h4a; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_447 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_459; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_299 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_447; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_131 = ptr[3] ? _ch_lo_lo_lo_T_153 : ch_lo_lo_lo_lo_lo_299; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_302 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_470 : ch_lo_lo_lo_lo_lo_lo_lo_lo_30; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_132 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_120 : ch_lo_lo_lo_lo_lo_302; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_303 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_361 : ch_lo_lo_lo_lo_132; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_304 = ptr[4] ? _ch_lo_lo_lo_T_303 : ch_lo_lo_lo_lo_131; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_34 = ptr[5] ? _ch_lo_lo_lo_T_304 : ch_lo_lo_lo_lo_130; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_755 = ptr[0] ? 8'h38 : 8'h35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_756 = ptr[1] ? _ch_lo_lo_lo_lo_T_755 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_136 = ptr[2] ? _ch_lo_lo_lo_lo_T_756 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_313 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_136; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_35 = ptr[4] ? _ch_lo_lo_lo_T_313 : ch_lo_lo_lo_lo_lo_275; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_455 = ptr[0] ? 8'h36 : 8'h44; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_311 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_455; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_139 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_311; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_319 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_187 : _ch_lo_lo_lo_lo_lo_lo_T_1087; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_320 = ptr[2] ? _ch_lo_lo_lo_T_319 : _ch_lo_lo_lo_lo_lo_lo_T_115; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_36 = ptr[3] ? _ch_lo_lo_lo_T_320 : ch_lo_lo_lo_lo_139; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_83 = ptr[4] ? ch_lo_lo_lo_lo_lo_129 : ch_lo_lo_lo_36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_84 = ptr[5] ? _ch_lo_lo_T_83 : ch_lo_lo_lo_35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_4 = ptr[6] ? _ch_lo_lo_T_84 : ch_lo_lo_lo_34; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1238 = ptr[0] ? 8'h39 : 8'h35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_318 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_1238 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_146 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_318; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_148 = ptr[0] ? 8'h37 : 8'h44; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_336 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_148; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_337 = ptr[2] ? _ch_lo_lo_lo_T_336 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_338 = ptr[3] ? _ch_lo_lo_lo_T_337 : ch_lo_lo_lo_lo_146; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_40 = ptr[4] ? _ch_lo_lo_lo_T_338 : ch_lo_lo_lo_lo_lo_lo_lo_57; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_345 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_121 : _ch_lo_lo_lo_T_319; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_41 = ptr[3] ? _ch_lo_lo_lo_T_345 : _ch_lo_lo_lo_lo_lo_lo_T_116; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_95 = ptr[4] ? ch_lo_lo_lo_lo_lo_134 : ch_lo_lo_lo_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_5 = ptr[5] ? _ch_lo_lo_T_95 : ch_lo_lo_lo_40; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_359 = ptr[0] ? 8'h30 : 8'h36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_360 = ptr[1] ? _ch_lo_lo_lo_T_359 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_361 = ptr[2] ? _ch_lo_lo_lo_T_360 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_45 = ptr[3] ? _ch_lo_lo_lo_T_361 : _ch_lo_lo_lo_lo_lo_T_54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_160 = ptr[0] ? 8'h38 : 8'h44; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_47 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_160; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_103 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_47; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_104 = ptr[3] ? _ch_lo_lo_T_103 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_6 = ptr[4] ? _ch_lo_lo_T_104 : ch_lo_lo_lo_45; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_110 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : _ch_lo_lo_lo_lo_lo_lo_lo_T_274; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_111 = ptr[2] ? _ch_lo_lo_T_110 : _ch_lo_lo_lo_lo_lo_lo_T_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_7 = ptr[3] ? _ch_lo_lo_T_111 : _ch_lo_lo_lo_T_320; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_16 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_184 : ch_lo_lo_7; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_17 = ptr[5] ? _ch_lo_T_16 : ch_lo_lo_6; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_18 = ptr[6] ? _ch_lo_T_17 : ch_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_19 = ptr[7] ? _ch_lo_T_18 : ch_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_20 = ptr[8] ? _ch_lo_T_19 : ch_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_21 = ptr[9] ? _ch_lo_T_20 : ch_lo_lo_2; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_22 = ptr[10] ? _ch_lo_T_21 : ch_lo_lo_1; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo = ptr[11] ? _ch_lo_T_22 : ch_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_282 = ptr[0] ? 8'h31 : 8'h36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_166 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_282 :
    _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_666 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_166; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_330 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_666 :
    _ch_lo_lo_lo_lo_lo_lo_lo_T_211; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_169 = ptr[0] ? 8'h39 : 8'h44; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_671 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_169; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_331 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_671 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1130 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_lo_lo_lo_331; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_462 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1130 : ch_lo_lo_lo_lo_lo_lo_lo_lo_330; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1137 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : _ch_lo_lo_lo_T_240; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_463 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1137 : _ch_lo_lo_lo_T_345; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1396 = ptr[4] ? ch_lo_lo_lo_lo_lo_4 : ch_lo_lo_lo_lo_lo_lo_lo_463; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_462 = ptr[5] ? _ch_lo_lo_lo_lo_lo_lo_T_1396 : ch_lo_lo_lo_lo_lo_lo_lo_462; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_693 = ptr[0] ? 8'h32 : 8'h36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_694 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_693 :
    _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_340 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_694 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_467 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_lo_lo_lo_340; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_343 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_120 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_468 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_lo_343; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1405 = ptr[3] ? _ch_lo_lo_lo_T_320 : ch_lo_lo_lo_lo_lo_lo_lo_468; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_463 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_1405 : ch_lo_lo_lo_lo_lo_lo_lo_467; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1265 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_lo_57 : ch_lo_lo_lo_lo_lo_lo_106; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1266 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_1265 : ch_lo_lo_lo_lo_lo_lo_463; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_330 = ptr[6] ? _ch_lo_lo_lo_lo_lo_T_1266 : ch_lo_lo_lo_lo_lo_lo_462; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_304 = ptr[0] ? 8'h33 : 8'h36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_180 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_304 :
    _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_350 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_180; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1182 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_12 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1183 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1182 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_477 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1183 : ch_lo_lo_lo_lo_lo_lo_lo_lo_350; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_468 = ptr[4] ? ch_lo_lo_lo_41 : ch_lo_lo_lo_lo_lo_lo_lo_477; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1273 = ptr[0] ? 8'h34 : 8'h36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1274 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_1273 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1275 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1274 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1276 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1275 : _ch_lo_lo_lo_lo_lo_T_54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1277 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1276 : ch_lo_lo_lo_lo_lo_45; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_331 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_1277 : ch_lo_lo_lo_lo_lo_lo_468; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_488 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_68 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_8; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1453 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_488; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_473 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1453 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1284 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_68 : _ch_lo_lo_lo_lo_lo_lo_T_108; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1285 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1284 : _ch_lo_lo_lo_lo_lo_lo_T_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1286 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1285 : _ch_lo_lo_lo_T_320; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_332 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1286 : ch_lo_lo_lo_lo_lo_lo_473; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_334 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_56 : _ch_lo_lo_lo_lo_lo_lo_T_267; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_335 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_220 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_834 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_347 : _ch_lo_lo_lo_lo_lo_lo_T_1087; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_835 = ptr[2] ? _ch_lo_lo_lo_lo_T_834 : ch_lo_lo_lo_lo_lo_335; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_836 = ptr[3] ? _ch_lo_lo_lo_lo_T_835 : ch_lo_lo_lo_lo_lo_334; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_837 = ptr[4] ? _ch_lo_lo_lo_lo_T_836 : ch_lo_lo_lo_lo_lo_50; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_838 = ptr[5] ? _ch_lo_lo_lo_lo_T_837 : ch_lo_lo_lo_lo_lo_332; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_839 = ptr[6] ? _ch_lo_lo_lo_lo_T_838 : ch_lo_lo_lo_lo_lo_331; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_165 = ptr[7] ? _ch_lo_lo_lo_lo_T_839 : ch_lo_lo_lo_lo_lo_330; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_187 = ptr[0] ? 8'h44 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_741 = ptr[1] ? ch_lo_lo_lo_lo_lo_35 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_187; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_365 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_741 : _ch_lo_lo_lo_lo_lo_lo_T_276; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_497 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_320 : ch_lo_lo_lo_lo_lo_lo_lo_lo_365; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_368 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_82 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_498 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_56 : ch_lo_lo_lo_lo_lo_lo_lo_lo_368; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1484 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_120 : _ch_lo_lo_lo_lo_lo_lo_lo_T_438; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1485 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1484 : ch_lo_lo_lo_lo_lo_lo_lo_498; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_483 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_1485 : ch_lo_lo_lo_lo_lo_lo_lo_497; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_485 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_31 : _ch_lo_lo_lo_lo_lo_lo_T_297; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_486 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : 8'h36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1311 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_117 : ch_lo_lo_lo_lo_lo_lo_486; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1312 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1311 : ch_lo_lo_lo_lo_lo_lo_485; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1313 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1312 : ch_lo_lo_lo_lo_13; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_337 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_1313 : ch_lo_lo_lo_lo_lo_lo_483; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_375 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_40 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1261 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_32 : ch_lo_lo_lo_lo_lo_lo_lo_lo_68; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_507 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1261 : ch_lo_lo_lo_lo_lo_lo_lo_lo_375; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1507 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_1087 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1508 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1507 : _ch_lo_lo_lo_lo_lo_T_163; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_488 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1508 : ch_lo_lo_lo_lo_lo_lo_lo_507; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1321 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_20 : _ch_lo_lo_lo_lo_lo_lo_T_1069; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1322 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1321 : ch_lo_lo_lo_lo_lo_lo_lo_197; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_338 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1322 : ch_lo_lo_lo_lo_lo_lo_488; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1329 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_77 : ch_lo_lo_lo_lo_lo_lo_lo_lo_26; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_339 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1329 : ch_lo_lo_lo_lo_lo_lo_lo_lo_25; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1334 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_882 : _ch_lo_lo_lo_lo_lo_lo_T_220; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_340 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1334 : _ch_lo_lo_lo_lo_lo_T_185; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_849 = ptr[2] ? ch_lo_lo_lo_lo_lo_256 : _ch_lo_lo_lo_lo_T_62; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_850 = ptr[3] ? _ch_lo_lo_lo_lo_T_849 : ch_lo_lo_lo_lo_lo_340; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_851 = ptr[4] ? _ch_lo_lo_lo_lo_T_850 : ch_lo_lo_lo_lo_lo_339; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_852 = ptr[5] ? _ch_lo_lo_lo_lo_T_851 : ch_lo_lo_lo_lo_lo_338; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_166 = ptr[6] ? _ch_lo_lo_lo_lo_T_852 : ch_lo_lo_lo_lo_lo_337; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_380 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_96 : _ch_lo_lo_lo_lo_lo_lo_lo_T_470; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_517 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41 : ch_lo_lo_lo_lo_lo_lo_lo_lo_380; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_518 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_5 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1538 = ptr[2] ? ch_lo_lo_lo_lo_lo_33 : ch_lo_lo_lo_lo_lo_lo_lo_518; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_498 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1538 : ch_lo_lo_lo_lo_lo_lo_lo_517; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1543 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_374; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_499 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1543 : _ch_lo_lo_lo_lo_T_76; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1347 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_203 : ch_lo_lo_lo_lo_lo_lo_499; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_343 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1347 : ch_lo_lo_lo_lo_lo_lo_498; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1559 = ptr[0] ? 8'h38 : 8'h36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_505 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_1559 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_345 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_505; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_347 = ptr[0] ? 8'h35 : 8'h43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_860 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_347; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_861 = ptr[2] ? _ch_lo_lo_lo_lo_T_860 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_862 = ptr[3] ? _ch_lo_lo_lo_lo_T_861 : ch_lo_lo_lo_lo_lo_345; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_863 = ptr[4] ? _ch_lo_lo_lo_lo_T_862 : ch_lo_lo_lo_lo_lo_lo_lo_57; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_167 = ptr[5] ? _ch_lo_lo_lo_lo_T_863 : ch_lo_lo_lo_lo_lo_343; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_168 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_159 : ch_lo_lo_lo_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_877 = ptr[0] ? 8'h39 : 8'h36; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_878 = ptr[1] ? _ch_lo_lo_lo_lo_T_877 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_879 = ptr[2] ? _ch_lo_lo_lo_lo_T_878 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_169 = ptr[3] ? _ch_lo_lo_lo_lo_T_879 : ch_lo_lo_lo_lo_lo_lo_lo_lo_146; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_357 = ptr[0] ? 8'h36 : 8'h43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_171 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_357; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_396 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_171; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_397 = ptr[3] ? _ch_lo_lo_lo_T_396 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_398 = ptr[4] ? _ch_lo_lo_lo_T_397 : ch_lo_lo_lo_lo_169; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_399 = ptr[5] ? _ch_lo_lo_lo_T_398 : ch_lo_lo_lo_lo_168; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_400 = ptr[6] ? _ch_lo_lo_lo_T_399 : ch_lo_lo_lo_lo_167; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_401 = ptr[7] ? _ch_lo_lo_lo_T_400 : ch_lo_lo_lo_lo_166; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_55 = ptr[8] ? _ch_lo_lo_lo_T_401 : ch_lo_lo_lo_lo_165; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_532 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_257 : _ch_lo_lo_lo_T_320; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_518 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_184 : ch_lo_lo_lo_lo_lo_lo_lo_532; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1327 = ptr[0] ? 8'h30 : 8'h37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_537 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1327 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1597 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_537; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_519 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1597 : _ch_lo_lo_lo_lo_lo_lo_lo_T_409; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_540 = ptr[0] ? 8'h37 : 8'h43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1602 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_540; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_520 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1602 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1403 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_lo_520; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1404 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1403 : ch_lo_lo_lo_lo_lo_lo_519; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_358 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_1404 : ch_lo_lo_lo_lo_lo_lo_518; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1613 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : _ch_lo_lo_T_110; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_523 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1613 : _ch_lo_lo_lo_T_345; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_359 = ptr[4] ? _ch_lo_lo_lo_lo_T_92 : ch_lo_lo_lo_lo_lo_lo_523; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1626 = ptr[0] ? 8'h31 : 8'h37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1627 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_1626 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_527 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1627 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_360 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_lo_527; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_551 = ptr[0] ? 8'h38 : 8'h43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_530 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_lo_551; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_361 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_530; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_899 = ptr[3] ? _ch_lo_lo_lo_T_320 : ch_lo_lo_lo_lo_lo_361; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_900 = ptr[4] ? _ch_lo_lo_lo_lo_T_899 : ch_lo_lo_lo_lo_lo_360; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_901 = ptr[5] ? _ch_lo_lo_lo_lo_T_900 : ch_lo_lo_lo_lo_lo_359; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_173 = ptr[6] ? _ch_lo_lo_lo_lo_T_901 : ch_lo_lo_lo_lo_lo_358; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_552 = ptr[2] ? _ch_lo_lo_lo_T_240 : _ch_lo_lo_lo_lo_lo_lo_T_121; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_533 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_203 : ch_lo_lo_lo_lo_lo_lo_lo_552; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_364 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_lo_131 : ch_lo_lo_lo_lo_lo_lo_533; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1370 = ptr[0] ? 8'h32 : 8'h37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_558 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1370 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_537 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_558; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_539 = ptr[0] ? 8'h39 : 8'h43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1444 = ptr[1] ? 8'h20 : ch_lo_lo_lo_lo_lo_lo_539; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1445 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1444 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_365 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1445 : ch_lo_lo_lo_lo_lo_lo_537; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_912 = ptr[4] ? ch_lo_lo_lo_41 : ch_lo_lo_lo_lo_lo_365; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_174 = ptr[5] ? _ch_lo_lo_lo_lo_T_912 : ch_lo_lo_lo_lo_lo_364; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_918 = ptr[0] ? 8'h33 : 8'h37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_919 = ptr[1] ? _ch_lo_lo_lo_lo_T_918 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_920 = ptr[2] ? _ch_lo_lo_lo_lo_T_919 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_921 = ptr[3] ? _ch_lo_lo_lo_lo_T_920 : ch_lo_lo_lo_lo_lo_lo_lo_lo_146; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_175 = ptr[4] ? _ch_lo_lo_lo_lo_T_921 : ch_lo_lo_lo_lo_lo_100; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_374 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_120 : ch_lo_lo_lo_lo_lo_lo_lo_60; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_928 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_374; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_176 = ptr[3] ? _ch_lo_lo_lo_lo_T_928 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_413 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_105 : _ch_lo_lo_lo_T_320; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_414 = ptr[4] ? _ch_lo_lo_lo_T_413 : ch_lo_lo_lo_lo_176; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_415 = ptr[5] ? _ch_lo_lo_lo_T_414 : ch_lo_lo_lo_lo_175; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_416 = ptr[6] ? _ch_lo_lo_lo_T_415 : ch_lo_lo_lo_lo_174; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_56 = ptr[7] ? _ch_lo_lo_lo_T_416 : ch_lo_lo_lo_lo_173; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1701 = ptr[0] ? 8'h34 : 8'h37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_555 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_1701 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1492 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_555; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1493 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1492 : _ch_lo_lo_lo_lo_lo_lo_lo_T_409; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_379 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1493 : _ch_lo_lo_lo_lo_lo_lo_T_184; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1707 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_12 : ch_lo_lo_lo_lo_lo_lo_lo_60; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_557 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1707 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_380 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_lo_557; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_946 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_335 : _ch_lo_lo_lo_lo_lo_T_1284; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_947 = ptr[3] ? _ch_lo_lo_lo_lo_T_946 : _ch_lo_lo_lo_T_345; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_948 = ptr[4] ? _ch_lo_lo_lo_lo_T_947 : ch_lo_lo_lo_lo_lo_380; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_180 = ptr[5] ? _ch_lo_lo_lo_lo_T_948 : ch_lo_lo_lo_lo_lo_379; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1516 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_127 : ch_lo_lo_lo_lo_lo_lo_lo_104; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_384 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1516 : _ch_lo_lo_lo_lo_lo_lo_T_262; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1521 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_102 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_385 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1521 : ch_lo_lo_lo_lo_lo_lo_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_956 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_276 : _ch_lo_lo_lo_lo_T_834; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_957 = ptr[3] ? _ch_lo_lo_lo_lo_T_956 : ch_lo_lo_lo_lo_lo_385; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_181 = ptr[4] ? _ch_lo_lo_lo_lo_T_957 : ch_lo_lo_lo_lo_lo_384; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_569 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_335 : ch_lo_lo_lo_lo_lo_lo_388; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_388 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_138 : ch_lo_lo_lo_lo_lo_lo_569; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_964 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_368 : ch_lo_lo_lo_lo_lo_lo_61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_182 = ptr[3] ? _ch_lo_lo_lo_lo_T_964 : ch_lo_lo_lo_lo_lo_388; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_183 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_438 : _ch_lo_lo_lo_lo_lo_lo_lo_T_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_427 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_111 : ch_lo_lo_lo_lo_183; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_428 = ptr[4] ? _ch_lo_lo_lo_T_427 : ch_lo_lo_lo_lo_182; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_429 = ptr[5] ? _ch_lo_lo_lo_T_428 : ch_lo_lo_lo_lo_181; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_57 = ptr[6] ? _ch_lo_lo_lo_T_429 : ch_lo_lo_lo_lo_180; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1546 = ptr[2] ? ch_lo_lo_lo_lo_lo_61 : ch_lo_lo_lo_lo_lo_lo_lo_114; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_394 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1546 : _ch_lo_lo_lo_lo_lo_lo_T_292; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_577 = ptr[0] ? 8'h36 : 8'h37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1551 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : ch_lo_lo_lo_lo_lo_lo_577; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_395 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1551 : ch_lo_lo_lo_lo_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_980 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_60 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_981 = ptr[2] ? _ch_lo_lo_lo_lo_T_980 : ch_lo_lo_lo_lo_lo_lo_lo_117; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_982 = ptr[3] ? _ch_lo_lo_lo_lo_T_981 : ch_lo_lo_lo_lo_lo_395; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_186 = ptr[4] ? _ch_lo_lo_lo_lo_T_982 : ch_lo_lo_lo_lo_lo_394; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_579 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_32 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_398 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_163 : ch_lo_lo_lo_lo_lo_lo_579; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_989 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_169 : _ch_lo_lo_lo_lo_lo_lo_T_1507; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_187 = ptr[3] ? _ch_lo_lo_lo_lo_T_989 : ch_lo_lo_lo_lo_lo_398; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_188 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1069 : ch_lo_lo_lo_lo_lo_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_439 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_74 : ch_lo_lo_lo_lo_188; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_440 = ptr[4] ? _ch_lo_lo_lo_T_439 : ch_lo_lo_lo_lo_187; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_58 = ptr[5] ? _ch_lo_lo_lo_T_440 : ch_lo_lo_lo_lo_186; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1005 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_185 : _ch_lo_lo_lo_lo_lo_lo_T_546; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_191 = ptr[3] ? _ch_lo_lo_lo_lo_T_1005 : _ch_lo_lo_lo_lo_lo_T_180; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_407 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_882 : ch_lo_lo_lo_lo_lo_lo_lo_lo_102; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_192 = ptr[2] ? _ch_lo_lo_lo_lo_T_62 : ch_lo_lo_lo_lo_lo_407; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_447 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_96 : ch_lo_lo_lo_lo_lo_35; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_448 = ptr[2] ? _ch_lo_lo_lo_T_447 : ch_lo_lo_lo_lo_lo_256; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_449 = ptr[3] ? _ch_lo_lo_lo_T_448 : ch_lo_lo_lo_lo_192; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_59 = ptr[4] ? _ch_lo_lo_lo_T_449 : ch_lo_lo_lo_lo_191; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_195 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_518 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_60 = ptr[3] ? ch_lo_lo_lo_lo_6 : ch_lo_lo_lo_lo_195; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_61 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_9 : _ch_lo_lo_lo_lo_lo_lo_T_1543; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_134 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_22 : ch_lo_lo_lo_61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_135 = ptr[4] ? _ch_lo_lo_T_134 : ch_lo_lo_lo_60; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_136 = ptr[5] ? _ch_lo_lo_T_135 : ch_lo_lo_lo_59; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_137 = ptr[6] ? _ch_lo_lo_T_136 : ch_lo_lo_lo_58; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_138 = ptr[7] ? _ch_lo_lo_T_137 : ch_lo_lo_lo_57; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_139 = ptr[8] ? _ch_lo_lo_T_138 : ch_lo_lo_lo_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_11 = ptr[9] ? _ch_lo_lo_T_139 : ch_lo_lo_lo_55; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1420 = ptr[0] ? 8'h38 : 8'h37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1421 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1420 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1422 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1421 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_588 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1422 : ch_lo_lo_lo_lo_lo_lo_lo_lo_146; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_419 = ptr[0] ? 8'h31 : 8'h46; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_590 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_292 : ch_lo_lo_lo_lo_lo_lo_lo_lo_419; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1771 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_590; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1772 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1771 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_588 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_1772 : ch_lo_lo_lo_lo_lo_lo_lo_588; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1436 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_187 : _ch_lo_lo_lo_lo_lo_lo_T_279; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_592 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1436 : _ch_lo_lo_lo_lo_lo_lo_T_115; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_589 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_387 : ch_lo_lo_lo_lo_lo_lo_lo_592; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1600 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_184 : ch_lo_lo_lo_lo_lo_lo_589; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_414 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_1600 : ch_lo_lo_lo_lo_lo_lo_588; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1453 = ptr[0] ? 8'h39 : 8'h37; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_599 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1453 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1795 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_599; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_593 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1795 : _ch_lo_lo_lo_lo_lo_lo_lo_T_211; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_602 = ptr[0] ? 8'h31 : 8'h47; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1800 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_292 : ch_lo_lo_lo_lo_lo_lo_lo_602; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_594 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1800 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1609 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_lo_594; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_415 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1609 : ch_lo_lo_lo_lo_lo_lo_593; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_597 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_121 : _ch_lo_lo_lo_lo_lo_lo_lo_T_1436; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_416 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_243 : ch_lo_lo_lo_lo_lo_lo_597; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1040 = ptr[4] ? ch_lo_lo_lo_lo_lo_4 : ch_lo_lo_lo_lo_lo_416; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1041 = ptr[5] ? _ch_lo_lo_lo_lo_T_1040 : ch_lo_lo_lo_lo_lo_415; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_201 = ptr[6] ? _ch_lo_lo_lo_lo_T_1041 : ch_lo_lo_lo_lo_lo_414; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1469 = ptr[0] ? 8'h30 : 8'h38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1470 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1469 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_608 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1470 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_603 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_lo_lo_608; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_432 = ptr[0] ? 8'h31 : 8'h48; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_611 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_292 : ch_lo_lo_lo_lo_lo_lo_lo_lo_432; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_604 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_611; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1634 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_592 : ch_lo_lo_lo_lo_lo_lo_604; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_420 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1634 : ch_lo_lo_lo_lo_lo_lo_603; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_421 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_203 : _ch_lo_lo_T_111; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1052 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_lo_57 : ch_lo_lo_lo_lo_lo_421; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_202 = ptr[5] ? _ch_lo_lo_lo_lo_T_1052 : ch_lo_lo_lo_lo_lo_420; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1488 = ptr[0] ? 8'h31 : 8'h38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_618 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1488 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_613 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_lo_lo_618; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_615 = ptr[0] ? 8'h31 : 8'h4a; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1656 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_292 : ch_lo_lo_lo_lo_lo_lo_615; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1657 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1656 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_425 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1657 : ch_lo_lo_lo_lo_lo_lo_613; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1061 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_597 : _ch_lo_lo_lo_lo_lo_lo_T_116; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_203 = ptr[4] ? _ch_lo_lo_lo_lo_T_1061 : ch_lo_lo_lo_lo_lo_425; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_204 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_22 : _ch_lo_lo_lo_lo_lo_lo_lo_T_1137; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_474 = ptr[0] ? 8'h32 : 8'h38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_475 = ptr[1] ? _ch_lo_lo_lo_T_474 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_476 = ptr[2] ? _ch_lo_lo_lo_T_475 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_477 = ptr[3] ? _ch_lo_lo_lo_T_476 : _ch_lo_lo_lo_lo_lo_T_54; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_478 = ptr[4] ? _ch_lo_lo_lo_T_477 : ch_lo_lo_lo_lo_204; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_479 = ptr[5] ? _ch_lo_lo_lo_T_478 : ch_lo_lo_lo_lo_203; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_480 = ptr[6] ? _ch_lo_lo_lo_T_479 : ch_lo_lo_lo_lo_202; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_64 = ptr[7] ? _ch_lo_lo_lo_T_480 : ch_lo_lo_lo_lo_201; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_437 = ptr[0] ? 8'h31 : 8'h4b; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_624 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_292 : ch_lo_lo_lo_lo_lo_lo_lo_lo_437; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1875 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_624; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_623 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_1875 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1689 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_165 : ch_lo_lo_lo_lo_lo_lo_lo_592; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_435 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1689 : ch_lo_lo_lo_lo_lo_lo_623; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1704 = ptr[0] ? 8'h33 : 8'h38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_438 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_1704 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1086 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_438; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1087 = ptr[3] ? _ch_lo_lo_lo_lo_T_1086 : _ch_lo_lo_lo_lo_lo_lo_lo_T_211; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1088 = ptr[4] ? _ch_lo_lo_lo_lo_T_1087 : _ch_lo_lo_lo_lo_lo_lo_T_184; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_208 = ptr[5] ? _ch_lo_lo_lo_lo_T_1088 : ch_lo_lo_lo_lo_lo_435; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_634 = ptr[0] ? 8'h31 : 8'h4c; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_1903 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_292 : ch_lo_lo_lo_lo_lo_lo_lo_634; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_633 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_1903 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_440 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_lo_lo_633; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1097 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_114 : ch_lo_lo_lo_lo_lo_lo_597; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_209 = ptr[4] ? _ch_lo_lo_lo_lo_T_1097 : ch_lo_lo_lo_lo_lo_440; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1108 = ptr[0] ? 8'h34 : 8'h38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1109 = ptr[1] ? _ch_lo_lo_lo_lo_T_1108 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_211 = ptr[2] ? _ch_lo_lo_lo_lo_T_1109 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_491 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_211; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_492 = ptr[4] ? _ch_lo_lo_lo_T_491 : ch_lo_lo_lo_lo_lo_4; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_493 = ptr[5] ? _ch_lo_lo_lo_T_492 : ch_lo_lo_lo_lo_209; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_65 = ptr[6] ? _ch_lo_lo_lo_T_493 : ch_lo_lo_lo_lo_208; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_638 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_68 : _ch_lo_lo_lo_lo_lo_lo_T_730; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_643 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_lo_lo_638; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_450 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_592 : ch_lo_lo_lo_lo_lo_lo_643; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1122 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_124 : _ch_lo_lo_lo_lo_lo_T_1285; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_214 = ptr[4] ? _ch_lo_lo_lo_lo_T_1122 : ch_lo_lo_lo_lo_lo_450; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_215 = ptr[3] ? ch_lo_lo_lo_lo_lo_334 : _ch_lo_lo_lo_lo_lo_T_304; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1763 = ptr[0] ? 8'h38 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_457 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_1763 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_216 = ptr[2] ? _ch_lo_lo_lo_lo_T_834 : ch_lo_lo_lo_lo_lo_457; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_501 = ptr[1] ? ch_lo_lo_lo_lo_lo_35 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_49; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_502 = ptr[2] ? _ch_lo_lo_lo_T_501 : _ch_lo_lo_lo_lo_lo_lo_T_276; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_503 = ptr[3] ? _ch_lo_lo_lo_T_502 : ch_lo_lo_lo_lo_216; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_504 = ptr[4] ? _ch_lo_lo_lo_T_503 : ch_lo_lo_lo_lo_215; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_66 = ptr[5] ? _ch_lo_lo_lo_T_504 : ch_lo_lo_lo_lo_214; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_461 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_82 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1145 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_56 : ch_lo_lo_lo_lo_lo_461; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_219 = ptr[3] ? _ch_lo_lo_lo_lo_T_1145 : _ch_lo_lo_lo_lo_lo_T_320; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_513 = ptr[3] ? ch_lo_lo_lo_lo_lo_58 : _ch_lo_lo_lo_lo_lo_lo_T_1484; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_67 = ptr[4] ? _ch_lo_lo_lo_T_513 : ch_lo_lo_lo_lo_219; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_68 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_485 : _ch_lo_lo_lo_lo_T_135; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_469 = ptr[0] ? 8'h36 : 8'h38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_226 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : ch_lo_lo_lo_lo_lo_469; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_69 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_117 : ch_lo_lo_lo_lo_226; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_528 = ptr[0] ? 8'h31 : 8'h4e; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_70 = ptr[1] ? _ch_lo_lo_lo_T_528 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_151 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1261 : ch_lo_lo_lo_70; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_152 = ptr[3] ? _ch_lo_lo_T_151 : ch_lo_lo_lo_69; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_153 = ptr[4] ? _ch_lo_lo_T_152 : ch_lo_lo_lo_68; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_154 = ptr[5] ? _ch_lo_lo_T_153 : ch_lo_lo_lo_67; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_155 = ptr[6] ? _ch_lo_lo_T_154 : ch_lo_lo_lo_66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_156 = ptr[7] ? _ch_lo_lo_T_155 : ch_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_12 = ptr[8] ? _ch_lo_lo_T_156 : ch_lo_lo_lo_64; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1532 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_279 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_644 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1532 : _ch_lo_lo_lo_lo_lo_T_163; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_658 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_197 : ch_lo_lo_lo_lo_lo_lo_lo_644; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1794 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_25 : _ch_lo_lo_lo_lo_lo_T_1321; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_470 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1794 : ch_lo_lo_lo_lo_lo_lo_658; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1800 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_882 : _ch_lo_lo_lo_lo_lo_T_1763; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1801 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1800 : _ch_lo_lo_lo_lo_lo_T_185; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_471 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_1801 : _ch_lo_lo_lo_lo_lo_T_1329; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1806 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66 : _ch_lo_lo_lo_lo_lo_lo_T_275; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_472 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1806 : _ch_lo_lo_lo_lo_T_62; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_473 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_96 : 8'h31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1177 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41 : ch_lo_lo_lo_lo_lo_473; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1178 = ptr[3] ? _ch_lo_lo_lo_lo_T_1177 : ch_lo_lo_lo_lo_lo_472; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1179 = ptr[4] ? _ch_lo_lo_lo_lo_T_1178 : ch_lo_lo_lo_lo_lo_471; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_229 = ptr[5] ? _ch_lo_lo_lo_lo_T_1179 : ch_lo_lo_lo_lo_lo_470; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_654 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_11 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_668 = ptr[2] ? ch_lo_lo_lo_lo_lo_33 : ch_lo_lo_lo_lo_lo_lo_lo_654; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_475 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_499 : ch_lo_lo_lo_lo_lo_lo_668; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_230 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_184 : ch_lo_lo_lo_lo_lo_475; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_480 = ptr[1] ? 8'h38 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1195 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_480; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_231 = ptr[3] ? _ch_lo_lo_lo_lo_T_1195 : _ch_lo_lo_lo_lo_lo_lo_lo_T_211; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1200 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 : ch_lo_lo_lo_lo_lo_lo_lo_lo_419; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_232 = ptr[2] ? _ch_lo_lo_lo_lo_T_1200 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_540 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_232; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_541 = ptr[4] ? _ch_lo_lo_lo_T_540 : ch_lo_lo_lo_lo_231; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_542 = ptr[5] ? _ch_lo_lo_lo_T_541 : ch_lo_lo_lo_lo_230; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_72 = ptr[6] ? _ch_lo_lo_lo_T_542 : ch_lo_lo_lo_lo_229; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_485 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_62 : ch_lo_lo_lo_lo_lo_lo_597; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_235 = ptr[4] ? _ch_lo_lo_lo_lo_T_92 : ch_lo_lo_lo_lo_lo_485; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1860 = ptr[0] ? 8'h39 : 8'h38; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1861 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_1860 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_489 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_1861 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_236 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_lo_489; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_492 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 : ch_lo_lo_lo_lo_lo_lo_lo_602; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_237 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_492; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_552 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_592 : ch_lo_lo_lo_lo_237; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_553 = ptr[4] ? _ch_lo_lo_lo_T_552 : ch_lo_lo_lo_lo_236; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_73 = ptr[5] ? _ch_lo_lo_lo_T_553 : ch_lo_lo_lo_lo_235; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_74 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_lo_131 : ch_lo_lo_lo_lo_lo_90; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1887 = ptr[0] ? 8'h30 : 8'h39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_501 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_1887 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_244 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_lo_501; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_568 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 : ch_lo_lo_lo_lo_lo_lo_lo_lo_432; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_569 = ptr[2] ? _ch_lo_lo_lo_T_568 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_75 = ptr[3] ? _ch_lo_lo_lo_T_569 : ch_lo_lo_lo_lo_244; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_169 = ptr[4] ? _ch_lo_lo_lo_lo_T_1061 : ch_lo_lo_lo_75; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_170 = ptr[5] ? _ch_lo_lo_T_169 : ch_lo_lo_lo_74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_171 = ptr[6] ? _ch_lo_lo_T_170 : ch_lo_lo_lo_73; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_13 = ptr[7] ? _ch_lo_lo_T_171 : ch_lo_lo_lo_72; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_505 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_22 : _ch_lo_lo_lo_lo_lo_lo_T_1613; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1265 = ptr[0] ? 8'h31 : 8'h39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1266 = ptr[1] ? _ch_lo_lo_lo_lo_T_1265 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1267 = ptr[2] ? _ch_lo_lo_lo_lo_T_1266 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1268 = ptr[3] ? _ch_lo_lo_lo_lo_T_1267 : ch_lo_lo_lo_lo_lo_lo_lo_lo_146; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_250 = ptr[4] ? _ch_lo_lo_lo_lo_T_1268 : ch_lo_lo_lo_lo_lo_505; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_510 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 : ch_lo_lo_lo_lo_lo_lo_615; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1275 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_510; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_251 = ptr[3] ? _ch_lo_lo_lo_lo_T_1275 : _ch_lo_lo_lo_lo_T_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_588 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_552 : ch_lo_lo_lo_lo_lo_lo_lo_592; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_589 = ptr[4] ? _ch_lo_lo_lo_T_588 : ch_lo_lo_lo_lo_251; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_79 = ptr[5] ? _ch_lo_lo_lo_T_589 : ch_lo_lo_lo_lo_250; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1299 = ptr[0] ? 8'h32 : 8'h39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_257 = ptr[1] ? _ch_lo_lo_lo_lo_T_1299 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_597 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_257; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_598 = ptr[3] ? _ch_lo_lo_lo_T_597 : _ch_lo_lo_lo_lo_lo_lo_lo_T_409; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_80 = ptr[4] ? _ch_lo_lo_lo_T_598 : _ch_lo_lo_lo_lo_lo_lo_T_184; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1305 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 : ch_lo_lo_lo_lo_lo_lo_lo_lo_437; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_259 = ptr[2] ? _ch_lo_lo_lo_lo_T_1305 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_81 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_116 : ch_lo_lo_lo_lo_259; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_182 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_207 : ch_lo_lo_lo_lo_lo_lo_597; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_183 = ptr[4] ? _ch_lo_lo_T_182 : ch_lo_lo_lo_81; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_184 = ptr[5] ? _ch_lo_lo_T_183 : ch_lo_lo_lo_80; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_14 = ptr[6] ? _ch_lo_lo_T_184 : ch_lo_lo_lo_79; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1325 = ptr[0] ? 8'h33 : 8'h39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1326 = ptr[1] ? _ch_lo_lo_lo_lo_T_1325 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_266 = ptr[2] ? _ch_lo_lo_lo_lo_T_1326 : _ch_lo_lo_lo_lo_lo_lo_T_105; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_623 = ptr[3] ? _ch_lo_lo_lo_lo_T_11 : ch_lo_lo_lo_lo_266; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_85 = ptr[4] ? _ch_lo_lo_lo_T_623 : _ch_lo_lo_lo_lo_T_92; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_531 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 : ch_lo_lo_lo_lo_lo_lo_lo_634; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_269 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_74 : ch_lo_lo_lo_lo_lo_531; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_86 = ptr[3] ? ch_lo_lo_lo_lo_lo_lo_lo_592 : ch_lo_lo_lo_lo_269; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_195 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_lo_91 : ch_lo_lo_lo_86; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_15 = ptr[5] ? _ch_lo_lo_T_195 : ch_lo_lo_lo_85; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1356 = ptr[0] ? 8'h34 : 8'h39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_278 = ptr[1] ? _ch_lo_lo_lo_lo_T_1356 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_91 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_7 : ch_lo_lo_lo_lo_278; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_202 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_43 : _ch_lo_lo_lo_lo_lo_lo_T_730; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_203 = ptr[2] ? _ch_lo_lo_T_202 : ch_lo_lo_lo_lo_lo_lo_lo_lo_65; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_T_204 = ptr[3] ? _ch_lo_lo_T_203 : ch_lo_lo_lo_91; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_16 = ptr[4] ? _ch_lo_lo_T_204 : ch_lo_lo_lo_lo_lo_lo_lo_131; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_37 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_262 : _ch_lo_lo_lo_lo_T_946; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_38 = ptr[4] ? _ch_lo_T_37 : _ch_lo_lo_lo_lo_T_1061; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_39 = ptr[5] ? _ch_lo_T_38 : ch_lo_lo_16; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_40 = ptr[6] ? _ch_lo_T_39 : ch_lo_lo_15; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_41 = ptr[7] ? _ch_lo_T_40 : ch_lo_lo_14; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_42 = ptr[8] ? _ch_lo_T_41 : ch_lo_lo_13; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_T_43 = ptr[9] ? _ch_lo_T_42 : ch_lo_lo_12; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_1 = ptr[10] ? _ch_lo_T_43 : ch_lo_lo_11; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1577 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_78 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1578 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1577 : ch_lo_lo_lo_lo_lo_lo_56; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_672 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1578 : _ch_lo_lo_lo_lo_lo_T_1516; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_674 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_470 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_66
    ; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_2065 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_138 : ch_lo_lo_lo_lo_lo_lo_lo_674; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_2066 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_2065 : _ch_lo_lo_lo_lo_T_956; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_714 = ptr[4] ? _ch_lo_lo_lo_lo_lo_lo_T_2066 : ch_lo_lo_lo_lo_lo_lo_lo_672; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_676 = ptr[2] ? ch_lo_lo_lo_lo_lo_461 : ch_lo_lo_lo_lo_lo_lo_61; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_715 = ptr[3] ? ch_lo_lo_lo_lo_183 : ch_lo_lo_lo_lo_lo_lo_lo_676; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1978 = ptr[4] ? ch_lo_lo_lo_lo_lo_lo_64 : ch_lo_lo_lo_lo_lo_lo_715; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_540 = ptr[5] ? _ch_lo_lo_lo_lo_lo_T_1978 : ch_lo_lo_lo_lo_lo_lo_714; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_684 = ptr[0] ? 8'h36 : 8'h39; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_2088 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_9 : ch_lo_lo_lo_lo_lo_lo_lo_684; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_2089 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_2088 : ch_lo_lo_lo_lo_lo_lo_lo_31; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_719 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_2089 : _ch_lo_lo_lo_lo_lo_T_1546; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_2094 = ptr[1] ? ch_lo_lo_lo_lo_lo_117 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_3; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_720 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_2094 : ch_lo_lo_lo_lo_lo_lo_lo_117; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_1987 = ptr[3] ? ch_lo_lo_lo_lo_lo_398 : ch_lo_lo_lo_lo_lo_lo_720; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_541 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_1987 : ch_lo_lo_lo_lo_lo_lo_719; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_723 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_169 : _ch_lo_lo_lo_lo_lo_lo_lo_T_1532; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_542 = ptr[3] ? ch_lo_lo_lo_lo_188 : ch_lo_lo_lo_lo_lo_lo_723; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1376 = ptr[4] ? ch_lo_lo_lo_lo_lo_26 : ch_lo_lo_lo_lo_lo_542; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1377 = ptr[5] ? _ch_lo_lo_lo_lo_T_1376 : ch_lo_lo_lo_lo_lo_541; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_285 = ptr[6] ? _ch_lo_lo_lo_lo_T_1377 : ch_lo_lo_lo_lo_lo_540; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_693 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_882 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_78; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_2119 = ptr[2] ? _ch_lo_lo_lo_lo_T_62 : ch_lo_lo_lo_lo_lo_lo_lo_693; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_729 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_2119 : _ch_lo_lo_lo_lo_T_1005; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_2124 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_96 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_335; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_730 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_2124 : _ch_lo_lo_lo_lo_lo_T_1806; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_2011 = ptr[2] ? ch_lo_lo_lo_lo_lo_lo_lo_654 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_41; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_2012 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_2011 : ch_lo_lo_lo_lo_lo_lo_730; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_546 = ptr[4] ? _ch_lo_lo_lo_lo_lo_T_2012 : ch_lo_lo_lo_lo_lo_lo_729; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_547 = ptr[3] ? ch_lo_lo_lo_61 : ch_lo_lo_lo_lo_6; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1388 = ptr[4] ? _ch_lo_lo_lo_lo_T_92 : ch_lo_lo_lo_lo_lo_547; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_286 = ptr[5] ? _ch_lo_lo_lo_lo_T_1388 : ch_lo_lo_lo_lo_lo_546; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_702 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_146 : ch_lo_lo_lo_lo_lo_lo_lo_44; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_2147 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_16 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_23; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_739 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_2147 : ch_lo_lo_lo_lo_lo_lo_lo_702; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_2034 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_126 : _ch_lo_lo_lo_lo_lo_lo_lo_T_84; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_2035 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_2034 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_15; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_551 = ptr[3] ? _ch_lo_lo_lo_lo_lo_T_2035 : ch_lo_lo_lo_lo_lo_lo_739; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_705 = ptr[0] ? 8'hd : 8'h57; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_742 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_44 : ch_lo_lo_lo_lo_lo_lo_lo_705; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_2040 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_23 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_146; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_552 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_2040 : ch_lo_lo_lo_lo_lo_lo_742; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_553 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_6 :
    _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_16; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1395 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_84 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1396 = ptr[2] ? _ch_lo_lo_lo_lo_T_1395 : ch_lo_lo_lo_lo_lo_553; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1397 = ptr[3] ? _ch_lo_lo_lo_lo_T_1396 : ch_lo_lo_lo_lo_lo_552; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_287 = ptr[4] ? _ch_lo_lo_lo_lo_T_1397 : ch_lo_lo_lo_lo_lo_551; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_2048 = ptr[0] ? 8'h73 : 8'h0; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_T_2049 = ptr[1] ? _ch_lo_lo_lo_lo_lo_T_2048 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_555 = ptr[2] ? _ch_lo_lo_lo_lo_lo_T_2049 : _ch_lo_lo_lo_lo_lo_lo_T_74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_556 = ptr[1] ? 8'h70 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_5; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1402 = ptr[0] ? 8'h3a : 8'h67; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1403 = ptr[1] ? _ch_lo_lo_lo_lo_T_1402 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_T_29; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1404 = ptr[2] ? _ch_lo_lo_lo_lo_T_1403 : ch_lo_lo_lo_lo_lo_556; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_288 = ptr[3] ? _ch_lo_lo_lo_lo_T_1404 : ch_lo_lo_lo_lo_lo_555; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_748 = ptr[0] ? 8'h65 : 8'h20; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_558 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_65 : ch_lo_lo_lo_lo_lo_lo_748; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_T_1409 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_6 : ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_14; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_289 = ptr[2] ? _ch_lo_lo_lo_lo_T_1409 : ch_lo_lo_lo_lo_lo_558; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_290 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_32 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_679 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_47 : _ch_lo_lo_lo_lo_lo_lo_T_73; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_680 = ptr[2] ? _ch_lo_lo_lo_T_679 : ch_lo_lo_lo_lo_290; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_681 = ptr[3] ? _ch_lo_lo_lo_T_680 : ch_lo_lo_lo_lo_289; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_682 = ptr[4] ? _ch_lo_lo_lo_T_681 : ch_lo_lo_lo_lo_288; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_683 = ptr[5] ? _ch_lo_lo_lo_T_682 : ch_lo_lo_lo_lo_287; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_T_684 = ptr[6] ? _ch_lo_lo_lo_T_683 : ch_lo_lo_lo_lo_286; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_100 = ptr[7] ? _ch_lo_lo_lo_T_684 : ch_lo_lo_lo_lo_285; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_lo_471 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_T_108 : _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_109; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1653 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_lo_T_52 :
    ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_7; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_707 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1653 : ch_lo_lo_lo_lo_lo_lo_lo_lo_471; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_lo_T_1656 = ptr[0] ? 8'h75 : 8'h74; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_708 = ptr[1] ? _ch_lo_lo_lo_lo_lo_lo_lo_T_1656 : _ch_lo_lo_lo_lo_lo_lo_lo_T_24; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_lo_709 = ptr[0] ? 8'h6e : 8'h72; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_2168 = ptr[1] ? ch_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo_lo :
    ch_lo_lo_lo_lo_lo_lo_lo_709; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_lo_lo_lo_lo_lo_lo_T_2169 = ptr[2] ? _ch_lo_lo_lo_lo_lo_lo_T_2168 : ch_lo_lo_lo_lo_lo_lo_lo_708; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_lo_lo_lo_749 = ptr[3] ? _ch_lo_lo_lo_lo_lo_lo_T_2169 : ch_lo_lo_lo_lo_lo_lo_lo_707; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_lo_lo_101 = ptr[4] ? 8'h0 : ch_lo_lo_lo_lo_lo_lo_749; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch_lo_2 = ptr[8] ? ch_lo_lo_lo_101 : ch_lo_lo_lo_100; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] _ch_T_2 = ptr[11] ? ch_lo_2 : ch_lo_1; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [7:0] ch = ptr[12] ? _ch_T_2 : ch_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  wire [12:0] _ptr_T_1 = ptr + 13'h1; // @[src/main/scala/rv32i/PinTest.scala 80:81]
  wire [12:0] _GEN_0 = tx_io_ready ? _ptr_T_1 : ptr; // @[src/main/scala/rv32i/PinTest.scala 74:25 80:{68,74}]
  wire  _GEN_1 = ch == 8'h0 ? 1'h0 : printing; // @[src/main/scala/rv32i/PinTest.scala 80:22 75:25 80:33]
  wire  _GEN_3 = printing ? _GEN_1 : printing; // @[src/main/scala/rv32i/PinTest.scala 79:18 75:25]
  reg [6:0] pending; // @[src/main/scala/rv32i/PinTest.scala 83:27]
  reg  hasPending; // @[src/main/scala/rv32i/PinTest.scala 84:27]
  wire  _T_1 = ~printing; // @[src/main/scala/rv32i/PinTest.scala 86:8]
  wire [12:0] _GEN_6 = 7'h1 == pending ? 13'h1b6 : 13'h0; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_7 = 7'h2 == pending ? 13'h1f2 : _GEN_6; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_8 = 7'h3 == pending ? 13'h22e : _GEN_7; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_9 = 7'h4 == pending ? 13'h26a : _GEN_8; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_10 = 7'h5 == pending ? 13'h2a6 : _GEN_9; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_11 = 7'h6 == pending ? 13'h2e2 : _GEN_10; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_12 = 7'h7 == pending ? 13'h31e : _GEN_11; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_13 = 7'h8 == pending ? 13'h35b : _GEN_12; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_14 = 7'h9 == pending ? 13'h398 : _GEN_13; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_15 = 7'ha == pending ? 13'h3d5 : _GEN_14; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_16 = 7'hb == pending ? 13'h412 : _GEN_15; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_17 = 7'hc == pending ? 13'h44e : _GEN_16; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_18 = 7'hd == pending ? 13'h48a : _GEN_17; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_19 = 7'he == pending ? 13'h4c6 : _GEN_18; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_20 = 7'hf == pending ? 13'h502 : _GEN_19; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_21 = 7'h10 == pending ? 13'h53e : _GEN_20; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_22 = 7'h11 == pending ? 13'h57a : _GEN_21; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_23 = 7'h12 == pending ? 13'h5b7 : _GEN_22; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_24 = 7'h13 == pending ? 13'h5f4 : _GEN_23; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_25 = 7'h14 == pending ? 13'h631 : _GEN_24; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_26 = 7'h15 == pending ? 13'h66e : _GEN_25; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_27 = 7'h16 == pending ? 13'h6aa : _GEN_26; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_28 = 7'h17 == pending ? 13'h6e6 : _GEN_27; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_29 = 7'h18 == pending ? 13'h722 : _GEN_28; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_30 = 7'h19 == pending ? 13'h75e : _GEN_29; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_31 = 7'h1a == pending ? 13'h79a : _GEN_30; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_32 = 7'h1b == pending ? 13'h7d6 : _GEN_31; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_33 = 7'h1c == pending ? 13'h813 : _GEN_32; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_34 = 7'h1d == pending ? 13'h850 : _GEN_33; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_35 = 7'h1e == pending ? 13'h88d : _GEN_34; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_36 = 7'h1f == pending ? 13'h8ca : _GEN_35; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_37 = 7'h20 == pending ? 13'h906 : _GEN_36; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_38 = 7'h21 == pending ? 13'h942 : _GEN_37; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_39 = 7'h22 == pending ? 13'h97e : _GEN_38; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_40 = 7'h23 == pending ? 13'h9ba : _GEN_39; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_41 = 7'h24 == pending ? 13'h9f6 : _GEN_40; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_42 = 7'h25 == pending ? 13'ha32 : _GEN_41; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_43 = 7'h26 == pending ? 13'ha6f : _GEN_42; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_44 = 7'h27 == pending ? 13'haac : _GEN_43; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_45 = 7'h28 == pending ? 13'hae9 : _GEN_44; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_46 = 7'h29 == pending ? 13'hb26 : _GEN_45; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_47 = 7'h2a == pending ? 13'hb64 : _GEN_46; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_48 = 7'h2b == pending ? 13'hba2 : _GEN_47; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_49 = 7'h2c == pending ? 13'hbe0 : _GEN_48; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_50 = 7'h2d == pending ? 13'hc1e : _GEN_49; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_51 = 7'h2e == pending ? 13'hc5c : _GEN_50; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_52 = 7'h2f == pending ? 13'hc9a : _GEN_51; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_53 = 7'h30 == pending ? 13'hcd9 : _GEN_52; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_54 = 7'h31 == pending ? 13'hd18 : _GEN_53; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_55 = 7'h32 == pending ? 13'hd57 : _GEN_54; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_56 = 7'h33 == pending ? 13'hd96 : _GEN_55; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_57 = 7'h34 == pending ? 13'hdd5 : _GEN_56; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_58 = 7'h35 == pending ? 13'he14 : _GEN_57; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_59 = 7'h36 == pending ? 13'he53 : _GEN_58; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_60 = 7'h37 == pending ? 13'he92 : _GEN_59; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_61 = 7'h38 == pending ? 13'hed2 : _GEN_60; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_62 = 7'h39 == pending ? 13'hf12 : _GEN_61; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_63 = 7'h3a == pending ? 13'hf52 : _GEN_62; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_64 = 7'h3b == pending ? 13'hf8e : _GEN_63; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_65 = 7'h3c == pending ? 13'hfca : _GEN_64; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_66 = 7'h3d == pending ? 13'h1006 : _GEN_65; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_67 = 7'h3e == pending ? 13'h1042 : _GEN_66; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_68 = 7'h3f == pending ? 13'h107e : _GEN_67; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_69 = 7'h40 == pending ? 13'h10ba : _GEN_68; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_70 = 7'h41 == pending ? 13'h10f7 : _GEN_69; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_71 = 7'h42 == pending ? 13'h1134 : _GEN_70; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_72 = 7'h43 == pending ? 13'h1171 : _GEN_71; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_73 = 7'h44 == pending ? 13'h11ae : _GEN_72; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_74 = 7'h45 == pending ? 13'h11ea : _GEN_73; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_75 = 7'h46 == pending ? 13'h1226 : _GEN_74; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_76 = 7'h47 == pending ? 13'h1262 : _GEN_75; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_77 = 7'h48 == pending ? 13'h129e : _GEN_76; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_78 = 7'h49 == pending ? 13'h12da : _GEN_77; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_79 = 7'h4a == pending ? 13'h1316 : _GEN_78; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_80 = 7'h4b == pending ? 13'h1353 : _GEN_79; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_81 = 7'h4c == pending ? 13'h1390 : _GEN_80; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_82 = 7'h4d == pending ? 13'h13cd : _GEN_81; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_83 = 7'h4e == pending ? 13'h140a : _GEN_82; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_84 = 7'h4f == pending ? 13'h1446 : _GEN_83; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_85 = 7'h50 == pending ? 13'h1482 : _GEN_84; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_86 = 7'h51 == pending ? 13'h14be : _GEN_85; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_87 = 7'h52 == pending ? 13'h14fa : _GEN_86; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_88 = 7'h53 == pending ? 13'h1536 : _GEN_87; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_89 = 7'h54 == pending ? 13'h1572 : _GEN_88; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_90 = 7'h55 == pending ? 13'h15af : _GEN_89; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_91 = 7'h56 == pending ? 13'h15ec : _GEN_90; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_92 = 7'h57 == pending ? 13'h1629 : _GEN_91; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_93 = 7'h58 == pending ? 13'h1666 : _GEN_92; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_94 = 7'h59 == pending ? 13'h16a2 : _GEN_93; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_95 = 7'h5a == pending ? 13'h16de : _GEN_94; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_96 = 7'h5b == pending ? 13'h171a : _GEN_95; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_97 = 7'h5c == pending ? 13'h1756 : _GEN_96; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_98 = 7'h5d == pending ? 13'h1792 : _GEN_97; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_99 = 7'h5e == pending ? 13'h17ce : _GEN_98; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_100 = 7'h5f == pending ? 13'h180b : _GEN_99; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_101 = 7'h60 == pending ? 13'h1848 : _GEN_100; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_102 = 7'h61 == pending ? 13'h1885 : _GEN_101; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire [12:0] _GEN_103 = 7'h62 == pending ? 13'h18c2 : _GEN_102; // @[src/main/scala/rv32i/PinTest.scala 86:{39,39}]
  wire  _GEN_107 = ~printing & hasPending | _GEN_3; // @[src/main/scala/rv32i/PinTest.scala 86:{33,69}]
  wire  _GEN_108 = ~printing & hasPending ? 1'h0 : hasPending; // @[src/main/scala/rv32i/PinTest.scala 84:27 86:{33,91}]
  reg [1:0] mode; // @[src/main/scala/rv32i/PinTest.scala 89:22]
  reg [6:0] sel; // @[src/main/scala/rv32i/PinTest.scala 90:22]
  reg [24:0] timer; // @[src/main/scala/rv32i/PinTest.scala 91:22]
  reg  first; // @[src/main/scala/rv32i/PinTest.scala 92:22]
  wire  _next_T = sel == 7'h60; // @[src/main/scala/rv32i/PinTest.scala 93:23]
  wire [6:0] _next_T_2 = sel + 7'h1; // @[src/main/scala/rv32i/PinTest.scala 93:47]
  wire [6:0] next = sel == 7'h60 ? 7'h0 : _next_T_2; // @[src/main/scala/rv32i/PinTest.scala 93:18]
  wire  _prev_T = sel == 7'h0; // @[src/main/scala/rv32i/PinTest.scala 94:23]
  wire [6:0] _prev_T_2 = sel - 7'h1; // @[src/main/scala/rv32i/PinTest.scala 94:47]
  wire [6:0] prev = sel == 7'h0 ? 7'h60 : _prev_T_2; // @[src/main/scala/rv32i/PinTest.scala 94:18]
  wire  _T_3 = mode == 2'h0; // @[src/main/scala/rv32i/PinTest.scala 96:13]
  wire [6:0] _GEN_109 = ~hasPending & _T_1 ? 7'h1 : pending; // @[src/main/scala/rv32i/PinTest.scala 83:27 85:38 98:38]
  wire  _GEN_110 = ~hasPending & _T_1 | _GEN_108; // @[src/main/scala/rv32i/PinTest.scala 98:38 85:55]
  wire  _GEN_111 = ~hasPending & _T_1 ? 1'h0 : first; // @[src/main/scala/rv32i/PinTest.scala 92:22 98:{38,56}]
  wire [7:0] _T_8 = next + 7'h1; // @[src/main/scala/rv32i/PinTest.scala 100:43]
  wire [24:0] _timer_T_1 = timer + 25'h1; // @[src/main/scala/rv32i/PinTest.scala 101:34]
  wire [6:0] _GEN_114 = timer == 25'h17d783f ? next : sel; // @[src/main/scala/rv32i/PinTest.scala 100:25 90:22 99:46]
  wire [7:0] _GEN_115 = timer == 25'h17d783f ? _T_8 : {{1'd0}, pending}; // @[src/main/scala/rv32i/PinTest.scala 83:27 85:38 99:46]
  wire  _GEN_116 = timer == 25'h17d783f | _GEN_108; // @[src/main/scala/rv32i/PinTest.scala 99:46 85:55]
  wire [7:0] _GEN_117 = first ? {{1'd0}, _GEN_109} : _GEN_115; // @[src/main/scala/rv32i/PinTest.scala 97:17]
  wire  _GEN_118 = first ? _GEN_110 : _GEN_116; // @[src/main/scala/rv32i/PinTest.scala 97:17]
  wire  _GEN_119 = first ? _GEN_111 : first; // @[src/main/scala/rv32i/PinTest.scala 97:17 92:22]
  wire [6:0] _GEN_121 = first ? sel : _GEN_114; // @[src/main/scala/rv32i/PinTest.scala 97:17 90:22]
  wire [7:0] _GEN_122 = mode == 2'h0 ? _GEN_117 : {{1'd0}, pending}; // @[src/main/scala/rv32i/PinTest.scala 83:27 96:28]
  wire  _GEN_123 = mode == 2'h0 ? _GEN_118 : _GEN_108; // @[src/main/scala/rv32i/PinTest.scala 96:28]
  wire  _GEN_124 = mode == 2'h0 ? _GEN_119 : first; // @[src/main/scala/rv32i/PinTest.scala 92:22 96:28]
  wire [6:0] _GEN_126 = mode == 2'h0 ? _GEN_121 : sel; // @[src/main/scala/rv32i/PinTest.scala 90:22 96:28]
  wire [7:0] _T_16 = prev + 7'h1; // @[src/main/scala/rv32i/PinTest.scala 110:66]
  wire [7:0] _GEN_127 = rx_io_data == 8'h3f ? 8'h0 : _GEN_122; // @[src/main/scala/rv32i/PinTest.scala 117:29 85:38]
  wire  _GEN_128 = rx_io_data == 8'h3f | _GEN_123; // @[src/main/scala/rv32i/PinTest.scala 117:29 85:55]
  wire [1:0] _GEN_129 = rx_io_data == 8'h68 | rx_io_data == 8'h48 ? 2'h3 : mode; // @[src/main/scala/rv32i/PinTest.scala 115:44 116:12 89:22]
  wire [7:0] _GEN_130 = rx_io_data == 8'h68 | rx_io_data == 8'h48 ? 8'h63 : _GEN_127; // @[src/main/scala/rv32i/PinTest.scala 115:44 85:38]
  wire  _GEN_131 = rx_io_data == 8'h68 | rx_io_data == 8'h48 | _GEN_128; // @[src/main/scala/rv32i/PinTest.scala 115:44 85:55]
  wire [1:0] _GEN_132 = rx_io_data == 8'h30 ? 2'h2 : _GEN_129; // @[src/main/scala/rv32i/PinTest.scala 113:29 114:12]
  wire [7:0] _GEN_133 = rx_io_data == 8'h30 ? 8'h62 : _GEN_130; // @[src/main/scala/rv32i/PinTest.scala 113:29 85:38]
  wire  _GEN_134 = rx_io_data == 8'h30 | _GEN_131; // @[src/main/scala/rv32i/PinTest.scala 113:29 85:55]
  wire [1:0] _GEN_135 = rx_io_data == 8'h20 ? 2'h0 : _GEN_132; // @[src/main/scala/rv32i/PinTest.scala 111:29 112:12]
  wire  _GEN_136 = rx_io_data == 8'h20 | _GEN_124; // @[src/main/scala/rv32i/PinTest.scala 111:29 112:32]
  wire [6:0] _GEN_137 = rx_io_data == 8'h20 ? 7'h0 : _GEN_126; // @[src/main/scala/rv32i/PinTest.scala 111:29 112:47]
  wire [7:0] _GEN_138 = rx_io_data == 8'h20 ? 8'h64 : _GEN_133; // @[src/main/scala/rv32i/PinTest.scala 111:29 85:38]
  wire  _GEN_139 = rx_io_data == 8'h20 | _GEN_134; // @[src/main/scala/rv32i/PinTest.scala 111:29 85:55]
  wire  _GEN_141 = rx_io_data == 8'h70 | rx_io_data == 8'h50 ? 1'h0 : _GEN_136; // @[src/main/scala/rv32i/PinTest.scala 109:44 110:32]
  wire [7:0] _GEN_143 = rx_io_data == 8'h70 | rx_io_data == 8'h50 ? _T_16 : _GEN_138; // @[src/main/scala/rv32i/PinTest.scala 109:44 85:38]
  wire  _GEN_144 = rx_io_data == 8'h70 | rx_io_data == 8'h50 | _GEN_139; // @[src/main/scala/rv32i/PinTest.scala 109:44 85:55]
  wire  _GEN_146 = rx_io_data == 8'h6e | rx_io_data == 8'h4e ? 1'h0 : _GEN_141; // @[src/main/scala/rv32i/PinTest.scala 107:38 108:32]
  wire [7:0] _GEN_148 = rx_io_data == 8'h6e | rx_io_data == 8'h4e ? _T_8 : _GEN_143; // @[src/main/scala/rv32i/PinTest.scala 107:38 85:38]
  wire  _GEN_149 = rx_io_data == 8'h6e | rx_io_data == 8'h4e | _GEN_144; // @[src/main/scala/rv32i/PinTest.scala 107:38 85:55]
  wire  _GEN_151 = rx_io_valid ? _GEN_146 : _GEN_124; // @[src/main/scala/rv32i/PinTest.scala 105:21]
  wire [7:0] _GEN_153 = rx_io_valid ? _GEN_148 : _GEN_122; // @[src/main/scala/rv32i/PinTest.scala 105:21]
  wire  _GEN_154 = rx_io_valid ? _GEN_149 : _GEN_123; // @[src/main/scala/rv32i/PinTest.scala 105:21]
  wire  _io_pins_0_T = mode == 2'h3; // @[src/main/scala/rv32i/PinTest.scala 124:13]
  wire  _io_pins_0_T_1 = mode == 2'h2; // @[src/main/scala/rv32i/PinTest.scala 125:13]
  wire  _io_pins_0_T_4 = ~first | mode != 2'h0; // @[src/main/scala/rv32i/PinTest.scala 126:15]
  wire  _io_pins_0_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _prev_T; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_0_T_8 = _io_pins_0_T | _io_pins_0_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_0_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_1_T_5 = sel == 7'h1; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_1_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_1_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_1_T_8 = _io_pins_0_T | _io_pins_1_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_1_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_2_T_5 = sel == 7'h2; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_2_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_2_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_2_T_8 = _io_pins_0_T | _io_pins_2_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_2_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_3_T_5 = sel == 7'h3; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_3_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_3_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_3_T_8 = _io_pins_0_T | _io_pins_3_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_3_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_4_T_5 = sel == 7'h4; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_4_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_4_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_4_T_8 = _io_pins_0_T | _io_pins_4_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_4_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_5_T_5 = sel == 7'h5; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_5_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_5_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_5_T_8 = _io_pins_0_T | _io_pins_5_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_5_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_6_T_5 = sel == 7'h6; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_6_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_6_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_6_T_8 = _io_pins_0_T | _io_pins_6_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_6_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_7_T_5 = sel == 7'h7; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_7_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_7_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_7_T_8 = _io_pins_0_T | _io_pins_7_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_7_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_8_T_5 = sel == 7'h8; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_8_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_8_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_8_T_8 = _io_pins_0_T | _io_pins_8_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_8_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_9_T_5 = sel == 7'h9; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_9_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_9_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_9_T_8 = _io_pins_0_T | _io_pins_9_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_9_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_10_T_5 = sel == 7'ha; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_10_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_10_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_10_T_8 = _io_pins_0_T | _io_pins_10_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_10_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_11_T_5 = sel == 7'hb; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_11_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_11_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_11_T_8 = _io_pins_0_T | _io_pins_11_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_11_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_12_T_5 = sel == 7'hc; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_12_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_12_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_12_T_8 = _io_pins_0_T | _io_pins_12_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_12_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_13_T_5 = sel == 7'hd; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_13_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_13_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_13_T_8 = _io_pins_0_T | _io_pins_13_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_13_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_14_T_5 = sel == 7'he; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_14_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_14_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_14_T_8 = _io_pins_0_T | _io_pins_14_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_14_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_15_T_5 = sel == 7'hf; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_15_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_15_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_15_T_8 = _io_pins_0_T | _io_pins_15_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_15_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_16_T_5 = sel == 7'h10; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_16_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_16_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_16_T_8 = _io_pins_0_T | _io_pins_16_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_16_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_17_T_5 = sel == 7'h11; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_17_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_17_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_17_T_8 = _io_pins_0_T | _io_pins_17_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_17_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_18_T_5 = sel == 7'h12; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_18_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_18_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_18_T_8 = _io_pins_0_T | _io_pins_18_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_18_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_19_T_5 = sel == 7'h13; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_19_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_19_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_19_T_8 = _io_pins_0_T | _io_pins_19_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_19_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_20_T_5 = sel == 7'h14; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_20_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_20_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_20_T_8 = _io_pins_0_T | _io_pins_20_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_20_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_21_T_5 = sel == 7'h15; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_21_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_21_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_21_T_8 = _io_pins_0_T | _io_pins_21_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_21_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_22_T_5 = sel == 7'h16; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_22_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_22_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_22_T_8 = _io_pins_0_T | _io_pins_22_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_22_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_23_T_5 = sel == 7'h17; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_23_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_23_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_23_T_8 = _io_pins_0_T | _io_pins_23_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_23_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_24_T_5 = sel == 7'h18; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_24_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_24_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_24_T_8 = _io_pins_0_T | _io_pins_24_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_24_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_25_T_5 = sel == 7'h19; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_25_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_25_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_25_T_8 = _io_pins_0_T | _io_pins_25_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_25_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_26_T_5 = sel == 7'h1a; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_26_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_26_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_26_T_8 = _io_pins_0_T | _io_pins_26_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_26_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_27_T_5 = sel == 7'h1b; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_27_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_27_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_27_T_8 = _io_pins_0_T | _io_pins_27_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_27_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_28_T_5 = sel == 7'h1c; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_28_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_28_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_28_T_8 = _io_pins_0_T | _io_pins_28_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_28_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_29_T_5 = sel == 7'h1d; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_29_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_29_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_29_T_8 = _io_pins_0_T | _io_pins_29_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_29_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_30_T_5 = sel == 7'h1e; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_30_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_30_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_30_T_8 = _io_pins_0_T | _io_pins_30_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_30_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_31_T_5 = sel == 7'h1f; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_31_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_31_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_31_T_8 = _io_pins_0_T | _io_pins_31_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_31_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_32_T_5 = sel == 7'h20; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_32_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_32_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_32_T_8 = _io_pins_0_T | _io_pins_32_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_32_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_33_T_5 = sel == 7'h21; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_33_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_33_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_33_T_8 = _io_pins_0_T | _io_pins_33_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_33_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_34_T_5 = sel == 7'h22; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_34_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_34_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_34_T_8 = _io_pins_0_T | _io_pins_34_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_34_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_35_T_5 = sel == 7'h23; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_35_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_35_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_35_T_8 = _io_pins_0_T | _io_pins_35_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_35_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_36_T_5 = sel == 7'h24; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_36_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_36_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_36_T_8 = _io_pins_0_T | _io_pins_36_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_36_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_37_T_5 = sel == 7'h25; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_37_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_37_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_37_T_8 = _io_pins_0_T | _io_pins_37_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_37_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_38_T_5 = sel == 7'h26; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_38_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_38_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_38_T_8 = _io_pins_0_T | _io_pins_38_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_38_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_39_T_5 = sel == 7'h27; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_39_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_39_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_39_T_8 = _io_pins_0_T | _io_pins_39_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_39_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_40_T_5 = sel == 7'h28; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_40_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_40_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_40_T_8 = _io_pins_0_T | _io_pins_40_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_40_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_41_T_5 = sel == 7'h29; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_41_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_41_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_41_T_8 = _io_pins_0_T | _io_pins_41_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_41_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_42_T_5 = sel == 7'h2a; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_42_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_42_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_42_T_8 = _io_pins_0_T | _io_pins_42_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_42_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_43_T_5 = sel == 7'h2b; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_43_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_43_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_43_T_8 = _io_pins_0_T | _io_pins_43_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_43_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_44_T_5 = sel == 7'h2c; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_44_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_44_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_44_T_8 = _io_pins_0_T | _io_pins_44_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_44_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_45_T_5 = sel == 7'h2d; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_45_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_45_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_45_T_8 = _io_pins_0_T | _io_pins_45_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_45_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_46_T_5 = sel == 7'h2e; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_46_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_46_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_46_T_8 = _io_pins_0_T | _io_pins_46_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_46_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_47_T_5 = sel == 7'h2f; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_47_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_47_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_47_T_8 = _io_pins_0_T | _io_pins_47_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_47_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_48_T_5 = sel == 7'h30; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_48_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_48_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_48_T_8 = _io_pins_0_T | _io_pins_48_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_48_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_49_T_5 = sel == 7'h31; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_49_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_49_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_49_T_8 = _io_pins_0_T | _io_pins_49_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_49_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_50_T_5 = sel == 7'h32; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_50_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_50_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_50_T_8 = _io_pins_0_T | _io_pins_50_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_50_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_51_T_5 = sel == 7'h33; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_51_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_51_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_51_T_8 = _io_pins_0_T | _io_pins_51_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_51_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_52_T_5 = sel == 7'h34; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_52_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_52_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_52_T_8 = _io_pins_0_T | _io_pins_52_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_52_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_53_T_5 = sel == 7'h35; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_53_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_53_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_53_T_8 = _io_pins_0_T | _io_pins_53_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_53_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_54_T_5 = sel == 7'h36; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_54_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_54_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_54_T_8 = _io_pins_0_T | _io_pins_54_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_54_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_55_T_5 = sel == 7'h37; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_55_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_55_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_55_T_8 = _io_pins_0_T | _io_pins_55_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_55_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_56_T_5 = sel == 7'h38; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_56_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_56_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_56_T_8 = _io_pins_0_T | _io_pins_56_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_56_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_57_T_5 = sel == 7'h39; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_57_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_57_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_57_T_8 = _io_pins_0_T | _io_pins_57_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_57_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_58_T_5 = sel == 7'h3a; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_58_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_58_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_58_T_8 = _io_pins_0_T | _io_pins_58_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_58_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_59_T_5 = sel == 7'h3b; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_59_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_59_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_59_T_8 = _io_pins_0_T | _io_pins_59_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_59_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_60_T_5 = sel == 7'h3c; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_60_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_60_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_60_T_8 = _io_pins_0_T | _io_pins_60_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_60_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_61_T_5 = sel == 7'h3d; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_61_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_61_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_61_T_8 = _io_pins_0_T | _io_pins_61_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_61_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_62_T_5 = sel == 7'h3e; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_62_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_62_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_62_T_8 = _io_pins_0_T | _io_pins_62_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_62_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_63_T_5 = sel == 7'h3f; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_63_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_63_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_63_T_8 = _io_pins_0_T | _io_pins_63_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_63_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_64_T_5 = sel == 7'h40; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_64_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_64_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_64_T_8 = _io_pins_0_T | _io_pins_64_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_64_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_65_T_5 = sel == 7'h41; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_65_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_65_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_65_T_8 = _io_pins_0_T | _io_pins_65_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_65_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_66_T_5 = sel == 7'h42; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_66_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_66_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_66_T_8 = _io_pins_0_T | _io_pins_66_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_66_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_67_T_5 = sel == 7'h43; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_67_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_67_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_67_T_8 = _io_pins_0_T | _io_pins_67_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_67_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_68_T_5 = sel == 7'h44; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_68_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_68_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_68_T_8 = _io_pins_0_T | _io_pins_68_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_68_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_69_T_5 = sel == 7'h45; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_69_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_69_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_69_T_8 = _io_pins_0_T | _io_pins_69_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_69_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_70_T_5 = sel == 7'h46; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_70_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_70_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_70_T_8 = _io_pins_0_T | _io_pins_70_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_70_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_71_T_5 = sel == 7'h47; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_71_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_71_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_71_T_8 = _io_pins_0_T | _io_pins_71_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_71_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_72_T_5 = sel == 7'h48; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_72_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_72_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_72_T_8 = _io_pins_0_T | _io_pins_72_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_72_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_73_T_5 = sel == 7'h49; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_73_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_73_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_73_T_8 = _io_pins_0_T | _io_pins_73_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_73_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_74_T_5 = sel == 7'h4a; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_74_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_74_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_74_T_8 = _io_pins_0_T | _io_pins_74_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_74_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_75_T_5 = sel == 7'h4b; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_75_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_75_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_75_T_8 = _io_pins_0_T | _io_pins_75_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_75_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_76_T_5 = sel == 7'h4c; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_76_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_76_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_76_T_8 = _io_pins_0_T | _io_pins_76_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_76_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_77_T_5 = sel == 7'h4d; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_77_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_77_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_77_T_8 = _io_pins_0_T | _io_pins_77_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_77_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_78_T_5 = sel == 7'h4e; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_78_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_78_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_78_T_8 = _io_pins_0_T | _io_pins_78_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_78_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_79_T_5 = sel == 7'h4f; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_79_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_79_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_79_T_8 = _io_pins_0_T | _io_pins_79_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_79_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_80_T_5 = sel == 7'h50; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_80_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_80_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_80_T_8 = _io_pins_0_T | _io_pins_80_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_80_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_81_T_5 = sel == 7'h51; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_81_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_81_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_81_T_8 = _io_pins_0_T | _io_pins_81_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_81_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_82_T_5 = sel == 7'h52; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_82_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_82_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_82_T_8 = _io_pins_0_T | _io_pins_82_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_82_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_83_T_5 = sel == 7'h53; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_83_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_83_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_83_T_8 = _io_pins_0_T | _io_pins_83_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_83_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_84_T_5 = sel == 7'h54; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_84_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_84_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_84_T_8 = _io_pins_0_T | _io_pins_84_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_84_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_85_T_5 = sel == 7'h55; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_85_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_85_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_85_T_8 = _io_pins_0_T | _io_pins_85_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_85_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_86_T_5 = sel == 7'h56; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_86_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_86_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_86_T_8 = _io_pins_0_T | _io_pins_86_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_86_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_87_T_5 = sel == 7'h57; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_87_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_87_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_87_T_8 = _io_pins_0_T | _io_pins_87_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_87_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_88_T_5 = sel == 7'h58; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_88_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_88_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_88_T_8 = _io_pins_0_T | _io_pins_88_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_88_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_89_T_5 = sel == 7'h59; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_89_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_89_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_89_T_8 = _io_pins_0_T | _io_pins_89_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_89_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_90_T_5 = sel == 7'h5a; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_90_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_90_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_90_T_8 = _io_pins_0_T | _io_pins_90_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_90_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_91_T_5 = sel == 7'h5b; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_91_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_91_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_91_T_8 = _io_pins_0_T | _io_pins_91_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_91_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_92_T_5 = sel == 7'h5c; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_92_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_92_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_92_T_8 = _io_pins_0_T | _io_pins_92_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_92_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_93_T_5 = sel == 7'h5d; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_93_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_93_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_93_T_8 = _io_pins_0_T | _io_pins_93_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_93_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_94_T_5 = sel == 7'h5e; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_94_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_94_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_94_T_8 = _io_pins_0_T | _io_pins_94_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_94_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_95_T_5 = sel == 7'h5f; // @[src/main/scala/rv32i/PinTest.scala 126:46]
  wire  _io_pins_95_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _io_pins_95_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_95_T_8 = _io_pins_0_T | _io_pins_95_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_95_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  wire  _io_pins_96_T_7 = _io_pins_0_T_1 ? 1'h0 : _io_pins_0_T_4 & _next_T; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire  _io_pins_96_T_8 = _io_pins_0_T | _io_pins_96_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  reg  io_pins_96_REG; // @[src/main/scala/rv32i/PinTest.scala 123:26]
  reg [22:0] blink; // @[src/main/scala/rv32i/PinTest.scala 130:22]
  reg  on; // @[src/main/scala/rv32i/PinTest.scala 131:22]
  wire [22:0] _blink_T_1 = blink + 23'h1; // @[src/main/scala/rv32i/PinTest.scala 132:94]
  wire [1:0] _io_led_T_1 = on ? 2'h2 : 2'h0; // @[src/main/scala/rv32i/PinTest.scala 134:35]
  wire  _io_led_T_2 = mode == 2'h1; // @[src/main/scala/rv32i/PinTest.scala 135:11]
  wire [2:0] _io_led_T_5 = _io_pins_0_T ? 3'h7 : 3'h0; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire [2:0] _io_led_T_6 = _io_pins_0_T_1 ? 3'h1 : _io_led_T_5; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire [2:0] _io_led_T_7 = _io_led_T_2 ? 3'h4 : _io_led_T_6; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  wire [7:0] _GEN_157 = reset ? 8'h64 : _GEN_153; // @[src/main/scala/rv32i/PinTest.scala 83:{27,27}]
  UartTx tx ( // @[src/main/scala/rv32i/PinTest.scala 69:18]
    .clock(tx_clock),
    .reset(tx_reset),
    .io_valid(tx_io_valid),
    .io_data(tx_io_data),
    .io_ready(tx_io_ready),
    .io_tx(tx_io_tx)
  );
  UartRx rx ( // @[src/main/scala/rv32i/PinTest.scala 70:18]
    .clock(rx_clock),
    .reset(rx_reset),
    .io_rx(rx_io_rx),
    .io_valid(rx_io_valid),
    .io_data(rx_io_data),
    .io_take(rx_io_take)
  );
  assign io_pins_0 = io_pins_0_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_1 = io_pins_1_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_2 = io_pins_2_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_3 = io_pins_3_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_4 = io_pins_4_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_5 = io_pins_5_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_6 = io_pins_6_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_7 = io_pins_7_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_8 = io_pins_8_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_9 = io_pins_9_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_10 = io_pins_10_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_11 = io_pins_11_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_12 = io_pins_12_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_13 = io_pins_13_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_14 = io_pins_14_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_15 = io_pins_15_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_16 = io_pins_16_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_17 = io_pins_17_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_18 = io_pins_18_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_19 = io_pins_19_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_20 = io_pins_20_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_21 = io_pins_21_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_22 = io_pins_22_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_23 = io_pins_23_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_24 = io_pins_24_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_25 = io_pins_25_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_26 = io_pins_26_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_27 = io_pins_27_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_28 = io_pins_28_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_29 = io_pins_29_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_30 = io_pins_30_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_31 = io_pins_31_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_32 = io_pins_32_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_33 = io_pins_33_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_34 = io_pins_34_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_35 = io_pins_35_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_36 = io_pins_36_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_37 = io_pins_37_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_38 = io_pins_38_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_39 = io_pins_39_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_40 = io_pins_40_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_41 = io_pins_41_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_42 = io_pins_42_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_43 = io_pins_43_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_44 = io_pins_44_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_45 = io_pins_45_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_46 = io_pins_46_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_47 = io_pins_47_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_48 = io_pins_48_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_49 = io_pins_49_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_50 = io_pins_50_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_51 = io_pins_51_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_52 = io_pins_52_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_53 = io_pins_53_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_54 = io_pins_54_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_55 = io_pins_55_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_56 = io_pins_56_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_57 = io_pins_57_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_58 = io_pins_58_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_59 = io_pins_59_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_60 = io_pins_60_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_61 = io_pins_61_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_62 = io_pins_62_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_63 = io_pins_63_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_64 = io_pins_64_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_65 = io_pins_65_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_66 = io_pins_66_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_67 = io_pins_67_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_68 = io_pins_68_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_69 = io_pins_69_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_70 = io_pins_70_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_71 = io_pins_71_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_72 = io_pins_72_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_73 = io_pins_73_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_74 = io_pins_74_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_75 = io_pins_75_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_76 = io_pins_76_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_77 = io_pins_77_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_78 = io_pins_78_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_79 = io_pins_79_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_80 = io_pins_80_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_81 = io_pins_81_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_82 = io_pins_82_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_83 = io_pins_83_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_84 = io_pins_84_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_85 = io_pins_85_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_86 = io_pins_86_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_87 = io_pins_87_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_88 = io_pins_88_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_89 = io_pins_89_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_90 = io_pins_90_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_91 = io_pins_91_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_92 = io_pins_92_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_93 = io_pins_93_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_94 = io_pins_94_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_95 = io_pins_95_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_pins_96 = io_pins_96_REG; // @[src/main/scala/rv32i/PinTest.scala 123:16]
  assign io_led = _T_3 ? {{1'd0}, _io_led_T_1} : _io_led_T_7; // @[src/main/scala/chisel3/util/Mux.scala 141:16]
  assign io_uartTx = tx_io_tx; // @[src/main/scala/rv32i/PinTest.scala 72:13]
  assign tx_clock = clock;
  assign tx_reset = reset;
  assign tx_io_valid = printing & ch != 8'h0 & tx_io_ready; // @[src/main/scala/rv32i/PinTest.scala 77:41]
  assign tx_io_data = ptr[12] ? _ch_T_2 : ch_lo; // @[src/main/scala/rv32i/PinTest.scala 64:46]
  assign rx_clock = clock;
  assign rx_reset = reset;
  assign rx_io_rx = io_uartRx; // @[src/main/scala/rv32i/PinTest.scala 71:12]
  assign rx_io_take = rx_io_valid; // @[src/main/scala/rv32i/PinTest.scala 104:14]
  always @(posedge clock) begin
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 74:25]
      ptr <= 13'h0; // @[src/main/scala/rv32i/PinTest.scala 74:25]
    end else if (~printing & hasPending) begin // @[src/main/scala/rv32i/PinTest.scala 86:33]
      if (7'h64 == pending) begin // @[src/main/scala/rv32i/PinTest.scala 86:39]
        ptr <= 13'h18e7; // @[src/main/scala/rv32i/PinTest.scala 86:39]
      end else if (7'h63 == pending) begin // @[src/main/scala/rv32i/PinTest.scala 86:39]
        ptr <= 13'h18d4; // @[src/main/scala/rv32i/PinTest.scala 86:39]
      end else begin
        ptr <= _GEN_103;
      end
    end else if (printing) begin // @[src/main/scala/rv32i/PinTest.scala 79:18]
      if (!(ch == 8'h0)) begin // @[src/main/scala/rv32i/PinTest.scala 80:22]
        ptr <= _GEN_0;
      end
    end
    printing <= reset | _GEN_107; // @[src/main/scala/rv32i/PinTest.scala 75:{25,25}]
    pending <= _GEN_157[6:0]; // @[src/main/scala/rv32i/PinTest.scala 83:{27,27}]
    hasPending <= reset | _GEN_154; // @[src/main/scala/rv32i/PinTest.scala 84:{27,27}]
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 89:22]
      mode <= 2'h0; // @[src/main/scala/rv32i/PinTest.scala 89:22]
    end else if (rx_io_valid) begin // @[src/main/scala/rv32i/PinTest.scala 105:21]
      if (rx_io_data == 8'h6e | rx_io_data == 8'h4e) begin // @[src/main/scala/rv32i/PinTest.scala 107:38]
        mode <= 2'h1; // @[src/main/scala/rv32i/PinTest.scala 108:12]
      end else if (rx_io_data == 8'h70 | rx_io_data == 8'h50) begin // @[src/main/scala/rv32i/PinTest.scala 109:44]
        mode <= 2'h1; // @[src/main/scala/rv32i/PinTest.scala 110:12]
      end else begin
        mode <= _GEN_135;
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 90:22]
      sel <= 7'h0; // @[src/main/scala/rv32i/PinTest.scala 90:22]
    end else if (rx_io_valid) begin // @[src/main/scala/rv32i/PinTest.scala 105:21]
      if (rx_io_data == 8'h6e | rx_io_data == 8'h4e) begin // @[src/main/scala/rv32i/PinTest.scala 107:38]
        if (sel == 7'h60) begin // @[src/main/scala/rv32i/PinTest.scala 93:18]
          sel <= 7'h0;
        end else begin
          sel <= _next_T_2;
        end
      end else if (rx_io_data == 8'h70 | rx_io_data == 8'h50) begin // @[src/main/scala/rv32i/PinTest.scala 109:44]
        sel <= prev; // @[src/main/scala/rv32i/PinTest.scala 110:48]
      end else begin
        sel <= _GEN_137;
      end
    end else if (mode == 2'h0) begin // @[src/main/scala/rv32i/PinTest.scala 96:28]
      if (!(first)) begin // @[src/main/scala/rv32i/PinTest.scala 97:17]
        sel <= _GEN_114;
      end
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 91:22]
      timer <= 25'h0; // @[src/main/scala/rv32i/PinTest.scala 91:22]
    end else if (mode == 2'h0) begin // @[src/main/scala/rv32i/PinTest.scala 96:28]
      if (first) begin // @[src/main/scala/rv32i/PinTest.scala 97:17]
        if (~hasPending & _T_1) begin // @[src/main/scala/rv32i/PinTest.scala 98:38]
          timer <= 25'h0; // @[src/main/scala/rv32i/PinTest.scala 98:74]
        end
      end else if (timer == 25'h17d783f) begin // @[src/main/scala/rv32i/PinTest.scala 99:46]
        timer <= 25'h0; // @[src/main/scala/rv32i/PinTest.scala 100:13]
      end else begin
        timer <= _timer_T_1; // @[src/main/scala/rv32i/PinTest.scala 101:25]
      end
    end
    first <= reset | _GEN_151; // @[src/main/scala/rv32i/PinTest.scala 92:{22,22}]
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_0_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_0_REG <= _io_pins_0_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_1_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_1_REG <= _io_pins_1_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_2_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_2_REG <= _io_pins_2_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_3_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_3_REG <= _io_pins_3_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_4_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_4_REG <= _io_pins_4_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_5_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_5_REG <= _io_pins_5_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_6_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_6_REG <= _io_pins_6_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_7_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_7_REG <= _io_pins_7_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_8_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_8_REG <= _io_pins_8_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_9_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_9_REG <= _io_pins_9_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_10_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_10_REG <= _io_pins_10_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_11_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_11_REG <= _io_pins_11_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_12_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_12_REG <= _io_pins_12_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_13_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_13_REG <= _io_pins_13_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_14_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_14_REG <= _io_pins_14_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_15_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_15_REG <= _io_pins_15_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_16_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_16_REG <= _io_pins_16_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_17_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_17_REG <= _io_pins_17_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_18_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_18_REG <= _io_pins_18_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_19_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_19_REG <= _io_pins_19_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_20_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_20_REG <= _io_pins_20_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_21_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_21_REG <= _io_pins_21_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_22_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_22_REG <= _io_pins_22_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_23_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_23_REG <= _io_pins_23_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_24_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_24_REG <= _io_pins_24_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_25_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_25_REG <= _io_pins_25_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_26_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_26_REG <= _io_pins_26_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_27_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_27_REG <= _io_pins_27_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_28_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_28_REG <= _io_pins_28_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_29_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_29_REG <= _io_pins_29_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_30_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_30_REG <= _io_pins_30_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_31_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_31_REG <= _io_pins_31_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_32_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_32_REG <= _io_pins_32_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_33_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_33_REG <= _io_pins_33_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_34_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_34_REG <= _io_pins_34_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_35_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_35_REG <= _io_pins_35_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_36_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_36_REG <= _io_pins_36_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_37_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_37_REG <= _io_pins_37_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_38_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_38_REG <= _io_pins_38_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_39_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_39_REG <= _io_pins_39_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_40_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_40_REG <= _io_pins_40_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_41_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_41_REG <= _io_pins_41_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_42_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_42_REG <= _io_pins_42_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_43_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_43_REG <= _io_pins_43_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_44_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_44_REG <= _io_pins_44_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_45_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_45_REG <= _io_pins_45_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_46_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_46_REG <= _io_pins_46_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_47_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_47_REG <= _io_pins_47_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_48_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_48_REG <= _io_pins_48_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_49_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_49_REG <= _io_pins_49_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_50_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_50_REG <= _io_pins_50_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_51_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_51_REG <= _io_pins_51_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_52_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_52_REG <= _io_pins_52_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_53_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_53_REG <= _io_pins_53_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_54_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_54_REG <= _io_pins_54_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_55_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_55_REG <= _io_pins_55_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_56_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_56_REG <= _io_pins_56_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_57_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_57_REG <= _io_pins_57_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_58_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_58_REG <= _io_pins_58_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_59_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_59_REG <= _io_pins_59_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_60_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_60_REG <= _io_pins_60_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_61_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_61_REG <= _io_pins_61_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_62_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_62_REG <= _io_pins_62_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_63_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_63_REG <= _io_pins_63_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_64_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_64_REG <= _io_pins_64_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_65_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_65_REG <= _io_pins_65_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_66_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_66_REG <= _io_pins_66_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_67_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_67_REG <= _io_pins_67_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_68_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_68_REG <= _io_pins_68_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_69_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_69_REG <= _io_pins_69_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_70_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_70_REG <= _io_pins_70_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_71_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_71_REG <= _io_pins_71_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_72_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_72_REG <= _io_pins_72_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_73_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_73_REG <= _io_pins_73_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_74_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_74_REG <= _io_pins_74_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_75_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_75_REG <= _io_pins_75_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_76_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_76_REG <= _io_pins_76_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_77_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_77_REG <= _io_pins_77_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_78_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_78_REG <= _io_pins_78_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_79_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_79_REG <= _io_pins_79_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_80_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_80_REG <= _io_pins_80_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_81_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_81_REG <= _io_pins_81_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_82_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_82_REG <= _io_pins_82_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_83_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_83_REG <= _io_pins_83_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_84_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_84_REG <= _io_pins_84_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_85_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_85_REG <= _io_pins_85_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_86_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_86_REG <= _io_pins_86_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_87_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_87_REG <= _io_pins_87_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_88_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_88_REG <= _io_pins_88_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_89_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_89_REG <= _io_pins_89_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_90_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_90_REG <= _io_pins_90_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_91_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_91_REG <= _io_pins_91_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_92_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_92_REG <= _io_pins_92_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_93_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_93_REG <= _io_pins_93_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_94_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_94_REG <= _io_pins_94_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_95_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_95_REG <= _io_pins_95_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 123:26]
      io_pins_96_REG <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end else begin
      io_pins_96_REG <= _io_pins_96_T_8; // @[src/main/scala/rv32i/PinTest.scala 123:26]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 130:22]
      blink <= 23'h0; // @[src/main/scala/rv32i/PinTest.scala 130:22]
    end else if (blink == 23'h5f5e0f) begin // @[src/main/scala/rv32i/PinTest.scala 132:39]
      blink <= 23'h0; // @[src/main/scala/rv32i/PinTest.scala 132:47]
    end else begin
      blink <= _blink_T_1; // @[src/main/scala/rv32i/PinTest.scala 132:85]
    end
    if (reset) begin // @[src/main/scala/rv32i/PinTest.scala 131:22]
      on <= 1'h0; // @[src/main/scala/rv32i/PinTest.scala 131:22]
    end else if (blink == 23'h5f5e0f) begin // @[src/main/scala/rv32i/PinTest.scala 132:39]
      on <= ~on; // @[src/main/scala/rv32i/PinTest.scala 132:58]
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
  ptr = _RAND_0[12:0];
  _RAND_1 = {1{`RANDOM}};
  printing = _RAND_1[0:0];
  _RAND_2 = {1{`RANDOM}};
  pending = _RAND_2[6:0];
  _RAND_3 = {1{`RANDOM}};
  hasPending = _RAND_3[0:0];
  _RAND_4 = {1{`RANDOM}};
  mode = _RAND_4[1:0];
  _RAND_5 = {1{`RANDOM}};
  sel = _RAND_5[6:0];
  _RAND_6 = {1{`RANDOM}};
  timer = _RAND_6[24:0];
  _RAND_7 = {1{`RANDOM}};
  first = _RAND_7[0:0];
  _RAND_8 = {1{`RANDOM}};
  io_pins_0_REG = _RAND_8[0:0];
  _RAND_9 = {1{`RANDOM}};
  io_pins_1_REG = _RAND_9[0:0];
  _RAND_10 = {1{`RANDOM}};
  io_pins_2_REG = _RAND_10[0:0];
  _RAND_11 = {1{`RANDOM}};
  io_pins_3_REG = _RAND_11[0:0];
  _RAND_12 = {1{`RANDOM}};
  io_pins_4_REG = _RAND_12[0:0];
  _RAND_13 = {1{`RANDOM}};
  io_pins_5_REG = _RAND_13[0:0];
  _RAND_14 = {1{`RANDOM}};
  io_pins_6_REG = _RAND_14[0:0];
  _RAND_15 = {1{`RANDOM}};
  io_pins_7_REG = _RAND_15[0:0];
  _RAND_16 = {1{`RANDOM}};
  io_pins_8_REG = _RAND_16[0:0];
  _RAND_17 = {1{`RANDOM}};
  io_pins_9_REG = _RAND_17[0:0];
  _RAND_18 = {1{`RANDOM}};
  io_pins_10_REG = _RAND_18[0:0];
  _RAND_19 = {1{`RANDOM}};
  io_pins_11_REG = _RAND_19[0:0];
  _RAND_20 = {1{`RANDOM}};
  io_pins_12_REG = _RAND_20[0:0];
  _RAND_21 = {1{`RANDOM}};
  io_pins_13_REG = _RAND_21[0:0];
  _RAND_22 = {1{`RANDOM}};
  io_pins_14_REG = _RAND_22[0:0];
  _RAND_23 = {1{`RANDOM}};
  io_pins_15_REG = _RAND_23[0:0];
  _RAND_24 = {1{`RANDOM}};
  io_pins_16_REG = _RAND_24[0:0];
  _RAND_25 = {1{`RANDOM}};
  io_pins_17_REG = _RAND_25[0:0];
  _RAND_26 = {1{`RANDOM}};
  io_pins_18_REG = _RAND_26[0:0];
  _RAND_27 = {1{`RANDOM}};
  io_pins_19_REG = _RAND_27[0:0];
  _RAND_28 = {1{`RANDOM}};
  io_pins_20_REG = _RAND_28[0:0];
  _RAND_29 = {1{`RANDOM}};
  io_pins_21_REG = _RAND_29[0:0];
  _RAND_30 = {1{`RANDOM}};
  io_pins_22_REG = _RAND_30[0:0];
  _RAND_31 = {1{`RANDOM}};
  io_pins_23_REG = _RAND_31[0:0];
  _RAND_32 = {1{`RANDOM}};
  io_pins_24_REG = _RAND_32[0:0];
  _RAND_33 = {1{`RANDOM}};
  io_pins_25_REG = _RAND_33[0:0];
  _RAND_34 = {1{`RANDOM}};
  io_pins_26_REG = _RAND_34[0:0];
  _RAND_35 = {1{`RANDOM}};
  io_pins_27_REG = _RAND_35[0:0];
  _RAND_36 = {1{`RANDOM}};
  io_pins_28_REG = _RAND_36[0:0];
  _RAND_37 = {1{`RANDOM}};
  io_pins_29_REG = _RAND_37[0:0];
  _RAND_38 = {1{`RANDOM}};
  io_pins_30_REG = _RAND_38[0:0];
  _RAND_39 = {1{`RANDOM}};
  io_pins_31_REG = _RAND_39[0:0];
  _RAND_40 = {1{`RANDOM}};
  io_pins_32_REG = _RAND_40[0:0];
  _RAND_41 = {1{`RANDOM}};
  io_pins_33_REG = _RAND_41[0:0];
  _RAND_42 = {1{`RANDOM}};
  io_pins_34_REG = _RAND_42[0:0];
  _RAND_43 = {1{`RANDOM}};
  io_pins_35_REG = _RAND_43[0:0];
  _RAND_44 = {1{`RANDOM}};
  io_pins_36_REG = _RAND_44[0:0];
  _RAND_45 = {1{`RANDOM}};
  io_pins_37_REG = _RAND_45[0:0];
  _RAND_46 = {1{`RANDOM}};
  io_pins_38_REG = _RAND_46[0:0];
  _RAND_47 = {1{`RANDOM}};
  io_pins_39_REG = _RAND_47[0:0];
  _RAND_48 = {1{`RANDOM}};
  io_pins_40_REG = _RAND_48[0:0];
  _RAND_49 = {1{`RANDOM}};
  io_pins_41_REG = _RAND_49[0:0];
  _RAND_50 = {1{`RANDOM}};
  io_pins_42_REG = _RAND_50[0:0];
  _RAND_51 = {1{`RANDOM}};
  io_pins_43_REG = _RAND_51[0:0];
  _RAND_52 = {1{`RANDOM}};
  io_pins_44_REG = _RAND_52[0:0];
  _RAND_53 = {1{`RANDOM}};
  io_pins_45_REG = _RAND_53[0:0];
  _RAND_54 = {1{`RANDOM}};
  io_pins_46_REG = _RAND_54[0:0];
  _RAND_55 = {1{`RANDOM}};
  io_pins_47_REG = _RAND_55[0:0];
  _RAND_56 = {1{`RANDOM}};
  io_pins_48_REG = _RAND_56[0:0];
  _RAND_57 = {1{`RANDOM}};
  io_pins_49_REG = _RAND_57[0:0];
  _RAND_58 = {1{`RANDOM}};
  io_pins_50_REG = _RAND_58[0:0];
  _RAND_59 = {1{`RANDOM}};
  io_pins_51_REG = _RAND_59[0:0];
  _RAND_60 = {1{`RANDOM}};
  io_pins_52_REG = _RAND_60[0:0];
  _RAND_61 = {1{`RANDOM}};
  io_pins_53_REG = _RAND_61[0:0];
  _RAND_62 = {1{`RANDOM}};
  io_pins_54_REG = _RAND_62[0:0];
  _RAND_63 = {1{`RANDOM}};
  io_pins_55_REG = _RAND_63[0:0];
  _RAND_64 = {1{`RANDOM}};
  io_pins_56_REG = _RAND_64[0:0];
  _RAND_65 = {1{`RANDOM}};
  io_pins_57_REG = _RAND_65[0:0];
  _RAND_66 = {1{`RANDOM}};
  io_pins_58_REG = _RAND_66[0:0];
  _RAND_67 = {1{`RANDOM}};
  io_pins_59_REG = _RAND_67[0:0];
  _RAND_68 = {1{`RANDOM}};
  io_pins_60_REG = _RAND_68[0:0];
  _RAND_69 = {1{`RANDOM}};
  io_pins_61_REG = _RAND_69[0:0];
  _RAND_70 = {1{`RANDOM}};
  io_pins_62_REG = _RAND_70[0:0];
  _RAND_71 = {1{`RANDOM}};
  io_pins_63_REG = _RAND_71[0:0];
  _RAND_72 = {1{`RANDOM}};
  io_pins_64_REG = _RAND_72[0:0];
  _RAND_73 = {1{`RANDOM}};
  io_pins_65_REG = _RAND_73[0:0];
  _RAND_74 = {1{`RANDOM}};
  io_pins_66_REG = _RAND_74[0:0];
  _RAND_75 = {1{`RANDOM}};
  io_pins_67_REG = _RAND_75[0:0];
  _RAND_76 = {1{`RANDOM}};
  io_pins_68_REG = _RAND_76[0:0];
  _RAND_77 = {1{`RANDOM}};
  io_pins_69_REG = _RAND_77[0:0];
  _RAND_78 = {1{`RANDOM}};
  io_pins_70_REG = _RAND_78[0:0];
  _RAND_79 = {1{`RANDOM}};
  io_pins_71_REG = _RAND_79[0:0];
  _RAND_80 = {1{`RANDOM}};
  io_pins_72_REG = _RAND_80[0:0];
  _RAND_81 = {1{`RANDOM}};
  io_pins_73_REG = _RAND_81[0:0];
  _RAND_82 = {1{`RANDOM}};
  io_pins_74_REG = _RAND_82[0:0];
  _RAND_83 = {1{`RANDOM}};
  io_pins_75_REG = _RAND_83[0:0];
  _RAND_84 = {1{`RANDOM}};
  io_pins_76_REG = _RAND_84[0:0];
  _RAND_85 = {1{`RANDOM}};
  io_pins_77_REG = _RAND_85[0:0];
  _RAND_86 = {1{`RANDOM}};
  io_pins_78_REG = _RAND_86[0:0];
  _RAND_87 = {1{`RANDOM}};
  io_pins_79_REG = _RAND_87[0:0];
  _RAND_88 = {1{`RANDOM}};
  io_pins_80_REG = _RAND_88[0:0];
  _RAND_89 = {1{`RANDOM}};
  io_pins_81_REG = _RAND_89[0:0];
  _RAND_90 = {1{`RANDOM}};
  io_pins_82_REG = _RAND_90[0:0];
  _RAND_91 = {1{`RANDOM}};
  io_pins_83_REG = _RAND_91[0:0];
  _RAND_92 = {1{`RANDOM}};
  io_pins_84_REG = _RAND_92[0:0];
  _RAND_93 = {1{`RANDOM}};
  io_pins_85_REG = _RAND_93[0:0];
  _RAND_94 = {1{`RANDOM}};
  io_pins_86_REG = _RAND_94[0:0];
  _RAND_95 = {1{`RANDOM}};
  io_pins_87_REG = _RAND_95[0:0];
  _RAND_96 = {1{`RANDOM}};
  io_pins_88_REG = _RAND_96[0:0];
  _RAND_97 = {1{`RANDOM}};
  io_pins_89_REG = _RAND_97[0:0];
  _RAND_98 = {1{`RANDOM}};
  io_pins_90_REG = _RAND_98[0:0];
  _RAND_99 = {1{`RANDOM}};
  io_pins_91_REG = _RAND_99[0:0];
  _RAND_100 = {1{`RANDOM}};
  io_pins_92_REG = _RAND_100[0:0];
  _RAND_101 = {1{`RANDOM}};
  io_pins_93_REG = _RAND_101[0:0];
  _RAND_102 = {1{`RANDOM}};
  io_pins_94_REG = _RAND_102[0:0];
  _RAND_103 = {1{`RANDOM}};
  io_pins_95_REG = _RAND_103[0:0];
  _RAND_104 = {1{`RANDOM}};
  io_pins_96_REG = _RAND_104[0:0];
  _RAND_105 = {1{`RANDOM}};
  blink = _RAND_105[22:0];
  _RAND_106 = {1{`RANDOM}};
  on = _RAND_106[0:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
module AllPinTestTop(
  input   clk_i, // @[src/main/scala/rv32i/PinTest.scala 143:19]
  output  led_r, // @[src/main/scala/rv32i/PinTest.scala 144:19]
  output  led_g, // @[src/main/scala/rv32i/PinTest.scala 145:19]
  output  led_b, // @[src/main/scala/rv32i/PinTest.scala 146:19]
  output  uart_tx, // @[src/main/scala/rv32i/PinTest.scala 147:19]
  input   uart_rx, // @[src/main/scala/rv32i/PinTest.scala 148:19]
  output  io_F2, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_D1, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C1, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_B1, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_B3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_B4, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_B5, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_B6, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_B7, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_B8, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_E1, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C2, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_B2, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_A2, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_A3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_A4, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_A5, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_A6, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_A7, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_A8, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_P7, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_R6, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_T4, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_T3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_T2, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_R1, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_P1, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_N1, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_M1, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_K1, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_T6, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_R5, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_R4, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_R3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_R2, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_P2, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_N3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_M2, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_L2, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_G2, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_R7, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_D5, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_D4, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_E4, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_F4, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_G4, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_K4, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_H3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_K3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C4, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_E3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_F3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_G3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_J4, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_J3, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_J2, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_D6, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_D7, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_D8, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_D9, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_D10, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_D11, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_D12, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_D13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_E12, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_E14, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C5, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C6, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C7, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C8, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C9, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C10, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C11, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C12, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_C13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_E13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_F14, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_G14, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_H14, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_J14, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_K14, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_L14, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_M12, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_N13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_N12, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_P11, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_F13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_G13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_H13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_J13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_K13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_L13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_M13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_P14, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_P13, // @[src/main/scala/rv32i/PinTest.scala 149:50]
  output  io_P12 // @[src/main/scala/rv32i/PinTest.scala 149:50]
);
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_0;
`endif // RANDOMIZE_REG_INIT
  wire  t_clock; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_reset; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_0; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_1; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_2; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_3; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_4; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_5; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_6; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_7; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_8; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_9; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_10; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_11; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_12; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_13; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_14; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_15; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_16; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_17; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_18; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_19; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_20; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_21; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_22; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_23; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_24; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_25; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_26; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_27; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_28; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_29; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_30; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_31; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_32; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_33; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_34; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_35; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_36; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_37; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_38; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_39; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_40; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_41; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_42; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_43; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_44; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_45; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_46; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_47; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_48; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_49; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_50; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_51; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_52; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_53; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_54; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_55; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_56; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_57; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_58; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_59; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_60; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_61; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_62; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_63; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_64; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_65; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_66; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_67; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_68; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_69; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_70; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_71; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_72; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_73; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_74; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_75; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_76; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_77; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_78; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_79; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_80; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_81; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_82; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_83; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_84; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_85; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_86; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_87; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_88; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_89; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_90; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_91; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_92; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_93; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_94; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_95; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_pins_96; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire [2:0] t_io_led; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_uartTx; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  wire  t_io_uartRx; // @[src/main/scala/rv32i/PinTest.scala 155:11]
  reg [3:0] porCount; // @[src/main/scala/rv32i/PinTest.scala 151:61]
  wire  porDone = &porCount; // @[src/main/scala/rv32i/PinTest.scala 152:27]
  wire [3:0] _porCount_T_1 = porCount + 4'h1; // @[src/main/scala/rv32i/PinTest.scala 153:77]
  PinTest t ( // @[src/main/scala/rv32i/PinTest.scala 155:11]
    .clock(t_clock),
    .reset(t_reset),
    .io_pins_0(t_io_pins_0),
    .io_pins_1(t_io_pins_1),
    .io_pins_2(t_io_pins_2),
    .io_pins_3(t_io_pins_3),
    .io_pins_4(t_io_pins_4),
    .io_pins_5(t_io_pins_5),
    .io_pins_6(t_io_pins_6),
    .io_pins_7(t_io_pins_7),
    .io_pins_8(t_io_pins_8),
    .io_pins_9(t_io_pins_9),
    .io_pins_10(t_io_pins_10),
    .io_pins_11(t_io_pins_11),
    .io_pins_12(t_io_pins_12),
    .io_pins_13(t_io_pins_13),
    .io_pins_14(t_io_pins_14),
    .io_pins_15(t_io_pins_15),
    .io_pins_16(t_io_pins_16),
    .io_pins_17(t_io_pins_17),
    .io_pins_18(t_io_pins_18),
    .io_pins_19(t_io_pins_19),
    .io_pins_20(t_io_pins_20),
    .io_pins_21(t_io_pins_21),
    .io_pins_22(t_io_pins_22),
    .io_pins_23(t_io_pins_23),
    .io_pins_24(t_io_pins_24),
    .io_pins_25(t_io_pins_25),
    .io_pins_26(t_io_pins_26),
    .io_pins_27(t_io_pins_27),
    .io_pins_28(t_io_pins_28),
    .io_pins_29(t_io_pins_29),
    .io_pins_30(t_io_pins_30),
    .io_pins_31(t_io_pins_31),
    .io_pins_32(t_io_pins_32),
    .io_pins_33(t_io_pins_33),
    .io_pins_34(t_io_pins_34),
    .io_pins_35(t_io_pins_35),
    .io_pins_36(t_io_pins_36),
    .io_pins_37(t_io_pins_37),
    .io_pins_38(t_io_pins_38),
    .io_pins_39(t_io_pins_39),
    .io_pins_40(t_io_pins_40),
    .io_pins_41(t_io_pins_41),
    .io_pins_42(t_io_pins_42),
    .io_pins_43(t_io_pins_43),
    .io_pins_44(t_io_pins_44),
    .io_pins_45(t_io_pins_45),
    .io_pins_46(t_io_pins_46),
    .io_pins_47(t_io_pins_47),
    .io_pins_48(t_io_pins_48),
    .io_pins_49(t_io_pins_49),
    .io_pins_50(t_io_pins_50),
    .io_pins_51(t_io_pins_51),
    .io_pins_52(t_io_pins_52),
    .io_pins_53(t_io_pins_53),
    .io_pins_54(t_io_pins_54),
    .io_pins_55(t_io_pins_55),
    .io_pins_56(t_io_pins_56),
    .io_pins_57(t_io_pins_57),
    .io_pins_58(t_io_pins_58),
    .io_pins_59(t_io_pins_59),
    .io_pins_60(t_io_pins_60),
    .io_pins_61(t_io_pins_61),
    .io_pins_62(t_io_pins_62),
    .io_pins_63(t_io_pins_63),
    .io_pins_64(t_io_pins_64),
    .io_pins_65(t_io_pins_65),
    .io_pins_66(t_io_pins_66),
    .io_pins_67(t_io_pins_67),
    .io_pins_68(t_io_pins_68),
    .io_pins_69(t_io_pins_69),
    .io_pins_70(t_io_pins_70),
    .io_pins_71(t_io_pins_71),
    .io_pins_72(t_io_pins_72),
    .io_pins_73(t_io_pins_73),
    .io_pins_74(t_io_pins_74),
    .io_pins_75(t_io_pins_75),
    .io_pins_76(t_io_pins_76),
    .io_pins_77(t_io_pins_77),
    .io_pins_78(t_io_pins_78),
    .io_pins_79(t_io_pins_79),
    .io_pins_80(t_io_pins_80),
    .io_pins_81(t_io_pins_81),
    .io_pins_82(t_io_pins_82),
    .io_pins_83(t_io_pins_83),
    .io_pins_84(t_io_pins_84),
    .io_pins_85(t_io_pins_85),
    .io_pins_86(t_io_pins_86),
    .io_pins_87(t_io_pins_87),
    .io_pins_88(t_io_pins_88),
    .io_pins_89(t_io_pins_89),
    .io_pins_90(t_io_pins_90),
    .io_pins_91(t_io_pins_91),
    .io_pins_92(t_io_pins_92),
    .io_pins_93(t_io_pins_93),
    .io_pins_94(t_io_pins_94),
    .io_pins_95(t_io_pins_95),
    .io_pins_96(t_io_pins_96),
    .io_led(t_io_led),
    .io_uartTx(t_io_uartTx),
    .io_uartRx(t_io_uartRx)
  );
  assign led_r = t_io_led[0]; // @[src/main/scala/rv32i/PinTest.scala 159:20]
  assign led_g = t_io_led[1]; // @[src/main/scala/rv32i/PinTest.scala 159:42]
  assign led_b = t_io_led[2]; // @[src/main/scala/rv32i/PinTest.scala 159:64]
  assign uart_tx = t_io_uartTx; // @[src/main/scala/rv32i/PinTest.scala 158:11]
  assign io_F2 = t_io_pins_0; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_D1 = t_io_pins_1; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C1 = t_io_pins_2; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_B1 = t_io_pins_3; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_B3 = t_io_pins_4; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_B4 = t_io_pins_5; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_B5 = t_io_pins_6; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_B6 = t_io_pins_7; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_B7 = t_io_pins_8; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_B8 = t_io_pins_9; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_E1 = t_io_pins_10; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C2 = t_io_pins_11; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_B2 = t_io_pins_12; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_A2 = t_io_pins_13; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_A3 = t_io_pins_14; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_A4 = t_io_pins_15; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_A5 = t_io_pins_16; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_A6 = t_io_pins_17; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_A7 = t_io_pins_18; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_A8 = t_io_pins_19; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_P7 = t_io_pins_20; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_R6 = t_io_pins_21; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_T4 = t_io_pins_22; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_T3 = t_io_pins_23; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_T2 = t_io_pins_24; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_R1 = t_io_pins_25; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_P1 = t_io_pins_26; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_N1 = t_io_pins_27; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_M1 = t_io_pins_28; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_K1 = t_io_pins_29; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_T6 = t_io_pins_30; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_R5 = t_io_pins_31; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_R4 = t_io_pins_32; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_R3 = t_io_pins_33; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_R2 = t_io_pins_34; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_P2 = t_io_pins_35; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_N3 = t_io_pins_36; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_M2 = t_io_pins_37; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_L2 = t_io_pins_38; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_G2 = t_io_pins_39; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_R7 = t_io_pins_40; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_D5 = t_io_pins_41; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_D4 = t_io_pins_42; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_E4 = t_io_pins_43; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_F4 = t_io_pins_44; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_G4 = t_io_pins_45; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_K4 = t_io_pins_46; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_H3 = t_io_pins_47; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_K3 = t_io_pins_48; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C4 = t_io_pins_49; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C3 = t_io_pins_50; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_E3 = t_io_pins_51; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_F3 = t_io_pins_52; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_G3 = t_io_pins_53; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_J4 = t_io_pins_54; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_J3 = t_io_pins_55; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_J2 = t_io_pins_56; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_D6 = t_io_pins_57; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_D7 = t_io_pins_58; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_D8 = t_io_pins_59; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_D9 = t_io_pins_60; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_D10 = t_io_pins_61; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_D11 = t_io_pins_62; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_D12 = t_io_pins_63; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_D13 = t_io_pins_64; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_E12 = t_io_pins_65; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_E14 = t_io_pins_66; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C5 = t_io_pins_67; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C6 = t_io_pins_68; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C7 = t_io_pins_69; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C8 = t_io_pins_70; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C9 = t_io_pins_71; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C10 = t_io_pins_72; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C11 = t_io_pins_73; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C12 = t_io_pins_74; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_C13 = t_io_pins_75; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_E13 = t_io_pins_76; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_F14 = t_io_pins_77; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_G14 = t_io_pins_78; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_H14 = t_io_pins_79; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_J14 = t_io_pins_80; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_K14 = t_io_pins_81; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_L14 = t_io_pins_82; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_M12 = t_io_pins_83; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_N13 = t_io_pins_84; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_N12 = t_io_pins_85; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_P11 = t_io_pins_86; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_F13 = t_io_pins_87; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_G13 = t_io_pins_88; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_H13 = t_io_pins_89; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_J13 = t_io_pins_90; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_K13 = t_io_pins_91; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_L13 = t_io_pins_92; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_M13 = t_io_pins_93; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_P14 = t_io_pins_94; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_P13 = t_io_pins_95; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign io_P12 = t_io_pins_96; // @[src/main/scala/rv32i/PinTest.scala 160:35]
  assign t_clock = clk_i;
  assign t_reset = ~porDone; // @[src/main/scala/rv32i/PinTest.scala 154:36]
  assign t_io_uartRx = uart_rx; // @[src/main/scala/rv32i/PinTest.scala 157:15]
  always @(posedge clk_i) begin
    if (~porDone) begin // @[src/main/scala/rv32i/PinTest.scala 153:54]
      porCount <= _porCount_T_1; // @[src/main/scala/rv32i/PinTest.scala 153:65]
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
  porCount = _RAND_0[3:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
