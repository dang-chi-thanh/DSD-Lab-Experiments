`timescale 1ns/1ps
// tb_step2: STEP 2 - Fetch + Decode register + register file (Lab Exercise 8)
//   the register file is preloaded with x_i = 0x10 * i; there is no Writeback yet
//   compared with sim/step2/expected.hex {PCD, InstrD, RD1D, RD2D}
module tb_step2;
  reg          clk = 0, reset = 1;
  wire [31:0]  PCF, InstrF, InstrD, PCD, PCPlus4D, RD1D, RD2D;
  wire [4:0]   Rs1D, Rs2D, RdD;
  reg  [127:0] exp [0:21];
  integer      cycle, errors = 0, i;

  step2_decode dut(clk, reset, 1'b0, 32'd0, PCF, InstrF, InstrD, PCD, PCPlus4D, Rs1D, Rs2D, RdD, RD1D, RD2D);
  always #5 clk = ~clk;

  initial begin
    $dumpfile("logs/tb_step2.vcd"); $dumpvars(0, tb_step2);
    $readmemh("sim/step2/expected.hex", exp);
    for (i = 0; i < 32; i = i + 1) dut.rf.regs[i] = 32'h10 * i;     // preload x_i = 0x10 * i
    #17 reset = 0;
    $display("cyc | PCF      | PCD      InstrD   rs1 rs2 rd | RD1D     RD2D     | check");
    for (cycle = 1; cycle <= 22; cycle = cycle + 1) begin
      @(negedge clk); #1;
      $write("%3d | %h | %h %h %3d %3d %3d | %h %h | ", cycle, PCF, PCD, InstrD, Rs1D, Rs2D, RdD, RD1D, RD2D);
      if ({PCD, InstrD, RD1D, RD2D} === exp[cycle-1]) $display("ok");
      else begin $display("FAIL expected %h", exp[cycle-1]); errors = errors + 1; end
    end
    if (errors == 0) $display("PASS tb_step2"); else $display("FAIL tb_step2: %0d errors", errors);
    $finish;
  end
endmodule
