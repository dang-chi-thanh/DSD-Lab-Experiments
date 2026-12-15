`timescale 1ns/1ps
// datapath6: STEP 6 (Lab Exercise 12) = step 5 + Writeback stage = the complete datapath WITHOUT hazard handling
//   NEW: regW (flopr, 101 bits) {ALUResultW, ReadDataW, RdW, PCPlus4W}
//   NEW: result multiplexer (ResultSrcW: 00 ALU result, 01 memory data, 10 PC+4 for jal)
//   NEW: the write port of the register file is connected: (RegWriteW, RdW, ResultW)
//   still missing: forwarding (step 7), stall (step 8) and flush (step 9)
module datapath6 (input         clk, reset,
                 // Fetch stage signals
                 output [31:0] PCF,
                 input  [31:0] InstrF,
                 // Decode stage signals
                 output [6:0]  opD,
                 output [2:0]  funct3D,
                 output        funct7b5D,
                 input  [1:0]  ImmSrcD,
                 // Execute stage signals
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
                 output [4:0]  RdE, RdM, RdW);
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
  flopenr #(32) pcreg(clk, reset, 1'b1, PCNextF, PCF);       // en = ~StallF in step 8
  adder         pcadd(PCF, 32'd4, PCPlus4F);

  // ---------------- Decode stage ----------------
  flopenrc #(96) regD(clk, reset, 1'b0, 1'b1,             // FlushD step 9, ~StallD step 8
                      {InstrF, PCF, PCPlus4F},
                      {InstrD, PCD, PCPlus4D});
  assign opD       = InstrD[6:0];
  assign funct3D   = InstrD[14:12];
  assign funct7b5D = InstrD[30];
  assign Rs1D      = InstrD[19:15];
  assign Rs2D      = InstrD[24:20];
  assign RdD       = InstrD[11:7];

  regfile rf(clk, RegWriteW, Rs1D, Rs2D, RdW, ResultW, RD1D, RD2D);
  extend  ext(InstrD[31:7], ImmSrcD, ImmExtD);

  // ---------------- Execute stage ----------------
  floprc #(175) regE(clk, reset, 1'b0,                      // FlushE in steps 8 and 9
                     {RD1D, RD2D, PCD, Rs1D, Rs2D, RdD, ImmExtD, PCPlus4D},
                     {RD1E, RD2E, PCE, Rs1E, Rs2E, RdE, ImmExtE, PCPlus4E});

  assign SrcAE      = RD1E;                                 // forwarding multiplexers: step 7
  assign WriteDataE = RD2E;
  mux2  #(32) srcbmux(WriteDataE, ImmExtE, ALUSrcE, SrcBE);
  alu         alu(SrcAE, SrcBE, ALUControlE, ALUResultE, ZeroE);
  adder       branchadd(ImmExtE, PCE, PCTargetE);

  // ---------------- Memory stage ----------------
  flopr #(101) regM(clk, reset,
                    {ALUResultE, WriteDataE, RdE, PCPlus4E},
                    {ALUResultM, WriteDataM, RdM, PCPlus4M});

  // ---------------- Writeback stage (NEW) ----------------
  flopr #(101) regW(clk, reset,
                    {ALUResultM, ReadDataM, RdM, PCPlus4M},
                    {ALUResultW, ReadDataW, RdW, PCPlus4W});
  mux3 #(32) resultmux(ALUResultW, ReadDataW, PCPlus4W, ResultSrcW, ResultW);
endmodule

// riscv6: controller + datapath6, no hazard unit
//   the hazard signals exist only as constant wires so that the system testbench can print them
module riscv6 (input         clk, reset,
               output [31:0] PCF,
               input  [31:0] InstrF,
               output        MemWriteM,
               output [31:0] ALUResultM, WriteDataM,
               input  [31:0] ReadDataM);
  wire [6:0] opD;
  wire [2:0] funct3D;
  wire       funct7b5D;
  wire [1:0] ImmSrcD;
  wire       ZeroE, PCSrcE;
  wire [2:0] ALUControlE;
  wire       ALUSrcE, ResultSrcE0;
  wire       RegWriteM, RegWriteW;
  wire [1:0] ResultSrcW;
  wire [4:0] Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW;
  wire [1:0] ForwardAE = 2'b00, ForwardBE = 2'b00;          // no hazard unit yet
  wire       StallF = 1'b0, StallD = 1'b0, FlushD = 1'b0, FlushE = 1'b0;

  controller c(clk, reset, opD, funct3D, funct7b5D, ImmSrcD,
               FlushE, ZeroE, PCSrcE, ALUControlE, ALUSrcE, ResultSrcE0,
               MemWriteM, RegWriteM, RegWriteW, ResultSrcW);
  datapath6 dp(clk, reset, PCF, InstrF,
               opD, funct3D, funct7b5D, ImmSrcD,
               PCSrcE, ALUControlE, ALUSrcE, ZeroE,
               MemWriteM, WriteDataM, ALUResultM, ReadDataM,
               RegWriteW, ResultSrcW,
               Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW);
endmodule

// step6_top: riscv6 + instruction and data memories (same ports as top)
module step6_top #(parameter MEMFILE = "riscvtest.txt")
                  (input         clk, reset,
                   output [31:0] WriteDataM, DataAdrM,
                   output        MemWriteM);
  wire [31:0] PCF, InstrF, ReadDataM;
  riscv6 rv(clk, reset, PCF, InstrF, MemWriteM, DataAdrM, WriteDataM, ReadDataM);
  imem #(MEMFILE) imem(PCF, InstrF);
  dmem dmem(clk, MemWriteM, DataAdrM, WriteDataM, ReadDataM);
endmodule
