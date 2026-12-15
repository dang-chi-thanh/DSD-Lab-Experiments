`timescale 1ns/1ps
// tb_step1: STEP 1 - the Fetch stage (Lab Exercise 7)
//   part 1: 12 cycles with PCSrcE = 0: the PC must step through 0, 4, 8, ...
//           compared with sim/step1/expected.hex {PCF, InstrF, PCPlus4F} (tools/step_expect.py)
//   part 2: PCSrcE = 1 for one cycle with PCTargetE = 0x10: the next PC must be 0x10
module tb_step1;
  reg         clk = 0, reset = 1, PCSrcE = 0;
  reg  [31:0] PCTargetE = 0;
  wire [31:0] PCF, InstrF, PCPlus4F;
  reg  [95:0] exp [0:11];
  integer     cycle = 0, errors = 0;

  step1_fetch dut(clk, reset, PCSrcE, PCTargetE, PCF, InstrF, PCPlus4F);
  always #5 clk = ~clk;

  initial begin
    $dumpfile("logs/tb_step1.vcd"); $dumpvars(0, tb_step1);
    $readmemh("sim/step1/expected.hex", exp);
    #17 reset = 0;
    $display("cyc | PCF      InstrF   PCPlus4F | PCSrcE PCTargetE | check");
    repeat (12) begin
      cycle = cycle + 1;
      @(negedge clk); #1;
      $write("%3d | %h %h %h |   %b    %h  | ", cycle, PCF, InstrF, PCPlus4F, PCSrcE, PCTargetE);
      if ({PCF, InstrF, PCPlus4F} === exp[cycle-1]) $display("ok");
      else begin $display("FAIL expected %h", exp[cycle-1]); errors = errors + 1; end
      @(posedge clk);
    end
    // part 2: redirect the PC (this is what a taken branch will do from step 4 on)
    @(negedge clk); cycle = cycle + 1; PCSrcE = 1; PCTargetE = 32'h10; #1;
    $display("%3d | %h %h %h |   %b    %h  | redirect requested", cycle, PCF, InstrF, PCPlus4F, PCSrcE, PCTargetE);
    @(negedge clk); cycle = cycle + 1; PCSrcE = 0; #1;
    $write("%3d | %h %h %h |   %b    %h  | ", cycle, PCF, InstrF, PCPlus4F, PCSrcE, PCTargetE);
    if (PCF === 32'h10 && InstrF === 32'h0041F2B3) $display("ok (PC = target)");
    else begin $display("FAIL expected PCF = 00000010"); errors = errors + 1; end
    @(negedge clk); cycle = cycle + 1; #1;
    $write("%3d | %h %h %h |   %b    %h  | ", cycle, PCF, InstrF, PCPlus4F, PCSrcE, PCTargetE);
    if (PCF === 32'h14) $display("ok (sequential again)"); else begin $display("FAIL"); errors = errors + 1; end
    if (errors == 0) $display("PASS tb_step1"); else $display("FAIL tb_step1: %0d errors", errors);
    $finish;
  end
endmodule
