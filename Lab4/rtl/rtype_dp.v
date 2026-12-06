`timescale 1ns/1ps
// rtype_dp: Experiment 10 - register file + ALU = the R-type part of the datapath
//   execute: R[rd] = R[rs] op R[rt]      (we = 1, load = 0)
//   load   : R[rd] = imm                 (we = 1, load = 1) - to put start values into registers
//   rdval shows R[rd] through the third read port of the register file
module rtype_dp (input         clk,
                 input         we, load,
                 input  [4:0]  rs, rt, rd,
                 input  [2:0]  alucontrol,
                 input  [31:0] imm,
                 output [31:0] srca, srcb, aluout, rdval,
                 output        zero);
  wire [31:0] wd;
  regfile    rf    (.clk(clk), .we3(we), .ra1(rs), .ra2(rt), .wa3(rd), .wd3(wd),
                    .rd1(srca), .rd2(srcb), .ra3(rd), .rd3(rdval));
  alu        alu   (.a(srca), .b(srcb), .alucontrol(alucontrol), .result(aluout), .zero(zero));
  mux2 #(32) wdmux (.d0(aluout), .d1(imm), .s(load), .y(wd));
endmodule
