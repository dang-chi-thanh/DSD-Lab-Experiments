`timescale 1ns/1ps
// immext (Experiment 6): replaces signext
//   zeroext = 0 -> sign extension  {16{a[15]}, a}   (addi, lw, sw, beq, bne)
//   zeroext = 1 -> zero extension  {16'b0, a}       (ori: logical immediates are unsigned)
module immext (input  [15:0] a,
               input         zeroext,
               output [31:0] y);
  assign y = {{16{a[15] & ~zeroext}}, a};
endmodule
