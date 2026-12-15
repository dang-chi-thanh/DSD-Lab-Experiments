`timescale 1ns/1ps
// controller: pipelined control unit (Harris & Harris Fig. 7.58)
//   Decode : main decoder and ALU decoder produce all control signals of an instruction
//   E, M, W: the control signals travel with the instruction in pipeline registers,
//            each one only as far as the stage that uses it
module controller (input        clk, reset,
                   // Decode stage control signals
                   input  [6:0] opD,
                   input  [2:0] funct3D,
                   input        funct7b5D,
                   output [1:0] ImmSrcD,
                   // Execute stage control signals
                   input        FlushE,
                   input        ZeroE,
                   output       PCSrcE,        // for datapath and hazard unit
                   output [2:0] ALUControlE,
                   output       ALUSrcE,
                   output       ResultSrcE0,   // for hazard unit (lw in Execute)
                   // Memory stage control signals
                   output       MemWriteM,
                   output       RegWriteM,     // for hazard unit
                   // Writeback stage control signals
                   output       RegWriteW,     // for datapath and hazard unit
                   output [1:0] ResultSrcW);
  // pipelined control signals
  wire       RegWriteD, RegWriteE;
  wire [1:0] ResultSrcD, ResultSrcE, ResultSrcM;
  wire       MemWriteD, MemWriteE;
  wire       JumpD, JumpE;
  wire       BranchD, BranchE;
  wire [1:0] ALUOpD;
  wire [2:0] ALUControlD;
  wire       ALUSrcD;

  // Decode stage logic
  maindec md(opD, ResultSrcD, MemWriteD, BranchD, ALUSrcD, RegWriteD, JumpD, ImmSrcD, ALUOpD);
  aludec  ad(opD[5], funct3D, funct7b5D, ALUOpD, ALUControlD);

  // Execute stage pipeline control register and logic
  floprc #(10) controlregE(clk, reset, FlushE,
                           {RegWriteD, ResultSrcD, MemWriteD, JumpD, BranchD, ALUControlD, ALUSrcD},
                           {RegWriteE, ResultSrcE, MemWriteE, JumpE, BranchE, ALUControlE, ALUSrcE});
  assign PCSrcE      = (BranchE & ZeroE) | JumpE;
  assign ResultSrcE0 = ResultSrcE[0];

  // Memory stage pipeline control register
  flopr #(4) controlregM(clk, reset,
                         {RegWriteE, ResultSrcE, MemWriteE},
                         {RegWriteM, ResultSrcM, MemWriteM});

  // Writeback stage pipeline control register
  flopr #(3) controlregW(clk, reset,
                         {RegWriteM, ResultSrcM},
                         {RegWriteW, ResultSrcW});
endmodule
