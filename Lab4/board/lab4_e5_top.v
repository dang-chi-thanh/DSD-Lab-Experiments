`timescale 1ns/1ps
// lab4_e5_top: Experiment 5 - instruction fetch: PC -> instruction memory -> instruction
//   KEY0 = one step (SW17 = 0)   SW17 = 1: run, one step per second   KEY1 = reset
//   HEX7-0 = instr (SW16 = 0) or pc (SW16 = 1)   LEDR7-0 = pc[7:0]
module lab4_e5_top (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
           output [17:0] LEDR, output [8:0] LEDG,
           output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire        step, tick, en;
  wire [31:0] pc, instr;
  key_pulse kp (.clk(CLOCK_50), .rst_n(KEY[1]), .key_n(KEY[0]), .pulse(step), .pressed());
  tick_gen #(50_000_000) tg (.clk(CLOCK_50), .rst_n(KEY[1]), .tick(tick));
  assign en = SW[17] ? tick : step;
  fetch #(.FILE("lab4_prog.dat")) fu (.clk(CLOCK_50), .reset(~KEY[1]), .en(en), .pc(pc), .instr(instr));
  wire [31:0] show = SW[16] ? pc : instr;
  assign LEDR = {SW[17], SW[16], 8'b0, pc[7:0]};
  assign LEDG = 9'b0;
  // ---- eight hex displays: HEX7 (left) ... HEX0 (right) show the 32-bit value show
  hex7seg h7 (.hex(show[31:28]), .seg(HEX7));  hex7seg h6 (.hex(show[27:24]), .seg(HEX6));
  hex7seg h5 (.hex(show[23:20]), .seg(HEX5));  hex7seg h4 (.hex(show[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(show[15:12]), .seg(HEX3));  hex7seg h2 (.hex(show[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),   .seg(HEX1));  hex7seg h0 (.hex(show[3:0]),   .seg(HEX0));
endmodule
