`timescale 1ns/1ps
// fetch: Experiment 5 - the instruction-fetch datapath
//   pc_inc (PC register + adder) followed by the instruction memory:
//   every enabled clock the PC advances by 4 and the next instruction appears at instr.
module fetch #(parameter FILE = "lab4_prog.dat")
             (input         clk, reset, en,
              output [31:0] pc, instr);
  wire [31:0] pcplus4;
  pc_inc pcu (.clk(clk), .reset(reset), .en(en), .pc(pc), .pcplus4(pcplus4));
  imem #(.FILE(FILE)) imem (.a(pc[7:2]), .rd(instr));   // word address = byte address / 4
endmodule
