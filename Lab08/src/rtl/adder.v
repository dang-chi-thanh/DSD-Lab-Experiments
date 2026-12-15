`timescale 1ns/1ps
// adder: 32-bit adder (PC + 4 and branch / jump target PC + ImmExt)
module adder (input  [31:0] a, b,
              output [31:0] y);
  assign y = a + b;
endmodule
