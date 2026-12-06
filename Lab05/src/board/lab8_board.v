`timescale 1ns/1ps
// ============================================================================
//  DSD Lab 8 - board helper modules (the same modules as in Labs 2 - 4)
//  hex7seg, tick_gen, key_pulse
// ============================================================================

// hex digit -> 7-segment, active low (seg[0] = a ... seg[6] = g)
module hex7seg (input [3:0] hex, output reg [6:0] seg);
  always @(*)
    case (hex)
      4'h0: seg = 7'b1000000; 4'h1: seg = 7'b1111001;
      4'h2: seg = 7'b0100100; 4'h3: seg = 7'b0110000;
      4'h4: seg = 7'b0011001; 4'h5: seg = 7'b0010010;
      4'h6: seg = 7'b0000010; 4'h7: seg = 7'b1111000;
      4'h8: seg = 7'b0000000; 4'h9: seg = 7'b0010000;
      4'hA: seg = 7'b0001000; 4'hB: seg = 7'b0000011;
      4'hC: seg = 7'b1000110; 4'hD: seg = 7'b0100001;
      4'hE: seg = 7'b0000110; default: seg = 7'b0001110;
    endcase
endmodule

// one-clock pulse every N clocks (clock enable)
module tick_gen #(parameter integer N = 50_000_000)
  (input clk, input rst_n, output reg tick);
  localparam W = 26;   // Quartus II 9.0 has no $clog2: 26 bits count up to 67 108 863 >= N - 1
  reg [W-1:0] cnt;
  always @(posedge clk or negedge rst_n)
    if (!rst_n)              begin cnt <= 0;          tick <= 1'b0; end
    else if (cnt == N - 1)   begin cnt <= 0;          tick <= 1'b1; end
    else                     begin cnt <= cnt + 1'b1; tick <= 1'b0; end
endmodule

// synchronizer + falling-edge detector for an active-low push-button
module key_pulse (input clk, input rst_n, input key_n,
                  output pulse, output pressed);
  reg s1, s2, s3;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) {s1, s2, s3} <= 3'b111;
    else        {s1, s2, s3} <= {key_n, s1, s2};
  assign pulse   = s3 & ~s2;
  assign pressed = ~s2;
endmodule
