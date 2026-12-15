`timescale 1ns/1ps
// top_de2: Lab Exercise 17 top level for the Terasic DE2 (Cyclone II EP2C35F672C6, 50 MHz)
//   controls as on the DE10-Lite (Table 17.1): KEY0 = reset, KEY1 = STEP (active low),
//   SW9 = run (slow clock), SW7..SW5 = sel, SW4..SW0 = register / memory address
//   The DE2 has eight digits: HEX7..HEX0 show all 32 bits of the selected value (SW8 not needed).
//   LEDR0 = StallD (= StallF), LEDR1 = FlushD, LEDR2 = FlushE,
//   LEDR7 = CPU clock, LEDR8 = MemWrite, LEDR9 = done                        (as on the DE10-Lite)
//   LEDG3..LEDG2 = ForwardAE, LEDG1..LEDG0 = ForwardBE                     (HEX4 of the DE10-Lite)
module top_de2 (input         CLOCK_50,
                input  [1:0]  KEY,                // push buttons, active low
                input  [17:0] SW,
                output [17:0] LEDR,
                output [8:0]  LEDG,
                output [6:0]  HEX0, HEX1, HEX2, HEX3,
                output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [6:0]  hz;                                 // {ForwardAE, ForwardBE, FlushE, FlushD, StallD}
  wire        mw, done, cclk;
  cpu_board #(.DIV(23), .DB(19), .MEMFILE("riscvtest64.txt"))
    board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9], SW[7:5], SW[4:0], value, hz, mw, done, cclk);
  hex7seg h0 (value[3:0],   HEX0);
  hex7seg h1 (value[7:4],   HEX1);
  hex7seg h2 (value[11:8],  HEX2);
  hex7seg h3 (value[15:12], HEX3);
  hex7seg h4 (value[19:16], HEX4);
  hex7seg h5 (value[23:20], HEX5);
  hex7seg h6 (value[27:24], HEX6);
  hex7seg h7 (value[31:28], HEX7);
  assign LEDR = {8'b0, done, mw, cclk, 4'b0, hz[2], hz[1], hz[0]};
  assign LEDG = {5'b0, hz[6:5], hz[4:3]};          // {ForwardAE, ForwardBE}
endmodule
