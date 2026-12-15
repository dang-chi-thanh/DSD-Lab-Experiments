`timescale 1ns/1ps
// riscv8: STEP 8 = step 7 + load-use stall
//   NEW: hazard_ls drives StallF, StallD and FlushE; FlushD is still tied to 0
module riscv8 (input         clk, reset,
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
  wire       StallF, StallD, FlushE;
  wire       FlushD = 1'b0;                                                    // flush on branch: step 9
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

  hazard_ls hu(Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW, ResultSrcE0, RegWriteM, RegWriteW,
               ForwardAE, ForwardBE, StallF, StallD, FlushE);                  // NEW in step 8

endmodule

// step8_top: riscv8 + instruction and data memories (same ports as top)
module step8_top #(parameter MEMFILE = "riscvtest.txt")
                  (input         clk, reset,
                   output [31:0] WriteDataM, DataAdrM,
                   output        MemWriteM);
  wire [31:0] PCF, InstrF, ReadDataM;
  riscv8 rv(clk, reset, PCF, InstrF, MemWriteM, DataAdrM, WriteDataM, ReadDataM);
  imem #(MEMFILE) imem(PCF, InstrF);
  dmem dmem(clk, MemWriteM, DataAdrM, WriteDataM, ReadDataM);
endmodule
