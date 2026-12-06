`timescale 1ns/1ps
// controller (Experiment 6): + bne and zeroext
module controller (input  [5:0] op, funct,
                   input        zero,
                   output       memtoreg, memwrite,
                   output       pcsrc, alusrc,
                   output       regdst, regwrite,
                   output       jump, zeroext,
                   output [2:0] alucontrol,
                   output       branch);
  wire [1:0] aluop;
  wire       bne;
  maindec md (.op(op), .memtoreg(memtoreg), .memwrite(memwrite), .branch(branch), .bne(bne),
              .alusrc(alusrc), .regdst(regdst), .regwrite(regwrite), .jump(jump),
              .zeroext(zeroext), .aluop(aluop));
  aludec  ad (.funct(funct), .aluop(aluop), .alucontrol(alucontrol));
  assign pcsrc = (branch & zero) | (bne & ~zero);   // beq: equal, bne: NOT equal  NEW
endmodule
