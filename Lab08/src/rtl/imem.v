`timescale 1ns/1ps
// imem: instruction memory (ROM, 64 words, combinational read)
module imem #(parameter MEMFILE = "riscvtest.txt")
             (input  [31:0] a,
              output [31:0] rd);
  reg [31:0] RAM [0:63];
  integer i;
  initial begin
    for (i = 0; i < 64; i = i + 1) RAM[i] = 32'h00000013;  // unused words = nop (addi x0,x0,0)
    $readmemh(MEMFILE, RAM);
  end
  assign rd = RAM[a[7:2]];   // word aligned, 64 words -> a[7:2]
endmodule
