`timescale 1ns/1ps
// lab_demos.v - small board designs for Lab Exercises 0, 1, 2, 3 and 5
//   all demos use only 10 switches (SW9..SW0) so that they fit both kits;
//   'value' (16 bits) is shown on four hexadecimal digits, 'leds' on LED9..LED0
//   the clock of lab1_demo is the debounced STEP button (one press = one rising edge)

// Lab Exercise 0: switches to LEDs and to the digits
module lab0_demo (input [9:0] sw, output [15:0] value, output [9:0] leds);
  assign value = {6'b0, sw};
  assign leds  = sw;
endmodule

// Lab Exercise 1: the four pipeline-register types on the STEP button
//   sw5..0 = d, sw8 = en, sw9 = clear; digits: d (left pair) and flopenrc q (right pair)
//   LED7..0 = floprc q (only clear), LED9 = en, LED8 = clear
module lab1_demo (input clk_step, input reset, input [9:0] sw, output [15:0] value, output [9:0] leds);
  wire [7:0] d = {2'b00, sw[5:0]};
  wire [7:0] qenc, qrc;
  flopenrc #(8) r_enc (clk_step, reset, sw[9], sw[8], d, qenc);
  floprc   #(8) r_rc  (clk_step, reset, sw[9], d, qrc);
  assign value = {d, qenc};
  assign leds  = {sw[8], sw[9], qrc};
endmodule

// Lab Exercise 2: the extend unit applied to the instructions of riscvtest
//   sw5..2 select one of 16 instructions, sw1..0 = ImmSrc; digits = ImmExt[15:0], LED9 = sign bit
module lab2_demo (input [9:0] sw, output [15:0] value, output [9:0] leds);
  reg  [31:0] instr;
  wire [31:0] immext;
  always @(*)
    case (sw[5:2])
      4'd0:  instr = 32'h00500113;  4'd1:  instr = 32'hFF718393;  4'd2:  instr = 32'h06002103;  4'd3:  instr = 32'h0471AA23;
      4'd4:  instr = 32'h0221A023;  4'd5:  instr = 32'h02728863;  4'd6:  instr = 32'h00020463;  4'd7:  instr = 32'hFE210EE3;
      4'd8:  instr = 32'h008001EF;  4'd9:  instr = 32'hFF9FF0EF;  4'd10: instr = 32'h00C00193;  4'd11: instr = 32'h00100113;
      4'd12: instr = 32'h80000013;  4'd13: instr = 32'h7FF00013;  4'd14: instr = 32'h80000063;  default: instr = 32'h800000EF;
    endcase
  extend ext (instr[31:7], sw[1:0], immext);
  assign value = immext[15:0];
  assign leds  = {immext[31], 9'b0};
endmodule

// Lab Exercise 3: a 3-bit signed calculator built from the 32-bit ALU
//   a = sw2..0, b = sw5..3 (two's complement, -4..3), ALUControl = sw8..6
//   digits = result[15:0] (negative results appear as FFFx), LED9 = zero, LED2..0 = result[2:0]
module lab3_demo (input [9:0] sw, output [15:0] value, output [9:0] leds);
  wire [31:0] a = {{29{sw[2]}}, sw[2:0]};
  wire [31:0] b = {{29{sw[5]}}, sw[5:3]};
  wire [31:0] y;
  wire        zero;
  alu u (a, b, sw[8:6], y, zero);
  assign value = y[15:0];
  assign leds  = {zero, 6'b0, y[2:0]};
endmodule

// Lab Exercise 5: the main decoder and the ALU decoder on the switches
//   sw3..0 select an instruction (0 lw, 1 sw, 2 add, 3 sub, 4 and, 5 or, 6 slt, 7 beq,
//   8 addi, 9 andi, 10 ori, 11 slti, 12 jal, 13..15 bubble)
//   LED9..0 = {RegWrite, ImmSrc[1:0], ALUSrc, MemWrite, ResultSrc[1:0], Branch, Jump, 0}
//   digits  = {instruction number, 0, 0, ALUControl}
module lab5_demo (input [9:0] sw, output [15:0] value, output [9:0] leds);
  reg  [6:0] op; reg [2:0] f3; reg f7;
  wire [1:0] ResultSrc, ImmSrc, ALUOp;
  wire       MemWrite, Branch, ALUSrc, RegWrite, Jump;
  wire [2:0] ALUControl;
  always @(*)
    case (sw[3:0])
      4'd0:  {op, f3, f7} = {7'b0000011, 3'b010, 1'b0};   4'd1:  {op, f3, f7} = {7'b0100011, 3'b010, 1'b0};
      4'd2:  {op, f3, f7} = {7'b0110011, 3'b000, 1'b0};   4'd3:  {op, f3, f7} = {7'b0110011, 3'b000, 1'b1};
      4'd4:  {op, f3, f7} = {7'b0110011, 3'b111, 1'b0};   4'd5:  {op, f3, f7} = {7'b0110011, 3'b110, 1'b0};
      4'd6:  {op, f3, f7} = {7'b0110011, 3'b010, 1'b0};   4'd7:  {op, f3, f7} = {7'b1100011, 3'b000, 1'b0};
      4'd8:  {op, f3, f7} = {7'b0010011, 3'b000, 1'b0};   4'd9:  {op, f3, f7} = {7'b0010011, 3'b111, 1'b0};
      4'd10: {op, f3, f7} = {7'b0010011, 3'b110, 1'b0};   4'd11: {op, f3, f7} = {7'b0010011, 3'b010, 1'b0};
      4'd12: {op, f3, f7} = {7'b1101111, 3'b000, 1'b0};   default: {op, f3, f7} = {7'b0000000, 3'b000, 1'b0};
    endcase
  maindec md (op, ResultSrc, MemWrite, Branch, ALUSrc, RegWrite, Jump, ImmSrc, ALUOp);
  aludec  ad (op[5], f3, f7, ALUOp, ALUControl);
  assign leds  = {RegWrite, ImmSrc, ALUSrc, MemWrite, ResultSrc, Branch, Jump, 1'b0};
  assign value = {sw[3:0], 8'h00, 1'b0, ALUControl};
endmodule
