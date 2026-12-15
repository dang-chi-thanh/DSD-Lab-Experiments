`timescale 1ns/1ps
// tb_mem: unit test of the instruction memory (ROM) and data memory (RAM) (Lab Exercise 4)
module tb_mem;
  reg         clk = 0, we;
  reg  [31:0] pc, a, wd;
  wire [31:0] instr, rd;
  integer     errors = 0, i;
  reg  [31:0] exp_prog [0:20];

  imem #("riscvtest.txt") u_imem (pc, instr);
  dmem                    u_dmem (clk, we, a, wd, rd);
  always #5 clk = ~clk;

  initial begin
    $dumpfile("logs/tb_mem.vcd"); $dumpvars(0, tb_mem);
    $readmemh("riscvtest.txt", exp_prog);
    // instruction memory: read the 21 words of riscvtest
    for (i = 0; i < 21; i = i + 1) begin
      pc = 4 * i; #1;
      if (instr !== exp_prog[i]) begin errors = errors + 1; $display("FAIL imem[%h]=%h", pc, instr); end
      else if (i < 4 || i > 18) $display("ok   imem  PC=%h  instr=%h", pc, instr);
    end
    pc = 32'h54; #1 $display("     imem  PC=%h  instr=%h (unused word: nop)", pc, instr);
    if (instr !== 32'h00000013) errors = errors + 1;
    // data memory: write on the rising edge only when we = 1, combinational read
    we = 0; a = 96; wd = 7; @(posedge clk); #1;
    $display("     dmem  we=0 a=96 wd=7 -> after edge rd=%h (not written)", rd);
    we = 1; #1 $display("     dmem  we=1 before the edge rd=%h (write waits for the edge)", rd);
    @(posedge clk); #1;
    if (rd === 32'd7) $display("ok   dmem  we=1 a=96 wd=7 -> after edge rd=%h", rd);
    else begin errors = errors + 1; $display("FAIL dmem write 96"); end
    a = 100; wd = 25; @(posedge clk); #1 we = 0;
    a = 96;  #1 if (rd !== 7)  errors = errors + 1; else $display("ok   dmem  read a=96  rd=%h", rd);
    a = 100; #1 if (rd !== 25) errors = errors + 1; else $display("ok   dmem  read a=100 rd=%h", rd);
    a = 98;  #1 $display("     dmem  read a=98  rd=%h (a[1:0] ignored: word address 24)", rd);
    if (errors == 0) $display("PASS tb_mem"); else $display("FAIL tb_mem: %0d errors", errors);
    $finish;
  end
endmodule
