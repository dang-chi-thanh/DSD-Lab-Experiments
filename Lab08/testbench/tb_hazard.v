`timescale 1ns/1ps
// tb_hazard: unit test of the hazard unit (Lab Exercise 6)
//   each vector is one row of the hazard-unit truth table
module tb_hazard;
  reg  [4:0] Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW;
  reg        PCSrcE, ResultSrcE0, RegWriteM, RegWriteW;
  wire [1:0] ForwardAE, ForwardBE;
  wire       StallF, StallD, FlushD, FlushE;
  integer    errors = 0;

  hazard dut(Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW, PCSrcE, ResultSrcE0, RegWriteM, RegWriteW,
             ForwardAE, ForwardBE, StallF, StallD, FlushD, FlushE);

  task t(input [4:0] r1d, r2d, r1e, r2e, rde, rdm, rdw,
         input pcs, rs0, rwm, rww,
         input [1:0] efa, efb, input esf, esd, efd, efe, input [8*28-1:0] name);
    begin
      {Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW} = {r1d, r2d, r1e, r2e, rde, rdm, rdw};
      {PCSrcE, ResultSrcE0, RegWriteM, RegWriteW} = {pcs, rs0, rwm, rww};
      #1;
      if ({ForwardAE, ForwardBE, StallF, StallD, FlushD, FlushE} === {efa, efb, esf, esd, efd, efe})
        $display("ok   %s FAE=%b FBE=%b StF=%b StD=%b FlD=%b FlE=%b",
                 name, ForwardAE, ForwardBE, StallF, StallD, FlushD, FlushE);
      else begin
        $display("FAIL %s FAE=%b FBE=%b StF=%b StD=%b FlD=%b FlE=%b", name,
                 ForwardAE, ForwardBE, StallF, StallD, FlushD, FlushE);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    //  Rs1D Rs2D Rs1E Rs2E RdE RdM RdW  PCS RS0 RWM RWW  FA    FB   SF SD FD FE
    t(1, 2,  3, 4,  5,  6,  7,  0,0,1,1, 2'b00,2'b00, 0,0,0,0, "no hazard                   ");
    t(1, 2,  6, 4,  5,  6,  7,  0,0,1,1, 2'b10,2'b00, 0,0,0,0, "Rs1E==RdM  -> FAE=10        ");
    t(1, 2,  3, 7,  5,  6,  7,  0,0,1,1, 2'b00,2'b01, 0,0,0,0, "Rs2E==RdW  -> FBE=01        ");
    t(1, 2,  6, 6,  5,  6,  6,  0,0,1,1, 2'b10,2'b10, 0,0,0,0, "RdM==RdW: Memory wins       ");
    t(1, 2,  6, 7,  5,  6,  7,  0,0,0,0, 2'b00,2'b00, 0,0,0,0, "RegWrite=0: no forwarding   ");
    t(1, 2,  0, 0,  5,  0,  0,  0,0,1,1, 2'b00,2'b00, 0,0,0,0, "x0 is never forwarded       ");
    t(5, 2,  3, 4,  5,  6,  7,  0,1,1,1, 2'b00,2'b00, 1,1,0,1, "lw in E, Rs1D==RdE -> stall ");
    t(1, 5,  3, 4,  5,  6,  7,  0,1,1,1, 2'b00,2'b00, 1,1,0,1, "lw in E, Rs2D==RdE -> stall ");
    t(5, 2,  3, 4,  5,  6,  7,  0,0,1,1, 2'b00,2'b00, 0,0,0,0, "ALU op in E: no stall       ");
    t(1, 2,  3, 4,  5,  6,  7,  1,0,1,1, 2'b00,2'b00, 0,0,1,1, "branch taken -> flush D, E  ");
    if (errors == 0) $display("PASS tb_hazard"); else $display("FAIL tb_hazard: %0d errors", errors);
    $finish;
  end
endmodule
