// tb_signext: automatic testbench for signext and sl2 with a table of vectors
`timescale 1ns/1ps
module tb_signext;
  reg  [15:0] imm;
  wire [31:0] se, sh;
  reg  [31:0] exp_se, exp_sh;
  integer errors = 0;
  signext dut1 (.a(imm), .y(se));
  sl2     dut2 (.a(se),  .y(sh));
  task t(input [15:0] i, input [31:0] e1, input [31:0] e2);
    begin
      imm = i; exp_se = e1; exp_sh = e2; #1;
      $display("imm=%h  signext=%h  sl2=%h  %s", imm, se, sh,
               (se === exp_se && sh === exp_sh) ? "ok" : "<-- ERROR");
      if (se !== exp_se || sh !== exp_sh) errors = errors + 1;
    end
  endtask
  initial begin
    t(16'h0005, 32'h00000005, 32'h00000014);   //  +5  ->  +20
    t(16'h7FFF, 32'h00007FFF, 32'h0001FFFC);   // largest positive
    t(16'hFFF7, 32'hFFFFFFF7, 32'hFFFFFFDC);   //  -9  ->  -36
    t(16'h8000, 32'hFFFF8000, 32'hFFFE0000);   // most negative
    t(16'h0001, 32'h00000001, 32'h00000004);   // beq offset 1 -> 4 bytes
    $display("signext/sl2: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
