`timescale 1ns/1ps
// riscv7: STEP 7 = step 6 + forwarding
//   NEW: the final datapath (src/datapath.v) with the forwarding multiplexers faemux and fbemux
//   NEW: forwarding unit (forward.v); stall and flush inputs are still tied to 0
module riscv7 (input         clk, reset,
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
  wire       StallF = 1'b0, StallD = 1'b0, FlushD = 1'b0, FlushE = 1'b0;   // stall: step 8, flush: step 9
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

  forward fu(Rs1E, Rs2E, RdM, RdW, RegWriteM, RegWriteW, ForwardAE, ForwardBE);   // NEW in step 7

endmodule

// step7_top: riscv7 + instruction and data memories (same ports as top)
module step7_top #(parameter MEMFILE = "riscvtest.txt")
                  (input         clk, reset,
                   output [31:0] WriteDataM, DataAdrM,
                   output        MemWriteM);
  wire [31:0] PCF, InstrF, ReadDataM;
  riscv7 rv(clk, reset, PCF, InstrF, MemWriteM, DataAdrM, WriteDataM, ReadDataM);
  imem #(MEMFILE) imem(PCF, InstrF);
  dmem dmem(clk, MemWriteM, DataAdrM, WriteDataM, ReadDataM);
endmodule
