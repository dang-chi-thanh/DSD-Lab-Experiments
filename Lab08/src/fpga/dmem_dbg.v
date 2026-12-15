`timescale 1ns/1ps
// dmem_dbg: the data memory with a second read port (a2 -> rd2) for the display
module dmem_dbg (input         clk, we,
                 input  [31:0] a, wd,
                 output [31:0] rd,
                 input  [5:0]  a2,                 // debug word address
                 output [31:0] rd2);
  reg [31:0] RAM [0:63];
  integer i;
  initial for (i = 0; i < 64; i = i + 1) RAM[i] = 32'b0;
  assign rd  = RAM[a[7:2]];
  assign rd2 = RAM[a2];
  always @(posedge clk)
    if (we) RAM[a[7:2]] <= wd;
endmodule
