`timescale 1ns/1ps
// regfile: 32 x 32-bit register file, 2 read ports, 1 write port
//   reads are combinational, the write happens on the rising clock edge
//   register $0 always reads 0
//   ra3/rd3: a THIRD read port used only by the DE2-115 display (debug);
  //            it is not part of the processor and does not change its behaviour
module regfile (input         clk,
                input         we3,
                input  [4:0]  ra1, ra2, wa3,
                input  [31:0] wd3,
                output [31:0] rd1, rd2,
                input  [4:0]  ra3,
                output [31:0] rd3);
  reg [31:0] rf [31:0];
  always @(posedge clk)
    if (we3) rf[wa3] <= wd3;
  assign rd1 = (ra1 != 0) ? rf[ra1] : 32'b0;
  assign rd2 = (ra2 != 0) ? rf[ra2] : 32'b0;
  assign rd3 = (ra3 != 0) ? rf[ra3] : 32'b0;
endmodule
