`timescale 1ns/1ps
// step3_decode_ctrl: STEP 3 (Lab Exercise 9) = step 2 + extend unit + control decoders
//   NEW: maindec + aludec decode the instruction in the Decode stage
//   NEW: extend builds ImmExtD with the ImmSrcD chosen by the main decoder
module step3_decode_ctrl #(parameter MEMFILE = "riscvtest.txt")
                    (input         clk, reset,
                     input         PCSrcE,
                     input  [31:0] PCTargetE,
                     output [31:0] PCF, InstrD, PCD,
                     output [31:0] RD1D, RD2D, ImmExtD,
                     // control signals of the instruction in Decode
                     output        RegWriteD, MemWriteD, JumpD, BranchD, ALUSrcD,
                     output [1:0]  ResultSrcD, ImmSrcD,
                     output [2:0]  ALUControlD);
  wire [31:0] PCNextF, PCPlus4F, InstrF, PCPlus4D;
  wire [4:0]  Rs1D, Rs2D;
  wire [1:0]  ALUOpD;

  // ---------------- Fetch stage ----------------
  mux2    #(32) pcmux(PCPlus4F, PCTargetE, PCSrcE, PCNextF);
  flopenr #(32) pcreg(clk, reset, 1'b1, PCNextF, PCF);
  adder         pcadd(PCF, 32'd4, PCPlus4F);
  imem #(MEMFILE) imem(PCF, InstrF);

  // ---------------- Decode stage ----------------
  flopenrc #(96) regD(clk, reset, 1'b0, 1'b1, {InstrF, PCF, PCPlus4F}, {InstrD, PCD, PCPlus4D});
  assign Rs1D = InstrD[19:15];
  assign Rs2D = InstrD[24:20];
  regfile rf(clk, 1'b0, Rs1D, Rs2D, 5'd0, 32'd0, RD1D, RD2D);
  // NEW: control decoders and extend unit
  maindec md(InstrD[6:0], ResultSrcD, MemWriteD, BranchD, ALUSrcD, RegWriteD, JumpD, ImmSrcD, ALUOpD);
  aludec  ad(InstrD[5], InstrD[14:12], InstrD[30], ALUOpD, ALUControlD);
  extend  ext(InstrD[31:7], ImmSrcD, ImmExtD);
endmodule
