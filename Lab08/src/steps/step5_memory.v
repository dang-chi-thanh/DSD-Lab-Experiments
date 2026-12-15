`timescale 1ns/1ps
// step5_memory: STEP 5 (Lab Exercise 11) = step 4 + Memory stage
//   NEW: regM (flopr, 101 bits) {ALUResultM, WriteDataM, RdM, PCPlus4M}
//   NEW: controlregM (flopr, 4 bits) {RegWriteM, ResultSrcM, MemWriteM}
//   NEW: data memory dmem: address ALUResultM, write data WriteDataM, write enable MemWriteM
module step5_memory #(parameter MEMFILE = "riscvtest.txt")
                    (input         clk, reset,
                     output [31:0] PCF, PCE, ALUResultE,
                     output [31:0] ALUResultM, WriteDataM, ReadDataM, PCPlus4M,
                     output        MemWriteM, RegWriteM,
                     output [1:0]  ResultSrcM,
                     output [4:0]  RdM);
  wire [31:0] PCNextF, PCPlus4F, InstrF, InstrD, PCD, PCPlus4D, RD1D, RD2D, ImmExtD;
  wire [31:0] RD1E, RD2E, ImmExtE, PCPlus4E, SrcAE, SrcBE, WriteDataE, PCTargetE;
  wire [4:0]  Rs1D, Rs2D, RdD, Rs1E, Rs2E, RdE;
  wire        RegWriteD, MemWriteD, JumpD, BranchD, ALUSrcD, ZeroE, PCSrcE;
  wire [1:0]  ResultSrcD, ImmSrcD, ALUOpD;
  wire [2:0]  ALUControlD, ALUControlE;
  wire        RegWriteE, MemWriteE, JumpE, BranchE, ALUSrcE;
  wire [1:0]  ResultSrcE;

  // ---------------- Fetch stage ----------------
  mux2    #(32) pcmux(PCPlus4F, PCTargetE, PCSrcE, PCNextF);
  flopenr #(32) pcreg(clk, reset, 1'b1, PCNextF, PCF);
  adder         pcadd(PCF, 32'd4, PCPlus4F);
  imem #(MEMFILE) imem(PCF, InstrF);

  // ---------------- Decode stage ----------------
  flopenrc #(96) regD(clk, reset, 1'b0, 1'b1, {InstrF, PCF, PCPlus4F}, {InstrD, PCD, PCPlus4D});
  assign Rs1D = InstrD[19:15];
  assign Rs2D = InstrD[24:20];
  assign RdD  = InstrD[11:7];
  regfile rf(clk, 1'b0, Rs1D, Rs2D, 5'd0, 32'd0, RD1D, RD2D);
  maindec md(InstrD[6:0], ResultSrcD, MemWriteD, BranchD, ALUSrcD, RegWriteD, JumpD, ImmSrcD, ALUOpD);
  aludec  ad(InstrD[5], InstrD[14:12], InstrD[30], ALUOpD, ALUControlD);
  extend  ext(InstrD[31:7], ImmSrcD, ImmExtD);

  // ---------------- Execute stage ----------------
  floprc #(175) regE(clk, reset, 1'b0,
                     {RD1D, RD2D, PCD, Rs1D, Rs2D, RdD, ImmExtD, PCPlus4D},
                     {RD1E, RD2E, PCE, Rs1E, Rs2E, RdE, ImmExtE, PCPlus4E});
  floprc #(10) controlregE(clk, reset, 1'b0,
                     {RegWriteD, ResultSrcD, MemWriteD, JumpD, BranchD, ALUControlD, ALUSrcD},
                     {RegWriteE, ResultSrcE, MemWriteE, JumpE, BranchE, ALUControlE, ALUSrcE});
  assign SrcAE      = RD1E;
  assign WriteDataE = RD2E;
  mux2  #(32) srcbmux(WriteDataE, ImmExtE, ALUSrcE, SrcBE);
  alu         alu(SrcAE, SrcBE, ALUControlE, ALUResultE, ZeroE);
  adder       branchadd(ImmExtE, PCE, PCTargetE);
  assign PCSrcE = (BranchE & ZeroE) | JumpE;

  // ---------------- Memory stage (NEW) ----------------
  flopr #(101) regM(clk, reset, {ALUResultE, WriteDataE, RdE, PCPlus4E},
                                {ALUResultM, WriteDataM, RdM, PCPlus4M});
  flopr #(4)   controlregM(clk, reset, {RegWriteE, ResultSrcE, MemWriteE},
                                       {RegWriteM, ResultSrcM, MemWriteM});
  dmem dmem(clk, MemWriteM, ALUResultM, WriteDataM, ReadDataM);
endmodule
