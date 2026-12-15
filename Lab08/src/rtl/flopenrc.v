`timescale 1ns/1ps
// flopenrc: register with asynchronous reset, ENABLE and synchronous CLEAR
//   used for the Decode pipeline register: en = ~StallD, clear = FlushD
//   clear has priority over enable
module flopenrc #(parameter WIDTH = 8)
                (input                  clk, reset, clear, en,
                 input      [WIDTH-1:0] d,
                 output reg [WIDTH-1:0] q);
  always @(posedge clk or posedge reset)
    if (reset)      q <= 0;
    else if (clear) q <= 0;
    else if (en)    q <= d;
endmodule
