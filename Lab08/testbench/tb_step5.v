`timescale 1ns/1ps
// tb_step5: STEP 5 - Memory stage and data memory added (Lab Exercise 11)
//   register file preloaded with x_i = 0x10 * i, data memory with word i = 0xD00D0000 + 4i
//   compared with sim/step5/expected.hex {ALUResultM, WriteDataM, MemWriteM, ReadDataM, {RdM, RegWriteM, ResultSrcM}}
module tb_step5;
  reg          clk = 0, reset = 1;
  wire [31:0]  PCF, PCE, ALUResultE, ALUResultM, WriteDataM, ReadDataM, PCPlus4M;
  wire         MemWriteM, RegWriteM;
  wire [1:0]   ResultSrcM;
  wire [4:0]   RdM;
  reg  [159:0] exp [0:25];
  integer      cycle, errors = 0, i;

  step5_memory dut(clk, reset, PCF, PCE, ALUResultE, ALUResultM, WriteDataM, ReadDataM, PCPlus4M,
                   MemWriteM, RegWriteM, ResultSrcM, RdM);
  always #5 clk = ~clk;

  initial begin
    $dumpfile("logs/tb_step5.vcd"); $dumpvars(0, tb_step5);
    $readmemh("sim/step5/expected.hex", exp);
    for (i = 0; i < 32; i = i + 1) dut.rf.regs[i] = 32'h10 * i;
    for (i = 0; i < 64; i = i + 1) dut.dmem.RAM[i] = 32'hD00D0000 + 4 * i;
    #17 reset = 0;
    $display("cyc | PCM  | MemW ALUResultM WriteDataM ReadDataM | RegW RdM ResSrc | check");
    for (cycle = 1; cycle <= 26; cycle = cycle + 1) begin
      @(negedge clk); #1;
      $write("%3d | %h |  %b   %h   %h   %h |  %b   %2d   %b   | ", cycle, PCPlus4M[15:0] - 16'd4, MemWriteM,
             ALUResultM, WriteDataM, ReadDataM, RegWriteM, RdM, ResultSrcM);
      if ({ALUResultM, WriteDataM, 31'b0, MemWriteM, ReadDataM, 19'b0, RdM, 3'b0, RegWriteM, 2'b0, ResultSrcM} === exp[cycle-1])
        $display("ok");
      else begin $display("FAIL expected %h", exp[cycle-1]); errors = errors + 1; end
    end
    $display("     data memory after the program: M[132] = %h, M[80] = %h", dut.dmem.RAM[33], dut.dmem.RAM[20]);
    if (errors == 0) $display("PASS tb_step5"); else $display("FAIL tb_step5: %0d errors", errors);
    $finish;
  end
endmodule
