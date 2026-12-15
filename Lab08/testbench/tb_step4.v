`timescale 1ns/1ps
// tb_step4: STEP 4 - Execute stage added; the branch loop to Fetch is closed (Lab Exercise 10)
//   register file preloaded with x_i = 0x10 * i, never written (no Writeback yet)
//   compared with sim/step4/expected.hex {PCF, PCE, SrcAE, SrcBE, ALUResultE, {ZeroE, PCSrcE}, PCTargetE}
module tb_step4;
  reg          clk = 0, reset = 1;
  wire [31:0]  PCF, InstrD, PCE, SrcAE, SrcBE, ALUResultE, PCTargetE, WriteDataE;
  wire         ZeroE, PCSrcE, ALUSrcE;
  wire [2:0]   ALUControlE;
  reg  [223:0] exp [0:25];
  integer      cycle, errors = 0, i;

  step4_execute dut(clk, reset, PCF, InstrD, PCE, SrcAE, SrcBE, ALUResultE, PCTargetE, WriteDataE,
                    ZeroE, PCSrcE, ALUControlE, ALUSrcE);
  always #5 clk = ~clk;

  initial begin
    $dumpfile("logs/tb_step4.vcd"); $dumpvars(0, tb_step4);
    $readmemh("sim/step4/expected.hex", exp);
    for (i = 0; i < 32; i = i + 1) dut.rf.regs[i] = 32'h10 * i;
    #17 reset = 0;
    $display("cyc | PCF  PCE  | ALUCtl ALUSrc SrcAE    SrcBE    ALUResultE | Zero PCSrcE PCTargetE | check");
    for (cycle = 1; cycle <= 26; cycle = cycle + 1) begin
      @(negedge clk); #1;
      $write("%3d | %h %h |  %b    %b    %h %h %h   |  %b     %b    %h  | ", cycle, PCF[15:0], PCE[15:0],
             ALUControlE, ALUSrcE, SrcAE, SrcBE, ALUResultE, ZeroE, PCSrcE, PCTargetE[15:0]);
      if ({PCF, PCE, SrcAE, SrcBE, ALUResultE, 27'b0, ZeroE, 3'b0, PCSrcE, PCTargetE} === exp[cycle-1]) $display("ok");
      else begin $display("FAIL expected %h", exp[cycle-1]); errors = errors + 1; end
    end
    if (errors == 0) $display("PASS tb_step4"); else $display("FAIL tb_step4: %0d errors", errors);
    $finish;
  end
endmodule
