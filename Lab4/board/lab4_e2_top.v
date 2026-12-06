`timescale 1ns/1ps
// lab4_e2_top: Experiment 2 - the 32-bit adder on the DE2-115
//   a = SW15-8, b = SW7-0, both sign-extended to 32 bits (two's complement, -128 ... 127)
//   HEX7-6 = a[7:0]  HEX5-4 = b[7:0]  HEX3-0 = y[15:0] (SW17 = 0) or y[31:16] (SW17 = 1)
module lab4_e2_top (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
           output [17:0] LEDR, output [8:0] LEDG,
           output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [31:0] a = {{24{SW[15]}}, SW[15:8]};      // sign extension: copy bit 7
  wire [31:0] b = {{24{SW[7]}},  SW[7:0]};
  wire [31:0] y;
  adder add (.a(a), .b(b), .y(y));
  wire [31:0] show = {a[7:0], b[7:0], SW[17] ? y[31:16] : y[15:0]};
  assign LEDR = SW;
  assign LEDG = 9'b0;
  // ---- eight hex displays: HEX7 (left) ... HEX0 (right) show the 32-bit value show
  hex7seg h7 (.hex(show[31:28]), .seg(HEX7));  hex7seg h6 (.hex(show[27:24]), .seg(HEX6));
  hex7seg h5 (.hex(show[23:20]), .seg(HEX5));  hex7seg h4 (.hex(show[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(show[15:12]), .seg(HEX3));  hex7seg h2 (.hex(show[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),   .seg(HEX1));  hex7seg h0 (.hex(show[3:0]),   .seg(HEX0));
endmodule
