// DE2 / Quartus II 9.0 copy of src/imem.v - use it in the Quartus project INSTEAD of src/imem.v
// imem: instruction memory (64 words, combinational read)
//   Quartus II 9.0: $readmemh does not accept a parameter as file name (error 10853),
//   so the file name is a literal; mipstest.hex must be in the Quartus project folder.
module imem #(parameter MEMFILE = "mipstest.hex")
             (input  [5:0]  a,
              output [31:0] rd);
  (* romstyle = "logic" *) reg [31:0] RAM [0:63];      // combinational ROM in logic cells
  initial $readmemh("mipstest.hex", RAM);          // 64 lines (unused words = 00000000 = nop)
  assign rd = RAM[a];
endmodule
