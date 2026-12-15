`timescale 1ns/1ps
// imem_rom: instruction memory for synthesis (64-word ROM, combinational read)
//   identical in behaviour to src/imem.v, but without the nop-filling loop in the initial
//   block: some synthesis tools (Yosys 0.33) then ignore the $readmemh.  The program file
//   must therefore contain all 64 words (tools/pad64.py fills the rest with nops).
module imem_rom #(parameter MEMFILE = "riscvtest64.txt")
                 (input  [31:0] a,
                  output [31:0] rd);
  reg [31:0] ROM [0:63];
  initial $readmemh(MEMFILE, ROM);
  assign rd = ROM[a[7:2]];
endmodule
