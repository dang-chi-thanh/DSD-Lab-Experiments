// tb_pc_inc: Experiment 3 - PC = PC + 4 (automatic checks)
//   checks: reset gives 0, every enabled clock adds 4, en = 0 holds, pcplus4 = pc + 4 always
`timescale 1ns/1ps
module tb_pc_inc;
  reg         clk = 0, reset = 1, en = 1;
  wire [31:0] pc, pcplus4;
  reg  [31:0] exp_pc = 0;                     // reference model: what the PC must be
  integer i, errors = 0;
  pc_inc dut (.clk(clk), .reset(reset), .en(en), .pc(pc), .pcplus4(pcplus4));
  always #5 clk = ~clk;
  always @(negedge clk) begin                 // check in the middle of every cycle
    if (pc !== exp_pc || pcplus4 !== exp_pc + 4) begin
      $display("%4t ERROR pc=%h pcplus4=%h, expected %h %h", $time, pc, pcplus4, exp_pc, exp_pc + 4);
      errors = errors + 1;
    end
  end
  always @(posedge clk) if (!reset && en) exp_pc <= exp_pc + 4;   // the model advances like the PC
  initial begin
    $dumpfile("pc_inc.vcd"); $dumpvars(0, tb_pc_inc);
    #22 reset = 0;                            // two cycles of reset
    repeat (6) @(negedge clk);                // 6 steps
    en = 0; repeat (3) @(negedge clk);        // hold for 3 cycles
    en = 1; repeat (4) @(negedge clk);
    for (i = 0; i < 20; i = i + 1) begin      // random enable pattern
      en = $random; @(negedge clk);
    end
    $display("pc_inc: final pc = %h, %0d errors -> %s", pc, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
