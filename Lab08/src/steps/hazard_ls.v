`timescale 1ns/1ps
// hazard_ls: STEP 8 (Lab Exercise 14) - forwarding + load-use stall
//   a lw in Execute whose destination is a source of the instruction in Decode:
//     StallF = StallD = 1 : PC and Decode register hold (the dependent instruction waits)
//     FlushE = 1          : a bubble (all-zero control) enters Execute
module hazard_ls (input  [4:0] Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW,
                  input        ResultSrcE0,
                  input        RegWriteM, RegWriteW,
                  output [1:0] ForwardAE, ForwardBE,
                  output       StallF, StallD, FlushE);
  wire lwStallD;
  forward fu(Rs1E, Rs2E, RdM, RdW, RegWriteM, RegWriteW, ForwardAE, ForwardBE);
  assign lwStallD = ResultSrcE0 & ((Rs1D == RdE) | (Rs2D == RdE));    // NEW in step 8
  assign StallF = lwStallD;
  assign StallD = lwStallD;
  assign FlushE = lwStallD;
endmodule
