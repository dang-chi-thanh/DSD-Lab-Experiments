`timescale 1ns/1ps
// tb_flops: unit test of the four pipeline-register types (Lab Exercise 1)
//   flopr    : reset only                     (Memory and Writeback registers)
//   flopenr  : reset + enable                 (PC register, stalled by StallF)
//   floprc   : reset + synchronous clear      (Execute register, flushed by FlushE)
//   flopenrc : reset + enable + clear         (Decode register, StallD and FlushD)
module tb_flops;
  reg        clk = 0, reset, en, clear;
  reg  [7:0] d;
  wire [7:0] qr, qen, qrc, qenc;
  integer    errors = 0;

  flopr    #(8) u_r   (clk, reset, d, qr);
  flopenr  #(8) u_en  (clk, reset, en, d, qen);
  floprc   #(8) u_rc  (clk, reset, clear, d, qrc);
  flopenrc #(8) u_enc (clk, reset, clear, en, d, qenc);

  always #5 clk = ~clk;                       // 10 ns clock, rising edges at 5, 15, 25 ...

  task check(input [7:0] er, een, erc, eenc, input [8*10-1:0] name);
    begin
      if (qr === er && qen === een && qrc === erc && qenc === eenc)
        $display("ok   %s: rst=%b en=%b clr=%b d=%h | flopr=%h flopenr=%h floprc=%h flopenrc=%h",
                 name, reset, en, clear, d, qr, qen, qrc, qenc);
      else begin
        $display("FAIL %s: got %h %h %h %h expected %h %h %h %h",
                 name, qr, qen, qrc, qenc, er, een, erc, eenc);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("logs/tb_flops.vcd"); $dumpvars(0, tb_flops);
    reset = 1; en = 1; clear = 0; d = 8'hAA; #12;
    check(8'h00, 8'h00, 8'h00, 8'h00, "reset     ");
    reset = 0; @(negedge clk);                          // rising edge: all load AA
    check(8'hAA, 8'hAA, 8'hAA, 8'hAA, "load AA   ");
    d = 8'h55; en = 0; @(negedge clk);                  // en = 0: enable types hold (stall)
    check(8'h55, 8'hAA, 8'h55, 8'hAA, "stall     ");
    d = 8'h77; en = 1; clear = 1; @(negedge clk);       // clear = 1: clear types load 0 (flush)
    check(8'h77, 8'h77, 8'h00, 8'h00, "flush     ");
    d = 8'h99; en = 0; clear = 1; @(negedge clk);       // clear has priority over en
    check(8'h99, 8'h77, 8'h00, 8'h00, "clr > en  ");
    d = 8'h3C; en = 1; clear = 0; @(negedge clk);
    check(8'h3C, 8'h3C, 8'h3C, 8'h3C, "load 3C   ");
    #2 reset = 1; #1;                                   // asynchronous reset, between edges
    check(8'h00, 8'h00, 8'h00, 8'h00, "async rst ");
    reset = 0;
    if (errors == 0) $display("PASS tb_flops"); else $display("FAIL tb_flops: %0d errors", errors);
    $finish;
  end
endmodule
