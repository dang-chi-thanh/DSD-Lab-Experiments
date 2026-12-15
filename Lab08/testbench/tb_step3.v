`timescale 1ns/1ps
// tb_step3: STEP 3 - Decode stage with control decoders and extend unit (Lab Exercise 9)
//   compared with sim/step3/expected.hex {InstrD, ImmExtD, control word}
//   control word = {RegWrite, ImmSrc[1:0], ALUSrc, MemWrite, ResultSrc[1:0], Branch, Jump, ALUControl[2:0]}
module tb_step3;
  reg         clk = 0, reset = 1;
  wire [31:0] PCF, InstrD, PCD, RD1D, RD2D, ImmExtD;
  wire        RegWriteD, MemWriteD, JumpD, BranchD, ALUSrcD;
  wire [1:0]  ResultSrcD, ImmSrcD;
  wire [2:0]  ALUControlD;
  wire [11:0] ctl = {RegWriteD, ImmSrcD, ALUSrcD, MemWriteD, ResultSrcD, BranchD, JumpD, ALUControlD};
  reg  [95:0] exp [0:21];
  integer     cycle, errors = 0, i;

  step3_decode_ctrl dut(clk, reset, 1'b0, 32'd0, PCF, InstrD, PCD, RD1D, RD2D, ImmExtD,
                        RegWriteD, MemWriteD, JumpD, BranchD, ALUSrcD, ResultSrcD, ImmSrcD, ALUControlD);
  always #5 clk = ~clk;

  initial begin
    $dumpfile("logs/tb_step3.vcd"); $dumpvars(0, tb_step3);
    $readmemh("sim/step3/expected.hex", exp);
    for (i = 0; i < 32; i = i + 1) dut.rf.regs[i] = 32'h10 * i;
    #17 reset = 0;
    $display("cyc | InstrD   | ImmSrc ImmExtD  | RegW ALUSrc MemW ResSrc Br J ALUCtl | check");
    for (cycle = 1; cycle <= 22; cycle = cycle + 1) begin
      @(negedge clk); #1;
      $write("%3d | %h |   %b   %h |   %b    %b     %b    %b    %b %b  %b   | ", cycle, InstrD, ImmSrcD, ImmExtD,
             RegWriteD, ALUSrcD, MemWriteD, ResultSrcD, BranchD, JumpD, ALUControlD);
      if ({InstrD, ImmExtD, 20'b0, ctl} === exp[cycle-1]) $display("ok");
      else begin $display("FAIL expected %h", exp[cycle-1]); errors = errors + 1; end
    end
    if (errors == 0) $display("PASS tb_step3"); else $display("FAIL tb_step3: %0d errors", errors);
    $finish;
  end
endmodule
