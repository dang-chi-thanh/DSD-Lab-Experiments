`timescale 1ns/1ps
// dmem_dbg (DE2 / Quartus II 9.0 version of fpga/dmem_dbg.v):
//   the data memory with a second read port (a2 -> rd2) for the display
//   Only change: ramstyle = "logic" (combinational reads, as in simulation; no M4K block).
module dmem_dbg (input         clk, we,
                 input  [31:0] a, wd,
                 output [31:0] rd,
                 input  [5:0]  a2,                 // debug word address
                 output [31:0] rd2);
  (* ramstyle = "logic" *) reg [31:0] RAM [0:63];
  integer i;
  initial for (i = 0; i < 64; i = i + 1) RAM[i] = 32'b0;
  assign rd  = RAM[a[7:2]];
  assign rd2 = RAM[a2];
  always @(posedge clk)
    if (we) RAM[a[7:2]] <= wd;
endmodule
