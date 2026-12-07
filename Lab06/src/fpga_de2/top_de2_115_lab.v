// top_de2_115_lab: top level of the FPGA parts of Lab Exercises 0-5 and 9
//   for the Terasic DE2-115 (Cyclone IV E, 50 MHz)
//   KEY[0] = reset, KEY[1] = step (active low, debounced here)
//   SW[9:0] -> lab_demos, LEDR[9:0] <- lab_demos, HEX3..HEX0 <- 16-bit hex value
//   HEX7..HEX4 are switched off
module top_de2_115_lab #(parameter LAB = 0)
                (input         CLOCK_50,
                 input  [1:0]  KEY,            // push buttons, active low
                 /* verilator lint_off UNUSEDSIGNAL */
                 input  [17:0] SW,             // SW[17:10] not used
                 /* verilator lint_on UNUSEDSIGNAL */
                 output [17:0] LEDR,
                 output [6:0]  HEX0, HEX1, HEX2, HEX3,
                 output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire        btn_reset, btn_step;
  wire [15:0] hex;
  debounce #(19) dbr (CLOCK_50, ~KEY[0], btn_reset);   // 2^19 / 50 MHz = 10.5 ms
  debounce #(19) dbs (CLOCK_50, ~KEY[1], btn_step);
  lab_demos #(LAB) demo (CLOCK_50, btn_reset, btn_step, SW[9:0], LEDR[9:0], hex);
  assign LEDR[17:10] = 8'b0;
  hex7seg h0 (hex[3:0],   HEX0);
  hex7seg h1 (hex[7:4],   HEX1);
  hex7seg h2 (hex[11:8],  HEX2);
  hex7seg h3 (hex[15:12], HEX3);
  assign HEX4 = 7'h7F;                                 // active low: all segments off
  assign HEX5 = 7'h7F;
  assign HEX6 = 7'h7F;
  assign HEX7 = 7'h7F;
endmodule
