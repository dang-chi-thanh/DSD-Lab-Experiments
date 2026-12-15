`timescale 1ns/1ps
// regfile_dbg (DE2 / Quartus II 9.0 version of fpga/regfile_dbg.v):
//   the register file of the lecture with a THIRD read port (a4 -> rd4) for the display
//   Only change: ramstyle = "logic". Otherwise Quartus II 9.0 maps the read ports to M4K blocks
//   (registered read address = InstrD, write on the other clock edge) and a register written in
//   Writeback is NOT seen by the instruction in Decode in the same cycle (seen in Lab 7).
module regfile_dbg (input         clk,
                    input         we3,
                    input  [4:0]  a1, a2, a3,
                    input  [31:0] wd3,
                    output [31:0] rd1, rd2,
                    input  [4:0]  a4,              // debug read port
                    output [31:0] rd4);
  (* ramstyle = "logic" *) reg [31:0] regs [31:0];
  integer i;
  initial for (i = 0; i < 32; i = i + 1) regs[i] = 32'b0;   // defined power-up value on the FPGA
  always @(negedge clk)
    if (we3) regs[a3] <= wd3;
  assign rd1 = (a1 != 0) ? regs[a1] : 32'b0;
  assign rd2 = (a2 != 0) ? regs[a2] : 32'b0;
  assign rd4 = (a4 != 0) ? regs[a4] : 32'b0;
endmodule
