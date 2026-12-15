`timescale 1ns/1ps
// tb_mux: unit test of mux2, mux3 and adder (Lab Exercise 2)
module tb_mux;
  reg  [31:0] d0, d1, d2, a, b;
  reg         s2;
  reg  [1:0]  s3;
  wire [31:0] y2, y3, sum;
  integer     errors = 0, i;

  mux2  #(32) u_m2 (d0, d1, s2, y2);
  mux3  #(32) u_m3 (d0, d1, d2, s3, y3);
  adder       u_ad (a, b, sum);

  task chk(input [31:0] got, exp, input [8*28-1:0] name);
    if (got === exp) $display("ok   %s y=%h", name, got);
    else begin $display("FAIL %s y=%h expected %h", name, got, exp); errors = errors + 1; end
  endtask

  initial begin
    d0 = 32'h11111111; d1 = 32'h22222222; d2 = 32'h33333333;
    s2 = 0; #1 chk(y2, d0, "mux2 s=0  -> d0             ");
    s2 = 1; #1 chk(y2, d1, "mux2 s=1  -> d1             ");
    s3 = 2'b00; #1 chk(y3, d0, "mux3 s=00 -> d0 (register)  ");
    s3 = 2'b01; #1 chk(y3, d1, "mux3 s=01 -> d1 (from W)    ");
    s3 = 2'b10; #1 chk(y3, d2, "mux3 s=10 -> d2 (from M)    ");
    s3 = 2'b11; #1 chk(y3, d2, "mux3 s=11 -> d2 (unused)    ");
    a = 32'h00000040; b = 32'd4;  #1 chk(sum, 32'h44, "adder PC+4  0x40+4         ");
    a = 32'h00000020; b = -32'd8; #1 chk(sum, 32'h18, "adder PC+imm 0x20+(-8)     ");
    a = 32'hFFFFFFFC; b = 32'd4;  #1 chk(sum, 32'h0,  "adder wrap-around          ");
    for (i = 0; i < 1000; i = i + 1) begin            // random check of the adder
      a = $random; b = $random; #1;
      if (sum !== a + b) begin errors = errors + 1; $display("FAIL adder %h+%h", a, b); end
    end
    $display("     1000 random additions checked");
    if (errors == 0) $display("PASS tb_mux"); else $display("FAIL tb_mux: %0d errors", errors);
    $finish;
  end
endmodule
