`timescale 1ns/1ps
// debounce: synchroniser + debouncer for a mechanical push button
//   the output follows the input only after the input has been stable for 2^N board clocks
//   (N = 20 at 100 MHz: about 10 ms)
module debounce #(parameter N = 20)
                 (input clk, input btn, output reg q = 1'b0);
  reg s1 = 1'b0, s2 = 1'b0;                 // two-flip-flop synchroniser
  reg [N-1:0] cnt = 0;
  always @(posedge clk) begin
    s1 <= btn; s2 <= s1;
    if (s2 == q) cnt <= 0;                  // no change: restart the counter
    else begin
      cnt <= cnt + 1'b1;
      if (&cnt) q <= s2;                    // stable for 2^N clocks: accept the new level
    end
  end
endmodule
