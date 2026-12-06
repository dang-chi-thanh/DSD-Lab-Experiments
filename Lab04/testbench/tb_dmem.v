// tb_dmem: Experiment 9 - data memory (automatic checks)
`timescale 1ns/1ps
module tb_dmem;
  reg         clk = 0, we = 0;
  reg  [31:0] a = 0, wd = 0;
  wire [31:0] rd;
  integer i, errors = 0;
  dmem dut (.clk(clk), .we(we), .a(a), .wd(wd), .rd(rd), .a2(6'd0), .rd2());
  always #5 clk = ~clk;
  task wr(input [31:0] ad, input [31:0] d); begin
    @(negedge clk) a = ad; wd = d; we = 1; @(negedge clk) we = 0; end
  endtask
  task chk(input [31:0] ad, input [31:0] e); begin
    a = ad; #1;
    if (rd !== e) begin $display("ERROR mem[%0d] = %h, expected %h", ad, rd, e); errors = errors + 1; end
    else $display("ok    mem[%0d] = %h", ad, rd);
  end endtask
  initial begin
    $dumpfile("dmem.vcd"); $dumpvars(0, tb_dmem);
    chk(4, 0);                                         // not written yet: 0
    wr(4, 32'd55); wr(8, 32'd32); wr(252, 32'hCAFEF00D); // the two sw of lab4_prog + the last word
    chk(4, 55); chk(8, 32); chk(252, 32'hCAFEF00D);
    chk(5, 55);                                        // bits [1:0] are ignored: 5 reads word 1
    a = 8; wd = 32'hFFFFFFFF; #12; chk(8, 32);         // we = 0 for a whole clock: no write
    for (i = 0; i < 64; i = i + 1) wr(i * 4, i * 3);   // fill all 64 words
    for (i = 0; i < 64; i = i + 1) begin
      a = i * 4; #1; if (rd !== i * 3) begin errors = errors + 1; $display("ERROR word %0d", i); end
    end
    $display("dmem: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
