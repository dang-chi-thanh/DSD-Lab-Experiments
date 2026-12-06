`timescale 1ns/1ps
// controller: main decoder + ALU decoder + branch logic
//   branch is also an output so that the board can show it on an LED
module controller (input  [5:0] op, funct,
                   input        zero,
                   output       memtoreg, memwrite,
                   output       pcsrc, alusrc,
                   output       regdst, regwrite,
                   output       jump,
                   output [2:0] alucontrol,
                   output       branch);
  wire [1:0] aluop;
  maindec md (.op(op), .memtoreg(memtoreg), .memwrite(memwrite), .branch(branch),
              .alusrc(alusrc), .regdst(regdst), .regwrite(regwrite), .jump(jump),
              .aluop(aluop));
  aludec  ad (.funct(funct), .aluop(aluop), .alucontrol(alucontrol));
  assign pcsrc = branch & zero;           // beq taken when a - b == 0
endmodule
