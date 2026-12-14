// flopenrc: register with asynchronous reset, enable and synchronous clear
//   used for the Decode pipeline register: en = ~StallD, clear = FlushD
//   The clear acts only when the register is enabled: a stalled stage
//   keeps its instruction even if a (stale) branch decision is present.
module flopenrc #(parameter WIDTH = 8)
                (input                  clk, reset, en, clear,
                 input      [WIDTH-1:0] d,
                 output reg [WIDTH-1:0] q);
  always @(posedge clk or posedge reset)
    if (reset)   q <= 0;
    else if (clear) q <= 0;       // MUTATION (Lab 1, step 5): clear tested before en
    else if (en)    q <= d;
endmodule
