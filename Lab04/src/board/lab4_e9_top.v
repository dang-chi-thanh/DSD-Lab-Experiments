`timescale 1ns/1ps
// lab4_e9_top: Experiment 9 - the data memory (64 words)
//   SW13-8 = word number (byte address = word x 4)   SW7-0 = data to write
//   SW17 = write enable, KEY0 = write   HEX7-0 = ReadData at that address
module lab4_e9_top (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
           output [17:0] LEDR, output [8:0] LEDG,
           output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire        wr;
  wire [31:0] rd;
  key_pulse kp (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[0]), .pulse(wr), .pressed());
  dmem dm (.clk(CLOCK_50), .we(wr & SW[17]), .a({24'b0, SW[13:8], 2'b00}),
           .wd({24'b0, SW[7:0]}), .rd(rd), .a2(6'd0), .rd2());
  assign LEDR = SW;
  assign LEDG = {8'b0, SW[17]};
  // ---- eight hex displays: HEX7 (left) ... HEX0 (right) show the 32-bit value rd
  hex7seg h7 (.hex(rd[31:28]), .seg(HEX7));  hex7seg h6 (.hex(rd[27:24]), .seg(HEX6));
  hex7seg h5 (.hex(rd[23:20]), .seg(HEX5));  hex7seg h4 (.hex(rd[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(rd[15:12]), .seg(HEX3));  hex7seg h2 (.hex(rd[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(rd[7:4]),   .seg(HEX1));  hex7seg h0 (.hex(rd[3:0]),   .seg(HEX0));
endmodule
