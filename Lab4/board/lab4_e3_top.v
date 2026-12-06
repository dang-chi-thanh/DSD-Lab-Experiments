`timescale 1ns/1ps
// lab4_e3_top: Experiment 3 - PC = PC + 4
//   KEY0 = one step (SW17 = 0)   SW17 = 1: run, one step per second   KEY1 = reset
//   HEX7-4 = pc[15:0]   HEX3-0 = pcplus4[15:0]   LEDG0 = toggles on every step
module lab4_e3_top (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
           output [17:0] LEDR, output [8:0] LEDG,
           output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire        step, tick, en;
  wire [31:0] pc, pcplus4;
  reg         blink = 1'b0;
  key_pulse kp (.clk(CLOCK_50), .rst_n(KEY[1]), .key_n(KEY[0]), .pulse(step), .pressed());
  tick_gen #(50_000_000) tg (.clk(CLOCK_50), .rst_n(KEY[1]), .tick(tick));
  assign en = SW[17] ? tick : step;              // clock ENABLE - the clock is always CLOCK_50
  pc_inc pcu (.clk(CLOCK_50), .reset(~KEY[1]), .en(en), .pc(pc), .pcplus4(pcplus4));
  always @(posedge CLOCK_50) if (en) blink <= ~blink;
  wire [31:0] show = {pc[15:0], pcplus4[15:0]};
  assign LEDR = {SW[17], 9'b0, pc[7:0]};
  assign LEDG = {8'b0, blink};
  // ---- eight hex displays: HEX7 (left) ... HEX0 (right) show the 32-bit value show
  hex7seg h7 (.hex(show[31:28]), .seg(HEX7));  hex7seg h6 (.hex(show[27:24]), .seg(HEX6));
  hex7seg h5 (.hex(show[23:20]), .seg(HEX5));  hex7seg h4 (.hex(show[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(show[15:12]), .seg(HEX3));  hex7seg h2 (.hex(show[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),   .seg(HEX1));  hex7seg h0 (.hex(show[3:0]),   .seg(HEX0));
endmodule
