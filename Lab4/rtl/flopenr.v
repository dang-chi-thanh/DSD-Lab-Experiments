`timescale 1ns/1ps
// flopenr: WIDTH-bit register with asynchronous reset and clock ENABLE (the PC)
//   reset = 1          -> q = 0 at once
//   rising edge, en = 1 -> q = d
//   rising edge, en = 0 -> q holds (the processor is paused)
module flopenr #(parameter WIDTH = 32)
               (input                  clk, reset, en,
                input      [WIDTH-1:0] d,
                output reg [WIDTH-1:0] q);
  always @(posedge clk or posedge reset)
    if (reset)   q <= 0;
    else if (en) q <= d;
endmodule
