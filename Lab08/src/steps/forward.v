`timescale 1ns/1ps
// forward: STEP 7 (Lab Exercise 13) - the forwarding part of the hazard unit
//   ForwardAE / ForwardBE select the source of SrcAE / WriteDataE in the Execute stage:
//     00 register file value (RD1E / RD2E)
//     10 ALUResultM : result of the instruction one ahead, now in Memory   (has priority)
//     01 ResultW    : result of the instruction two ahead, now in Writeback
//   x0 is never forwarded; a stage forwards only if its instruction writes a register
module forward (input  [4:0] Rs1E, Rs2E, RdM, RdW,
                input        RegWriteM, RegWriteW,
                output reg [1:0] ForwardAE, ForwardBE);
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
endmodule
