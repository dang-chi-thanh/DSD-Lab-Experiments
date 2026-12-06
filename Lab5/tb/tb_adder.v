// tb_adder: automatic testbench, corner cases + 1000 random vectors
`timescale 1ns/1ps
module tb_adder;
  reg  [31:0] a, b;
  wire [31:0] y;
  integer i, errors = 0;
  adder dut (.a(a), .b(b), .y(y));
  task check;                                // reference model: a + b
    begin
      #1;
      if (y !== a + b) begin
        $display("ERROR: %h + %h = %h (expected %h)", a, b, y, a + b);
        errors = errors + 1;
      end
    end
  endtask
  initial begin
    a = 0;            b = 4;            check;   // PC + 4 after reset
    a = 32'hFFFFFFFC; b = 4;            check;   // wraps around to 0
    a = 32'h00000020; b = 32'hFFFFFFE0; check;   // + negative offset
    a = 32'h7FFFFFFF; b = 1;            check;   // carry into bit 31
    for (i = 0; i < 1000; i = i + 1) begin
      a = $random; b = $random; check;
    end
    $display("adder: 1004 tests, %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
