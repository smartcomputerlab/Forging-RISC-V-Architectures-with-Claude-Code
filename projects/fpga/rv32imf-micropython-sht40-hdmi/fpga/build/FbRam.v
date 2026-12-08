module FbRam(input wclk, input we, input [12:0] waddr, input [31:0] wdata,
             input rclk, input [12:0] raddr, output reg [31:0] rdata);
  reg [31:0] mem [0:7199];
  always @(posedge wclk) if (we && waddr < 7200) mem[waddr] <= wdata;
  always @(posedge rclk) rdata <= mem[raddr];
endmodule
