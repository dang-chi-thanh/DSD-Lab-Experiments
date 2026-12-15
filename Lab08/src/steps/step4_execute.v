`timescale 1ns/1ps
// step4_execute: STEP 4 (Lab Exercise 10) = step 3 + Execute stage
//   NEW: regE (floprc, 175 bits) for data, controlregE (floprc, 10 bits) for control
//   NEW: SrcB multiplexer, ALU, branch-target adder, PCSrcE = BranchE & ZeroE | JumpE
//   PCSrcE and PCTargetE now come from the Execute stage and close the loop to Fetch.
//   There is no forwarding yet: SrcAE = RD1E and WriteDataE = RD2E.
module step4_execute #(parameter MEMFILE = "riscvtest.txt")
                    (input         clk, reset,
                     output [31:0] PCF, InstrD, PCE,
                     output [31:0] SrcAE, SrcBE, ALUResultE, PCTargetE, WriteDataE,
                     output        ZeroE, PCSrcE,
                     output [2:0]  ALUControlE,
                     output        ALUSrcE);
  wire [31:0] PCNextF, PCPlus4F, InstrF, PCD, PCPlus4D, RD1D, RD2D, ImmExtD;
  wire [31:0] RD1E, RD2E, ImmExtE, PCPlus4E;
  wire [4:0]  Rs1D, Rs2D, RdD, Rs1E, Rs2E, RdE;
  wire        RegWriteD, MemWriteD, JumpD, BranchD, ALUSrcD;
  wire [1:0]  ResultSrcD, ImmSrcD, ALUOpD;
  wire [2:0]  ALUControlD;
  wire        RegWriteE, MemWriteE, JumpE, BranchE;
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

  // ---------------- Execute stage (NEW) ----------------
  floprc #(175) regE(clk, reset, 1'b0,                   // clear = FlushE (steps 8 and 9)
                     {RD1D, RD2D, PCD, Rs1D, Rs2D, RdD, ImmExtD, PCPlus4D},
                     {RD1E, RD2E, PCE, Rs1E, Rs2E, RdE, ImmExtE, PCPlus4E});
  floprc #(10) controlregE(clk, reset, 1'b0,
                     {RegWriteD, ResultSrcD, MemWriteD, JumpD, BranchD, ALUControlD, ALUSrcD},
                     {RegWriteE, ResultSrcE, MemWriteE, JumpE, BranchE, ALUControlE, ALUSrcE});
  assign SrcAE      = RD1E;                              // forwarding multiplexers come in step 7
  assign WriteDataE = RD2E;
  mux2  #(32) srcbmux(WriteDataE, ImmExtE, ALUSrcE, SrcBE);
  alu         alu(SrcAE, SrcBE, ALUControlE, ALUResultE, ZeroE);
  adder       branchadd(ImmExtE, PCE, PCTargetE);
  assign PCSrcE = (BranchE & ZeroE) | JumpE;
endmodule
