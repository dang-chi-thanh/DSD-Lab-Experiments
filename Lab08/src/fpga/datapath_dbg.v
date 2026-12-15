`timescale 1ns/1ps
// datapath_dbg: src/datapath.v with debug outputs for the FPGA kit (Lab Exercise 17)
//   the only changes: regfile -> regfile_dbg (third read port) and the ports marked DEBUG
module datapath_dbg (input         clk, reset,
                 // Fetch stage signals
                 input         StallF,
                 output [31:0] PCF,
                 input  [31:0] InstrF,
                 // Decode stage signals
                 output [6:0]  opD,
                 output [2:0]  funct3D,
                 output        funct7b5D,
                 input         StallD, FlushD,
                 input  [1:0]  ImmSrcD,
                 // Execute stage signals
                 input         FlushE,
                 input  [1:0]  ForwardAE, ForwardBE,
                 input         PCSrcE,
                 input  [2:0]  ALUControlE,
                 input         ALUSrcE,
                 output        ZeroE,
                 // Memory stage signals
                 input         MemWriteM,
                 output [31:0] WriteDataM, ALUResultM,
                 input  [31:0] ReadDataM,
                 // Writeback stage signals
                 input         RegWriteW,
                 input  [1:0]  ResultSrcW,
                 // Hazard Unit signals
                 output [4:0]  Rs1D, Rs2D, Rs1E, Rs2E,
                 output [4:0]  RdE, RdM, RdW,
                 // DEBUG
                 input  [4:0]  DbgReg,
                 output [31:0] DbgRegVal, InstrDbg, ResultWDbg);
  // Fetch stage signals
  wire [31:0] PCNextF, PCPlus4F;
  // Decode stage signals
  wire [31:0] InstrD, PCD, PCPlus4D, RD1D, RD2D, ImmExtD;
  wire [4:0]  RdD;
  // Execute stage signals
  wire [31:0] RD1E, RD2E, PCE, ImmExtE;
  wire [31:0] SrcAE, SrcBE, ALUResultE, WriteDataE;
  wire [31:0] PCPlus4E, PCTargetE;
  // Memory stage signals
  wire [31:0] PCPlus4M;
  // Writeback stage signals
  wire [31:0] ALUResultW, ReadDataW, PCPlus4W, ResultW;

  // ---------------- Fetch stage ----------------
  mux2    #(32) pcmux(PCPlus4F, PCTargetE, PCSrcE, PCNextF);
  flopenr #(32) pcreg(clk, reset, ~StallF, PCNextF, PCF);
  adder         pcadd(PCF, 32'd4, PCPlus4F);

  // ---------------- Decode stage ----------------
  flopenrc #(96) regD(clk, reset, FlushD, ~StallD,
                      {InstrF, PCF, PCPlus4F},
                      {InstrD, PCD, PCPlus4D});
  assign opD       = InstrD[6:0];
  assign funct3D   = InstrD[14:12];
  assign funct7b5D = InstrD[30];
  assign Rs1D      = InstrD[19:15];
  assign Rs2D      = InstrD[24:20];
  assign RdD       = InstrD[11:7];

  regfile_dbg rf(clk, RegWriteW, Rs1D, Rs2D, RdW, ResultW, RD1D, RD2D, DbgReg, DbgRegVal);
  assign InstrDbg = InstrD;
  extend  ext(InstrD[31:7], ImmSrcD, ImmExtD);

  // ---------------- Execute stage ----------------
  floprc #(175) regE(clk, reset, FlushE,
                     {RD1D, RD2D, PCD, Rs1D, Rs2D, RdD, ImmExtD, PCPlus4D},
                     {RD1E, RD2E, PCE, Rs1E, Rs2E, RdE, ImmExtE, PCPlus4E});

  mux3  #(32) faemux(RD1E, ResultW, ALUResultM, ForwardAE, SrcAE);
  mux3  #(32) fbemux(RD2E, ResultW, ALUResultM, ForwardBE, WriteDataE);
  mux2  #(32) srcbmux(WriteDataE, ImmExtE, ALUSrcE, SrcBE);
  alu         alu(SrcAE, SrcBE, ALUControlE, ALUResultE, ZeroE);
  adder       branchadd(ImmExtE, PCE, PCTargetE);

  // ---------------- Memory stage ----------------
  flopr #(101) regM(clk, reset,
                    {ALUResultE, WriteDataE, RdE, PCPlus4E},
                    {ALUResultM, WriteDataM, RdM, PCPlus4M});

  // ---------------- Writeback stage ----------------
  flopr #(101) regW(clk, reset,
                    {ALUResultM, ReadDataM, RdM, PCPlus4M},
                    {ALUResultW, ReadDataW, RdW, PCPlus4W});
  mux3 #(32) resultmux(ALUResultW, ReadDataW, PCPlus4W, ResultSrcW, ResultW);
  assign ResultWDbg = ResultW;
endmodule
