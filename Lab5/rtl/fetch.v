`timescale 1ns/1ps
// fetch: Experiment 3, step A - the instruction-fetch unit alone
//   PC register + PC + 4 adder + instruction memory: every clock the next instruction is read
module fetch #(parameter FILE = "memfile.dat")
             (input         clk, reset,
              output [31:0] pc, instr);
  wire [31:0] pcplus4;
  flopenr #(32)       pcreg  (.clk(clk), .reset(reset), .en(1'b1), .d(pcplus4), .q(pc));
  adder               pcadd1 (.a(pc), .b(32'd4), .y(pcplus4));
  imem #(.FILE(FILE)) imem   (.a(pc[7:2]), .rd(instr));
endmodule
