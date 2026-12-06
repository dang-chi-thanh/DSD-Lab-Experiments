// ============================================================================
//  DSD Lab 3 - Experiment 1 : Input conditioning - synchronizer and
//  edge detector ("one key press = one clock pulse")
// ============================================================================

// key_pulse is in key_pulse.v (written in this experiment, reused later)

// ---------------------------------------------------------------------------
// Top level - why edge detection is needed
//   KEY[1] : counted twice: (a) with key_pulse, (b) with the raw level
//   HEX1-HEX0 : number of presses counted with key_pulse (00..FF)
//   HEX7-HEX4 : bits [31:16] of a counter that counts EVERY CLOCK while the
//               key is held (level counting)
//   KEY[0] : clear both counters      KEY[3] : reset
//   LEDG[0] : pulse (too short to see!)   LEDG[1] : synchronized key level
// ---------------------------------------------------------------------------
module lab3_ex1 (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
                 output [17:0] LEDR, output [8:0] LEDG,
                 output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50;
  wire rst_n = KEY[3];
  wire p_count, p_clear, held, unused;
  reg  [7:0]  presses;
  reg  [31:0] level_cnt;

  key_pulse kp1 (.clk(clk), .rst_n(rst_n), .key_n(KEY[1]), .pulse(p_count), .pressed(held));
  key_pulse kp0 (.clk(clk), .rst_n(rst_n), .key_n(KEY[0]), .pulse(p_clear), .pressed(unused));

  // presses: +1 on each p_count pulse.  level_cnt: +1 on EVERY clock while held = 1.
  // Both cleared by p_clear.
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      presses   <= 8'd0;
      level_cnt <= 32'd0;
    end else if (p_clear) begin
      presses   <= 8'd0;
      level_cnt <= 32'd0;
    end else begin
      if (p_count) presses   <= presses + 1'b1;
      if (held)    level_cnt <= level_cnt + 1'b1;
    end

  assign LEDR = 18'b0;
  assign LEDG = {7'b0, held, p_count};
  hex7seg h0 (.hex(presses[3:0]),     .seg(HEX0));
  hex7seg h1 (.hex(presses[7:4]),     .seg(HEX1));
  hex7seg h4 (.hex(level_cnt[19:16]), .seg(HEX4));
  hex7seg h5 (.hex(level_cnt[23:20]), .seg(HEX5));
  hex7seg h6 (.hex(level_cnt[27:24]), .seg(HEX6));
  hex7seg h7 (.hex(level_cnt[31:28]), .seg(HEX7));
  assign HEX2 = 7'h7F, HEX3 = 7'h7F;
endmodule
