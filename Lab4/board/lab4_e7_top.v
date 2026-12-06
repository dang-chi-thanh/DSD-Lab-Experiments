`timescale 1ns/1ps
// lab4_e7_top: Experiment 7 - the register file (32 x 32 bits)
//   SW17-13 = A (write register and read port 1)   SW12-8 = B (read port 2)   SW7-0 = data
//   KEY0 = write: R[A] = data   HEX7-4 = R[A][15:0]   HEX3-0 = R[B][15:0]
module lab4_e7_top (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
           output [17:0] LEDR, output [8:0] LEDG,
           output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire        wr;
  wire [31:0] rd1, rd2;
  key_pulse kp (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[0]), .pulse(wr), .pressed());
  regfile rf (.clk(CLOCK_50), .we3(wr), .ra1(SW[17:13]), .ra2(SW[12:8]), .wa3(SW[17:13]),
              .wd3({24'b0, SW[7:0]}), .rd1(rd1), .rd2(rd2), .ra3(5'd0), .rd3());
  wire [31:0] show = {rd1[15:0], rd2[15:0]};
  assign LEDR = SW;
  assign LEDG = {8'b0, ~KEY[0]};
  // ---- eight hex displays: HEX7 (left) ... HEX0 (right) show the 32-bit value show
  hex7seg h7 (.hex(show[31:28]), .seg(HEX7));  hex7seg h6 (.hex(show[27:24]), .seg(HEX6));
  hex7seg h5 (.hex(show[23:20]), .seg(HEX5));  hex7seg h4 (.hex(show[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(show[15:12]), .seg(HEX3));  hex7seg h2 (.hex(show[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),   .seg(HEX1));  hex7seg h0 (.hex(show[3:0]),   .seg(HEX0));
endmodule
