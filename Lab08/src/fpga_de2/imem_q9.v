`timescale 1ns/1ps
// DE2 / Quartus II 9.0 copy of fpga/imem_rom.v - use it in the Quartus project INSTEAD of fpga/imem_rom.v
// imem_rom: instruction memory for synthesis (64-word ROM, combinational read)
//   Quartus II 9.0 does not accept a parameter as the file name of $readmemh (error 10853),
//   so the file name is a literal; riscvtest64.txt must be in the Quartus project folder.
module imem_rom #(parameter MEMFILE = "riscvtest64.txt")
                 (input  [31:0] a,
                  output [31:0] rd);
  (* romstyle = "logic" *) reg [31:0] ROM [0:63];      // combinational ROM in logic cells
  initial $readmemh("riscvtest64.txt", ROM);           // 64 words (unused words = 00000013 = nop)
  assign rd = ROM[a[7:2]];
endmodule
