`timescale 1ns/1ps
// tb_demos: simulation of the board demos of Lab Exercises 1, 2, 3 and 5 (fpga/lab_demos.v)
//   the printed tables are the expected displays on the FPGA kit
module tb_demos;
  reg  [9:0]  sw;
  reg         step = 0, reset = 1;
  wire [15:0] v1, v2, v3, v5;
  wire [9:0]  l1, l2, l3, l5;
  integer     i, errors = 0;
  lab1_demo d1 (step, reset, sw, v1, l1);
  lab2_demo d2 (sw, v2, l2);
  lab3_demo d3 (sw, v3, l3);
  lab5_demo d5 (sw, v5, l5);
  task press; begin #5 step = 1; #5 step = 0; end endtask
  initial begin
    $display("--- Lab 1 demo: d = SW5..0, en = SW8, clear = SW9, one STEP press per line ---");
    sw = 10'b01_00_000011; #1 reset = 0;
    press; $display("en=1 clr=0 d=03 : flopenrc=%h floprc=%h", v1[7:0], l1[7:0]);
    sw = 10'b00_00_000101; press; $display("en=0 clr=0 d=05 : flopenrc=%h floprc=%h  (stall)", v1[7:0], l1[7:0]);
    if (v1[7:0] !== 8'h03 || l1[7:0] !== 8'h05) errors = errors + 1;
    sw = 10'b10_00_000111; press; $display("en=0 clr=1 d=07 : flopenrc=%h floprc=%h  (clear has priority)", v1[7:0], l1[7:0]);
    if (v1[7:0] !== 8'h00 || l1[7:0] !== 8'h00) errors = errors + 1;
    $display("--- Lab 2 demo: SW5..2 = instruction, SW1..0 = ImmSrc ---");
    sw = {4'b0, 4'd1, 2'b00}; #1 $display("addi x7,x3,-9  ImmSrc=00 -> %h", v2); if (v2 !== 16'hFFF7) errors = errors + 1;
    sw = {4'b0, 4'd3, 2'b01}; #1 $display("sw x7,84(x3)   ImmSrc=01 -> %h", v2); if (v2 !== 16'h0054) errors = errors + 1;
    sw = {4'b0, 4'd7, 2'b10}; #1 $display("beq x2,x2,-4   ImmSrc=10 -> %h", v2); if (v2 !== 16'hFFFC) errors = errors + 1;
    sw = {4'b0, 4'd8, 2'b11}; #1 $display("jal x3,+8      ImmSrc=11 -> %h", v2); if (v2 !== 16'h0008) errors = errors + 1;
    sw = {4'b0, 4'd7, 2'b00}; #1 $display("beq x2,x2,-4   ImmSrc=00 -> %h  (wrong format chosen)", v2);
    $display("--- Lab 3 demo: a = SW2..0, b = SW5..3, ALUControl = SW8..6 ---");
    sw = {1'b0, 3'b000, 3'b010, 3'b011}; #1 $display(" 3 +  2 = %h zero=%b", v3, l3[9]); if (v3 !== 16'h0005) errors = errors + 1;
    sw = {1'b0, 3'b001, 3'b011, 3'b011}; #1 $display(" 3 -  3 = %h zero=%b", v3, l3[9]); if (v3 !== 16'h0000 || !l3[9]) errors = errors + 1;
    sw = {1'b0, 3'b001, 3'b011, 3'b001}; #1 $display(" 1 -  3 = %h zero=%b", v3, l3[9]); if (v3 !== 16'hFFFE) errors = errors + 1;
    sw = {1'b0, 3'b101, 3'b001, 3'b100}; #1 $display("-4 <  1 = %h zero=%b (slt)", v3, l3[9]); if (v3 !== 16'h0001) errors = errors + 1;
    sw = {1'b0, 3'b010, 3'b110, 3'b011}; #1 $display(" 3 & -2 = %h zero=%b", v3, l3[9]); if (v3 !== 16'h0002) errors = errors + 1;
    $display("--- Lab 5 demo: SW3..0 = instruction; LED9..1 = RegW ImmSrc ALUSrc MemW ResSrc Br J ---");
    for (i = 0; i < 14; i = i + 1) begin
      sw = i; #1 $display("instr %2d : LED9..1 = %b  ALUControl = %b", i, l5[9:1], v5[2:0]);
    end
    sw = 0; #1 if (l5 !== 10'b1_00_1_0_01_0_0_0) errors = errors + 1;
    sw = 12; #1 if (l5 !== 10'b1_11_0_0_10_0_1_0) errors = errors + 1;
    if (errors == 0) $display("PASS tb_demos"); else $display("FAIL tb_demos: %0d errors", errors);
    $finish;
  end
endmodule
