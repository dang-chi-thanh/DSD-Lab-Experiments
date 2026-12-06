`timescale 1ns/1ps
// imem_de2: the same instruction memory as rtl/imem.v, for the QUARTUS II 9.0 project only.
//   Quartus II 9.0 does not accept a parameter as the file name of $readmemh (error 10853),
//   so the file name is chosen with a generate-if and written as a string literal.
//   Use this file in the Quartus project INSTEAD of rtl/imem.v (simulation keeps rtl/imem.v).
module imem #(parameter FILE = "memfile.dat")
            (input  [5:0]  a,
             output [31:0] rd);
  reg [31:0] RAM [0:63];
  generate
    if      (FILE == "fib.dat")      begin : g_fib  initial $readmemh("fib.dat",      RAM); end
    else if (FILE == "test_ext.dat") begin : g_ext  initial $readmemh("test_ext.dat", RAM); end
    else                             begin : g_mem  initial $readmemh("memfile.dat",  RAM); end
  endgenerate
  assign rd = RAM[a];
endmodule
