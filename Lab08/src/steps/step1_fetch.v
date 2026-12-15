`timescale 1ns/1ps
// step1_fetch: STEP 1 of the assembly of the pipelined processor (Lab Exercise 7)
//   building blocks used: flopenr (PC register), adder (PC + 4), mux2 (next-PC select), imem
//   The branch inputs PCSrcE and PCTargetE come from the Execute stage, which does not exist
//   yet; here they are driven by the testbench.
module step1_fetch #(parameter MEMFILE = "riscvtest.txt")
                   (input         clk, reset,
                    input         PCSrcE,            // from Execute (testbench for now)
                    input  [31:0] PCTargetE,         // from Execute (testbench for now)
                    output [31:0] PCF, InstrF, PCPlus4F);
  wire [31:0] PCNextF;

  // ---------------- Fetch stage ----------------
  mux2    #(32) pcmux(PCPlus4F, PCTargetE, PCSrcE, PCNextF);
  flopenr #(32) pcreg(clk, reset, 1'b1, PCNextF, PCF);   // enable = ~StallF, tied to 1 until step 8
  adder         pcadd(PCF, 32'd4, PCPlus4F);
  imem #(MEMFILE) imem(PCF, InstrF);
endmodule
