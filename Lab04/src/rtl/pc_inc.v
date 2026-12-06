`timescale 1ns/1ps
// pc_inc: Experiment 3 - the datapath PC = PC + 4
//   a PC register (flopenr) whose input is its own output plus 4.
//   MIPS addresses BYTES and every instruction is 4 bytes, so the next instruction is at PC + 4.
module pc_inc (input         clk, reset,
               input         en,              // 1 = advance this clock, 0 = hold
               output [31:0] pc,              // address of the current instruction
               output [31:0] pcplus4);        // address of the next instruction
  flopenr #(32) pcreg  (.clk(clk), .reset(reset), .en(en), .d(pcplus4), .q(pc));
  adder         pcadd1 (.a(pc), .b(32'd4), .y(pcplus4));
endmodule
