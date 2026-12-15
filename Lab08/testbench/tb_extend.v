`timescale 1ns/1ps
// tb_extend: unit test of the immediate extension unit (Lab Exercise 2)
//   immediates taken from the instructions of riscvtest.s and two extra cases
module tb_extend;
  reg  [31:0] instr;
  reg  [1:0]  immsrc;
  wire [31:0] immext;
  integer     errors = 0;

  extend dut(instr[31:7], immsrc, immext);

  task t(input [31:0] i, input [1:0] s, input [31:0] exp, input [8*22-1:0] name);
    begin
      instr = i; immsrc = s; #1;
      if (immext === exp)
        $display("ok   %s instr=%h immsrc=%b  ImmExt=%h (%0d)", name, i, s, immext, $signed(immext));
      else begin
        $display("FAIL %s instr=%h immsrc=%b  ImmExt=%h expected %h", name, i, s, immext, exp);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("logs/tb_extend.vcd"); $dumpvars(0, tb_extend);
    //   instruction           immsrc  expected      name
    t(32'h00500113, 2'b00, 32'h00000005, "addi x2,x0,5      (I)");
    t(32'hFF718393, 2'b00, 32'hFFFFFFF7, "addi x7,x3,-9     (I)");
    t(32'h06002103, 2'b00, 32'h00000060, "lw x2,96(x0)      (I)");
    t(32'h0471AA23, 2'b01, 32'h00000054, "sw x7,84(x3)      (S)");
    t(32'h0221A023, 2'b01, 32'h00000020, "sw x2,0x20(x3)    (S)");
    t(32'h02728863, 2'b10, 32'h00000030, "beq x5,x7,+48     (B)");
    t(32'h00020463, 2'b10, 32'h00000008, "beq x4,x0,+8      (B)");
    t(32'hFE210EE3, 2'b10, 32'hFFFFFFFC, "beq x2,x2,-4      (B)");
    t(32'h008001EF, 2'b11, 32'h00000008, "jal x3,+8         (J)");
    t(32'hFF9FF0EF, 2'b11, 32'hFFFFFFF8, "jal x1,-8         (J)");
    if (errors == 0) $display("PASS tb_extend"); else $display("FAIL tb_extend: %0d errors", errors);
    $finish;
  end
endmodule
