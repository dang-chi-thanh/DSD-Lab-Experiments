`timescale 1ns/1ps
// step2_decode: STEP 2 (Lab Exercise 8) = step 1 + Decode pipeline register + register file
//   NEW: regD (flopenrc, 96 bits) holds {InstrD, PCD, PCPlus4D}
//   NEW: regfile, read ports only (the write port is connected in step 6: we3 = 0)
module step2_decode #(parameter MEMFILE = "riscvtest.txt")
                    (input         clk, reset,
                     input         PCSrcE,
                     input  [31:0] PCTargetE,
                     output [31:0] PCF, InstrF,
                     output [31:0] InstrD, PCD, PCPlus4D,
                     output [4:0]  Rs1D, Rs2D, RdD,
                     output [31:0] RD1D, RD2D);
  wire [31:0] PCNextF, PCPlus4F;

  // ---------------- Fetch stage ----------------
  mux2    #(32) pcmux(PCPlus4F, PCTargetE, PCSrcE, PCNextF);
  flopenr #(32) pcreg(clk, reset, 1'b1, PCNextF, PCF);
  adder         pcadd(PCF, 32'd4, PCPlus4F);
  imem #(MEMFILE) imem(PCF, InstrF);

  // ---------------- Decode stage (NEW) ----------------
  flopenrc #(96) regD(clk, reset, 1'b0, 1'b1,          // clear = FlushD (step 9), en = ~StallD (step 8)
                      {InstrF, PCF, PCPlus4F},
                      {InstrD, PCD, PCPlus4D});
  assign Rs1D = InstrD[19:15];
  assign Rs2D = InstrD[24:20];
  assign RdD  = InstrD[11:7];
  regfile rf(clk, 1'b0, Rs1D, Rs2D, 5'd0, 32'd0, RD1D, RD2D);   // write port unused until step 6
endmodule
