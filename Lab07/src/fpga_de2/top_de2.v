// top_de2: Lab Exercise 13 top level for the Terasic DE2 (Cyclone II EP2C35F672C6, 50 MHz)
//   KEY[0] = reset, KEY[1] = step (active low), SW[9] = run, SW[7:5] = sel, SW[4:0] = addr
//   The DE2 has 8 digits: HEX7..HEX0 show all 32 bits of the selected value (SW[8] not needed)
//   LEDR[0] = StallD, LEDR[1] = FlushE, LEDR[2] = FlushD, LEDR[3] = ForwardAD | ForwardBD,
//   LEDR[7] = CPU clock, LEDR[8] = MemWrite, LEDR[9] = done      (as on the DE10-Lite)
//   LEDG[3:2] = ForwardAE, LEDG[1:0] = ForwardBE                (HEX4 of the DE10-Lite)
module top_de2 (input         CLOCK_50,
                input  [1:0]  KEY,                // push buttons, active low
                input  [17:0] SW,                 // SW[8] and SW[17:10] not used
                output [17:0] LEDR,
                output [8:0]  LEDG,
                output [6:0]  HEX0, HEX1, HEX2, HEX3,
                output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [7:0]  hz;                                 // {FwdD, ForwardBE, ForwardAE, FlushD, FlushE, StallD}
  wire        mw, done, cclk;
  cpu_board #(.DIV(23), .DB(19)) board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9], SW[7:5], SW[4:0],
                                        value, hz, mw, done, cclk);
  hex7seg h0 (value[3:0],   HEX0);
  hex7seg h1 (value[7:4],   HEX1);
  hex7seg h2 (value[11:8],  HEX2);
  hex7seg h3 (value[15:12], HEX3);
  hex7seg h4 (value[19:16], HEX4);
  hex7seg h5 (value[23:20], HEX5);
  hex7seg h6 (value[27:24], HEX6);
  hex7seg h7 (value[31:28], HEX7);
  assign LEDR = {8'b0, done, mw, cclk, 3'b0, hz[7], hz[2:0]};
  assign LEDG = {5'b0, hz[4:3], hz[6:5]};          // {ForwardAE, ForwardBE}
endmodule
