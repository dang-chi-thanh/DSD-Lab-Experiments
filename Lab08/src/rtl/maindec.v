`timescale 1ns/1ps
// maindec: Main Decoder (Harris & Harris Table 7.6) - purely combinational
//   op      instr   RegWrite ImmSrc ALUSrc MemWrite ResultSrc Branch ALUOp Jump
//   0000011 lw         1      00     1      0        01       0     00    0
//   0100011 sw         0      01     1      1        00       0     00    0
//   0110011 R-type     1      xx     0      0        00       0     10    0
//   1100011 beq        0      10     0      0        00       1     01    0
//   0010011 I-ALU      1      00     1      0        00       0     10    0
//   1101111 jal        1      11     0      0        10       0     00    1
module maindec (input  [6:0] op,
                output [1:0] ResultSrc,
                output       MemWrite,
                output       Branch, ALUSrc,
                output       RegWrite, Jump,
                output [1:0] ImmSrc,
                output [1:0] ALUOp);
  reg [10:0] controls;
  assign {RegWrite, ImmSrc, ALUSrc, MemWrite,
          ResultSrc, Branch, ALUOp, Jump} = controls;
  always @(*)
    case (op)
    // RegWrite_ImmSrc_ALUSrc_MemWrite_ResultSrc_Branch_ALUOp_Jump
      7'b0000011: controls = 11'b1_00_1_0_01_0_00_0; // lw
      7'b0100011: controls = 11'b0_01_1_1_00_0_00_0; // sw
      7'b0110011: controls = 11'b1_00_0_0_00_0_10_0; // R-type
      7'b1100011: controls = 11'b0_10_0_0_00_1_01_0; // beq
      7'b0010011: controls = 11'b1_00_1_0_00_0_10_0; // I-type ALU
      7'b1101111: controls = 11'b1_11_0_0_10_0_00_1; // jal
      7'b0000000: controls = 11'b0_00_0_0_00_0_00_0; // bubble / reset (all zero)
      default:    controls = 11'b0_00_0_0_00_0_00_0; // unsupported -> NOP
    endcase
endmodule
