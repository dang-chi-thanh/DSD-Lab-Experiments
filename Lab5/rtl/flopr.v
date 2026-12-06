`timescale 1ns/1ps
// flopr: WIDTH-bit register with asynchronous reset (the PC of the lecture)
//   in Lab 8 it is replaced by flopenr (same + clock enable) - see Experiment 3
module flopr #(parameter WIDTH = 32)
             (input                  clk, reset,
              input      [WIDTH-1:0] d,
              output reg [WIDTH-1:0] q);
  always @(posedge clk or posedge reset)
    if (reset) q <= 0;
    else       q <= d;
endmodule
