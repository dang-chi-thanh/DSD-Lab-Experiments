`timescale 1ns/1ps
// lab4_e4_top: Experiment 4 - the instruction memory (64 words, loaded from lab4_prog.dat)
//   SW5-0 = word number (byte address = SW5-0 x 4)   HEX7-0 = the instruction stored there
module lab4_e4_top (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
           output [17:0] LEDR, output [8:0] LEDG,
           output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [31:0] instr;
  imem #(.FILE("lab4_prog.dat")) im (.a(SW[5:0]), .rd(instr));
  assign LEDR = SW;
  assign LEDG = 9'b0;
  // ---- eight hex displays: HEX7 (left) ... HEX0 (right) show the 32-bit value instr
  hex7seg h7 (.hex(instr[31:28]), .seg(HEX7));  hex7seg h6 (.hex(instr[27:24]), .seg(HEX6));
  hex7seg h5 (.hex(instr[23:20]), .seg(HEX5));  hex7seg h4 (.hex(instr[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(instr[15:12]), .seg(HEX3));  hex7seg h2 (.hex(instr[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(instr[7:4]),   .seg(HEX1));  hex7seg h0 (.hex(instr[3:0]),   .seg(HEX0));
endmodule
