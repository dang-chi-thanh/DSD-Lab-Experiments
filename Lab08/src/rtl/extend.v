`timescale 1ns/1ps
// extend: build the 32-bit immediate from the instruction fields
//   immsrc 00 = I-type, 01 = S-type, 10 = B-type, 11 = J-type
module extend (input      [31:7] instr,
               input      [1:0]  immsrc,
               output reg [31:0] immext);
  always @(*)
    case (immsrc)
      2'b00: immext = {{20{instr[31]}}, instr[31:20]};                                // I
      2'b01: immext = {{20{instr[31]}}, instr[31:25], instr[11:7]};                   // S
      2'b10: immext = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};   // B
      2'b11: immext = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0}; // J
    endcase
endmodule
