// tb_flopenr: the PC register - clock, asynchronous reset, clock ENABLE (automatic checks)
//   tests flopr (lecture) and flopenr (Lab 4, Lab 8) side by side
`timescale 1ns/1ps
module tb_flopenr;
  reg         clk = 0, reset = 1, en = 1;
  reg  [31:0] d = 0;
  wire [31:0] q, qe;
  integer errors = 0;
  flopr   #(32) dut0 (.clk(clk), .reset(reset), .d(d), .q(q));
  flopenr #(32) dut1 (.clk(clk), .reset(reset), .en(en), .d(d), .q(qe));
  always #5 clk = ~clk;                         // 10 ns period, rising edges at 5, 15, 25 ... ns
  task expect(input [31:0] e, input [31:0] ee);
    if (q !== e || qe !== ee) begin
      $display("%4t ERROR q=%h (exp %h)  qe=%h (exp %h)", $time, q, e, qe, ee); errors = errors + 1;
    end else $display("%4t q=%h  qe=%h  ok", $time, q, qe);
  endtask
  initial begin
    $dumpfile("flopenr.vcd"); $dumpvars(0, tb_flopenr);
    d = 32'h4;  #12 expect(32'h0,  32'h0);        // reset active: both stay 0
    reset = 0;  #10 expect(32'h4,  32'h4);        // edge at 15 ns: q = d
    d = 32'h44; #3  expect(32'h4,  32'h4);        // d changed, no edge yet
                #7  expect(32'h44, 32'h44);       // edge at 25 ns
    en = 0; d = 32'h88; #10 expect(32'h88, 32'h44);  // edge at 35 ns: flopenr HOLDS (en = 0)
    en = 1;     #10 expect(32'h88, 32'h88);       // edge at 45 ns: enabled again
    reset = 1;  #1  expect(32'h0,  32'h0);        // asynchronous reset: at once
    $display("flopr/flopenr: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
