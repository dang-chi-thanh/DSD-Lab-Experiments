// DE2 / Quartus II 9.0 copy of src/mem.v - use it in the Quartus project INSTEAD of src/mem.v
// mem: ONE memory for instructions AND data, 64 words
//   MEMFILE = hex file with the program (one 32-bit word per line)
//   read is combinational, write on the rising clock edge
module mem #(parameter MEMFILE = "memfile.dat")
           (input         clk, we,
            /* verilator lint_off UNUSEDSIGNAL */
            input  [31:0] a,          // only a[7:2] is used (64 words)
            /* verilator lint_on UNUSEDSIGNAL */
            input  [31:0] wd,
            output [31:0] rd);
  reg [31:0] RAM [0:63];
  // Quartus II 9.0: $readmemh does not accept a parameter (error 10853) -> string literal.
  // memfile.dat must be in the Quartus project folder.
  initial $readmemh("memfile.dat", RAM);
  assign rd = RAM[a[7:2]];                // word aligned, 64 words
  always @(posedge clk)
    if (we) RAM[a[7:2]] <= wd;
endmodule
