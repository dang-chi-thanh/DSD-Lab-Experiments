`timescale 1ns/1ps
// imem: instruction memory (ROM), 64 words, loaded from a hex file
//   word address = byte address / 4  ->  a = pc[7:2]
//   FILE: the program; Quartus and the simulators both accept $readmemh
module imem #(parameter FILE = "lab4_prog.dat")
            (input  [5:0]  a,
             output [31:0] rd);
  reg [31:0] RAM [0:63];
  initial $readmemh("lab4_prog.dat", RAM);        // the .dat file has exactly 64 words (unused words = 0 = nop)
  assign rd = RAM[a];
endmodule
