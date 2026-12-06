// tb_fetch: MANUAL testbench for the fetch unit - prints PC and instruction every cycle;
//           compare them with the program listing (memfile.lst)
`timescale 1ns/1ps
module tb_fetch;
  reg         clk, reset;
  wire [31:0] pc, instr;
  integer cycle = 0;
  fetch #(.FILE("memfile.dat")) dut (.clk(clk), .reset(reset), .pc(pc), .instr(instr));
  initial begin reset = 1; #22; reset = 0; end            // reset for the first 22 ns
  always  begin clk = 1; #5; clk = 0; #5; end             // 10 ns clock
  initial begin
    $dumpfile("fetch.vcd"); $dumpvars(0, tb_fetch);
    $display("cycle  reset  pc        instr");
  end
  always @(negedge clk) begin                             // print in the middle of each cycle
    $display("%3d      %b    %h  %h", cycle, reset, pc, instr);
    cycle = cycle + 1;
    if (cycle == 10) $finish;
  end
endmodule
