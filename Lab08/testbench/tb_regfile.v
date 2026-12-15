`timescale 1ns/1ps
// tb_regfile: unit test of the pipelined register file (Lab Exercise 4)
//   checks: x0 = 0, write then read, two read ports, and the half-cycle timing:
//   a register written on the FALLING edge can be read in the second half of the same cycle
module tb_regfile;
  reg         clk = 0, we3;
  reg  [4:0]  a1, a2, a3;
  reg  [31:0] wd3;
  wire [31:0] rd1, rd2;
  integer     errors = 0, i;

  regfile dut(clk, we3, a1, a2, a3, wd3, rd1, rd2);
  always #5 clk = ~clk;                       // rising edges at 5, 15 ...; falling edges at 10, 20 ...

  task chk(input [31:0] got, exp, input [8*44-1:0] name);
    if (got === exp) $display("ok   %s %h", name, got);
    else begin $display("FAIL %s %h expected %h", name, got, exp); errors = errors + 1; end
  endtask

  initial begin
    $dumpfile("logs/tb_regfile.vcd"); $dumpvars(0, tb_regfile);
    we3 = 0; a1 = 0; a2 = 0; a3 = 0; wd3 = 0;
    // write x1..x31 with 0x01010101 * i  (one register per clock cycle)
    for (i = 1; i < 32; i = i + 1) begin
      @(posedge clk); we3 = 1; a3 = i; wd3 = 32'h01010101 * i;
    end
    @(posedge clk); a3 = 0; wd3 = 32'hFFFFFFFF;     // attempt to write x0
    @(posedge clk); we3 = 0;
    a1 = 0;  #1 chk(rd1, 32'h0,        "x0 reads 0 after a write to it (hard-wired)");
    a1 = 5;  a2 = 31; #1 chk(rd1, 32'h05050505, "rd1 = x5                                   ");
                         chk(rd2, 32'h1F1F1F1F, "rd2 = x31 (both ports read simultaneously)");
    // half-cycle timing: write x9 = CAFEF00D, read x9 in the same cycle
    @(posedge clk); #1 we3 = 1; a3 = 9; wd3 = 32'hCAFEF00D; a1 = 9;
    #2 $display("     t=%0t first half : rd1(x9)", $time);
       chk(rd1, 32'h09090909, "first half  (before falling edge), old value");
    #4 $display("     t=%0t second half: rd1(x9)", $time);
       chk(rd1, 32'hCAFEF00D, "second half (after falling edge), new value ");
    @(posedge clk); we3 = 0;
    for (i = 1; i < 32; i = i + 1) begin             // all other registers unchanged
      a2 = i; #1;
      if (i != 9 && rd2 !== 32'h01010101 * i) begin errors = errors + 1; $display("FAIL x%0d", i); end
    end
    $display("     all 31 registers read back");
    if (errors == 0) $display("PASS tb_regfile"); else $display("FAIL tb_regfile: %0d errors", errors);
    $finish;
  end
endmodule
