// tb_rtype_dp: Experiment 10 - register file + ALU executing R-type operations (automatic)
//   repeats the R-type part of lab4_prog: $t0 = 32, $t1 = 55, then and, or, add, sub, slt
`timescale 1ns/1ps
module tb_rtype_dp;
  reg         clk = 0, we = 0, load = 0;
  reg  [4:0]  rs = 0, rt = 0, rd = 0;
  reg  [2:0]  alucontrol = 0;
  reg  [31:0] imm = 0;
  wire [31:0] srca, srcb, aluout, rdval;
  wire        zero;
  integer errors = 0;
  localparam AND = 3'b000, OR = 3'b001, ADD = 3'b010, SUB = 3'b110, SLT = 3'b111;
  rtype_dp dut (.clk(clk), .we(we), .load(load), .rs(rs), .rt(rt), .rd(rd), .alucontrol(alucontrol),
                .imm(imm), .srca(srca), .srcb(srcb), .aluout(aluout), .rdval(rdval), .zero(zero));
  always #5 clk = ~clk;
  task ld(input [4:0] r, input [31:0] v); begin              // R[r] = v
    @(negedge clk) rd = r; imm = v; load = 1; we = 1; @(negedge clk) we = 0; load = 0; end
  endtask
  task ex(input [2:0] op, input [4:0] d, input [4:0] s, input [4:0] t, input [31:0] e); begin
    @(negedge clk) alucontrol = op; rd = d; rs = s; rt = t; #1;
    if (aluout !== e) begin $display("ERROR before write: aluout=%h exp %h", aluout, e); errors = errors + 1; end
    we = 1; @(negedge clk) we = 0; #1;
    if (rdval !== ((d == 0) ? 0 : e)) begin
      $display("ERROR R[%0d] = %h, expected %h", d, rdval, e); errors = errors + 1;
    end else $display("ok    op=%b  R[%0d] = R[%0d] op R[%0d] = %h", op, d, s, t, rdval);
  end endtask
  initial begin
    $dumpfile("rtype_dp.vcd"); $dumpvars(0, tb_rtype_dp);
    ld(8, 32); ld(9, 55);                                   // $t0 = 32, $t1 = 55
    ex(AND, 16,  8,  9, 32'd32);                            // and $s0, $t0, $t1
    ex(OR,  16,  8,  9, 32'd55);                            // or  $s0, $t0, $t1
    ex(ADD, 17,  8,  9, 32'd87);                            // add $s1, $t0, $t1
    ex(SUB, 18,  8,  9, -32'sd23);                          // sub $s2, $t0, $t1 = -23
    ex(SLT, 20, 18, 17, 32'd1);                             // slt $s4, $s2, $s1: -23 < 87
    ex(SLT, 20, 17, 18, 32'd0);                             // 87 < -23 ? no
    ex(SUB, 21, 16, 16, 32'd0);                             // x - x = 0
    if (zero !== 1) begin $display("ERROR zero flag"); errors = errors + 1; end
    ex(ADD,  0,  8,  9, 32'd87);                            // write to $0 is ignored
    $display("rtype_dp: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
