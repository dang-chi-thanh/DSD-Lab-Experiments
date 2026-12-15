`timescale 1ns/1ps
// dmem: data memory (RAM, 64 words): combinational read, write at the rising clock edge
module dmem (input         clk, we,
             input  [31:0] a, wd,
             output [31:0] rd);
  reg [31:0] RAM [0:63];
  assign rd = RAM[a[7:2]];                 // word aligned, 64 words -> a[7:2]
  always @(posedge clk)
    if (we) RAM[a[7:2]] <= wd;
endmodule
