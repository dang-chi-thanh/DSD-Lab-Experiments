`timescale 1ns/1ps
// riscv: 5-stage pipelined RISC-V processor = controller + datapath + hazard unit
module riscv (input         clk, reset,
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
  wire [1:0] ForwardAE, ForwardBE;
  wire       StallF, StallD, FlushD, FlushE;
  wire [4:0] Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW;

  controller c(clk, reset, opD, funct3D, funct7b5D, ImmSrcD,
               FlushE, ZeroE, PCSrcE, ALUControlE, ALUSrcE, ResultSrcE0,
               MemWriteM, RegWriteM, RegWriteW, ResultSrcW);

  datapath dp(clk, reset, StallF, PCF, InstrF,
              opD, funct3D, funct7b5D, StallD, FlushD, ImmSrcD,
              FlushE, ForwardAE, ForwardBE, PCSrcE, ALUControlE, ALUSrcE, ZeroE,
              MemWriteM, WriteDataM, ALUResultM, ReadDataM,
              RegWriteW, ResultSrcW,
              Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW);

  hazard hu(Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW,
            PCSrcE, ResultSrcE0, RegWriteM, RegWriteW,
            ForwardAE, ForwardBE, StallF, StallD, FlushD, FlushE);
endmodule
