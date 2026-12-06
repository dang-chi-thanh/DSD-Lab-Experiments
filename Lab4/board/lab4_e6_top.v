`timescale 1ns/1ps
// lab4_e6_top: Experiment 6 - sign extension, shift left 2 and the 2:1 multiplexer
//   SW15-0 = 16-bit immediate   SW17 = mux select: 0 -> SignImm, 1 -> SignImm << 2
//   HEX7-0 = y (32 bits)
module lab4_e6_top (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
           output [17:0] LEDR, output [8:0] LEDG,
           output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [31:0] signimm, signimmsh, y;
  signext    se  (.a(SW[15:0]), .y(signimm));
  sl2        sh  (.a(signimm), .y(signimmsh));
  mux2 #(32) mux (.d0(signimm), .d1(signimmsh), .s(SW[17]), .y(y));
  assign LEDR = SW;
  assign LEDG = 9'b0;
  // ---- eight hex displays: HEX7 (left) ... HEX0 (right) show the 32-bit value y
  hex7seg h7 (.hex(y[31:28]), .seg(HEX7));  hex7seg h6 (.hex(y[27:24]), .seg(HEX6));
  hex7seg h5 (.hex(y[23:20]), .seg(HEX5));  hex7seg h4 (.hex(y[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(y[15:12]), .seg(HEX3));  hex7seg h2 (.hex(y[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(y[7:4]),   .seg(HEX1));  hex7seg h0 (.hex(y[3:0]),   .seg(HEX0));
endmodule
