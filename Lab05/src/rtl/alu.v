`timescale 1ns/1ps
// alu: 32-bit ALU of the single-cycle MIPS
//   alucontrol | operation        | used by
//      000     | a AND b          | and
//      001     | a OR  b          | or (and ori in Experiment 6)
//      010     | a + b            | add, addi, lw, sw
//      110     | a - b            | sub, beq (bne)
//      111     | slt (a < b)?1:0  | slt   (signed compare)
//   zero = 1 when result == 0 (beq tests a - b == 0)
module alu (input      [31:0] a, b,
            input      [2:0]  alucontrol,
            output reg [31:0] result,
            output            zero);
  wire [31:0] bb  = alucontrol[2] ? ~b : b;              // invert b for sub, slt
  wire [31:0] sum = a + bb + alucontrol[2];              // a + ~b + 1 = a - b
  wire        ovf = (a[31] ^ b[31]) & (a[31] ^ sum[31]); // overflow of a - b
  always @(*)
    case (alucontrol[1:0])
      2'b00: result = a & bb;
      2'b01: result = a | bb;
      2'b10: result = sum;
      2'b11: result = {31'b0, sum[31] ^ ovf};             // sign of (a - b), corrected
    endcase
  assign zero = (result == 32'b0);
endmodule
