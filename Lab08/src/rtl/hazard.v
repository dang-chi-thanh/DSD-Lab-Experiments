`timescale 1ns/1ps
// hazard: Hazard Unit (Harris & Harris Section 7.5.3)
//   forwarding  : ForwardAE / ForwardBE (10 = from Memory, 01 = from Writeback)
//   lw stall    : StallF, StallD, FlushE
//   branch/jump : FlushD, FlushE when PCSrcE = 1 (branch predicted NOT taken)
module hazard (input  [4:0] Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW,
               input        PCSrcE, ResultSrcE0,
               input        RegWriteM, RegWriteW,
               output reg [1:0] ForwardAE, ForwardBE,
               output       StallF, StallD, FlushD, FlushE);
  wire lwStallD;

  // forwarding logic
  always @(*) begin
    ForwardAE = 2'b00;
    ForwardBE = 2'b00;
    if (Rs1E != 5'b0) begin
      if      ((Rs1E == RdM) & RegWriteM) ForwardAE = 2'b10;
      else if ((Rs1E == RdW) & RegWriteW) ForwardAE = 2'b01;
    end
    if (Rs2E != 5'b0) begin
      if      ((Rs2E == RdM) & RegWriteM) ForwardBE = 2'b10;
      else if ((Rs2E == RdW) & RegWriteW) ForwardBE = 2'b01;
    end
  end

  // stalls and flushes
  assign lwStallD = ResultSrcE0 & ((Rs1D == RdE) | (Rs2D == RdE));
  assign StallD = lwStallD;
  assign StallF = lwStallD;
  assign FlushD = PCSrcE;
  assign FlushE = lwStallD | PCSrcE;
endmodule
