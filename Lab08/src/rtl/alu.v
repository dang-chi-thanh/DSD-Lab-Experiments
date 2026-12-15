`timescale 1ns/1ps
// alu: 32-bit ALU of the RISC-V processor (Harris & Harris)
//   alucontrol | operation | used by
//      000     | a + b     | add, addi, lw, sw
//      001     | a - b     | sub, beq
//      010     | a & b     | and, andi
//      011     | a | b     | or, ori
//      101     | slt       | slt, slti (signed)
module alu (input      [31:0] a, b,
            input      [2:0]  alucontrol,
            output reg [31:0] result,
            output            zero);
  wire [31:0] condinvb = alucontrol[0] ? ~b : b;
  wire [31:0] sum      = a + condinvb + {31'b0, alucontrol[0]};  // a - b = a + ~b + 1
  wire        isaddsub = ~alucontrol[2] & ~alucontrol[1] |
                         ~alucontrol[1] &  alucontrol[0];
  wire        v = ~(alucontrol[0] ^ a[31] ^ b[31]) & (a[31] ^ sum[31]) & isaddsub; // overflow
  always @(*)
    case (alucontrol)
      3'b000:  result = sum;                    // add
      3'b001:  result = sum;                    // subtract
      3'b010:  result = a & b;                  // and
      3'b011:  result = a | b;                  // or
      3'b101:  result = {31'b0, sum[31] ^ v};   // slt
      default: result = 32'bx;
    endcase
  assign zero = (result == 32'b0);
endmodule
