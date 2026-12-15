`timescale 1ns/1ps
// regfile: 32 x 32 register file, x0 = 0
//   two combinational read ports, one write port
//   PIPELINED: written on the FALLING edge so that a value written in the
//   first half of a cycle (Writeback) can be read in the second half (Decode)
module regfile (input         clk,
                input         we3,
                input  [4:0]  a1, a2, a3,
                input  [31:0] wd3,
                output [31:0] rd1, rd2);
  reg [31:0] regs [31:0];   // x0..x31
  always @(negedge clk)
    if (we3) regs[a3] <= wd3;
  assign rd1 = (a1 != 0) ? regs[a1] : 32'b0;
  assign rd2 = (a2 != 0) ? regs[a2] : 32'b0;
endmodule
