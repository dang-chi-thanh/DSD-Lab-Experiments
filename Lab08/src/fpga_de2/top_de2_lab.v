`timescale 1ns/1ps
// top_de2_lab: board demos of Lab Exercises 0, 1, 2, 3 and 5 on the Terasic DE2
//              (Cyclone II EP2C35F672C6, 50 MHz, Quartus II 9.0)
//   The DE2 has 18 switches, so all five demos of fpga/lab_demos.v are built at once and
//   SW17..SW15 select the one shown (binary = number of the Lab Exercise):
//     000 = Lab 0   001 = Lab 1   010 = Lab 2   011 = Lab 3   101 = Lab 5   (others: Lab 0)
//   As on the DE10-Lite: KEY0 = reset, KEY1 = STEP (active low, debounced), SW9..SW0 = demo inputs,
//   LEDR9..LEDR0 = demo LEDs, HEX3..HEX0 = 16-bit demo value.   HEX7 shows the selected Lab number.
module top_de2_lab (input         CLOCK_50,
                    input  [1:0]  KEY,            // push buttons, active low
                    input  [17:0] SW,
                    output [17:0] LEDR,
                    output [8:0]  LEDG,
                    output [6:0]  HEX0, HEX1, HEX2, HEX3,
                    output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire        reset, step;
  wire [15:0] v0, v1, v2, v3, v5;
  wire [9:0]  l0, l1, l2, l3, l5;
  reg  [15:0] value;
  reg  [9:0]  leds;
  reg  [3:0]  labno;

  debounce #(19) dbr (CLOCK_50, ~KEY[0], reset);      // 2^19 / 50 MHz = 10.5 ms
  debounce #(19) dbs (CLOCK_50, ~KEY[1], step);

  lab0_demo d0 (SW[9:0], v0, l0);
  lab1_demo d1 (step, reset, SW[9:0], v1, l1);
  lab2_demo d2 (SW[9:0], v2, l2);
  lab3_demo d3 (SW[9:0], v3, l3);
  lab5_demo d5 (SW[9:0], v5, l5);

  always @(*)
    case (SW[17:15])
      3'b001:  begin value = v1; leds = l1; labno = 4'd1; end
      3'b010:  begin value = v2; leds = l2; labno = 4'd2; end
      3'b011:  begin value = v3; leds = l3; labno = 4'd3; end
      3'b101:  begin value = v5; leds = l5; labno = 4'd5; end
      default: begin value = v0; leds = l0; labno = 4'd0; end
    endcase

  assign LEDR = {8'b0, leds};
  assign LEDG = 9'b0;
  hex7seg h0 (value[3:0],   HEX0);
  hex7seg h1 (value[7:4],   HEX1);
  hex7seg h2 (value[11:8],  HEX2);
  hex7seg h3 (value[15:12], HEX3);
  hex7seg h7 (labno,        HEX7);                     // selected Lab Exercise
  assign HEX4 = 7'h7F;                                 // active low: off
  assign HEX5 = 7'h7F;
  assign HEX6 = 7'h7F;
endmodule
