// tb_fetch: Experiment 5 - instruction fetch (automatic: instr must equal the program word at pc)
`timescale 1ns/1ps
module tb_fetch;
  reg         clk = 0, reset = 1, en = 1;
  wire [31:0] pc, instr;
  reg  [31:0] prog [0:63];                    // reference copy of the program
  integer cycle = 0, errors = 0;
  fetch #(.FILE("lab4_prog.dat")) dut (.clk(clk), .reset(reset), .en(en), .pc(pc), .instr(instr));
  always #5 clk = ~clk;
  initial $readmemh("lab4_prog.dat", prog);
  always @(negedge clk) begin
    $display("%3d  reset=%b en=%b  pc=%h  instr=%h", cycle, reset, en, pc, instr);
    if (instr !== prog[pc[7:2]]) begin $display("  ERROR instr"); errors = errors + 1; end
    cycle = cycle + 1;
  end
  initial begin
    $dumpfile("fetch.vcd"); $dumpvars(0, tb_fetch);
    #22 reset = 0;
    repeat (5) @(posedge clk);
    en = 0; repeat (2) @(posedge clk); en = 1;            // pause for 2 cycles
    repeat (5) @(posedge clk); #1;
    if (pc !== 32'h28) begin $display("ERROR pc = %h after 10 steps, expected 00000028", pc); errors = errors + 1; end
    @(negedge clk);
    $display("fetch: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
