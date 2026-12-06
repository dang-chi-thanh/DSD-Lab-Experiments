`timescale 1ns/1ps
// top: processor + instruction memory + data memory  (the unit we simulate)
//   en = 1 in simulation: one instruction per clock
module top #(parameter FILE = "memfile.dat")
           (input         clk, reset,
            output [31:0] writedata, dataadr,
            output        memwrite);
  wire [31:0] pc, instr, readdata, dbg_rd, dbg_mem;
  wire [8:0]  dbg_ctrl;
  wire [2:0]  dbg_alucontrol;
  mips mips (.clk(clk), .reset(reset), .en(1'b1), .pc(pc), .instr(instr), .memwrite(memwrite),
             .aluout(dataadr), .writedata(writedata), .readdata(readdata),
             .dbg_ra(5'd0), .dbg_rd(dbg_rd), .dbg_ctrl(dbg_ctrl), .dbg_alucontrol(dbg_alucontrol));
  imem #(.FILE(FILE)) imem (.a(pc[7:2]), .rd(instr));
  dmem dmem (.clk(clk), .we(memwrite), .a(dataadr), .wd(writedata), .rd(readdata),
             .a2(6'd0), .rd2(dbg_mem));
endmodule
