// ============================================================================
//  DSD Lab 2 - Experiment 4 : Clock-enable (tick) generator, BCD counters,
//  MM:SS stopwatch.  ONE clock (CLOCK_50) for every flip-flop.
//  (uses hex7seg from lab2_ex1.v - keep that file in the project)
// ============================================================================

// ---------------------------------------------------------------------------
// tick_gen : one-clock-wide pulse every N clock cycles
//            N = 50_000_000 -> 1 Hz tick from the 50 MHz board clock
// ---------------------------------------------------------------------------
module tick_gen #(parameter integer N = 50_000_000)
  (input clk, input rst_n, output reg tick);

  // ceiling(log2(v)) as a constant function (works in Quartus II 9.0, which has no $clog2)
  function integer clog2;
    input integer value;
    integer v;
    begin
      v = value - 1;
      for (clog2 = 0; v > 0; clog2 = clog2 + 1)
        v = v >> 1;
    end
  endfunction

  localparam W = (N > 1) ? clog2(N) : 1;
  localparam [W-1:0] LAST = N - 1;

  reg [W-1:0] cnt;

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      cnt  <= {W{1'b0}};
      tick <= 1'b0;
    end else begin
      tick <= 1'b0;                    // default: no pulse
      if (cnt == LAST) begin           // counted 0 .. N-1
        cnt  <= {W{1'b0}};             // reload
        tick <= 1'b1;                  // exactly one clock wide
      end else
        cnt <= cnt + 1'b1;
    end
endmodule

// ---------------------------------------------------------------------------
// bcd_counter : counts 0..MAX when en = 1, synchronous clear, carry out
//               co = 1 while the counter is at MAX and en = 1 (it will wrap)
// ---------------------------------------------------------------------------
module bcd_counter #(parameter [3:0] MAX = 4'd9)
  (input clk, input rst_n, input clr, input en,
   output reg [3:0] q, output co);

  always @(posedge clk or negedge rst_n)
    if (!rst_n)      q <= 4'd0;        // asynchronous reset
    else if (clr)    q <= 4'd0;        // synchronous clear
    else if (en) begin
      if (q == MAX)  q <= 4'd0;        // wrap-around
      else           q <= q + 4'd1;
    end

  assign co = en && (q == MAX);        // one-clock carry pulse (must include en!)
endmodule

// ---------------------------------------------------------------------------
// Top level: MM:SS stopwatch
//   SW[0]  = run (1) / stop (0)     KEY[0] = clear (press)    KEY[3] = reset
//   SW[17] = fast mode (x100) for testing the minute digits
//   HEX3 HEX2 = minutes 00..59      HEX1 HEX0 = seconds 00..59
//   HEX7..HEX4 = student ID         LEDG[0] = second tick indicator
// ---------------------------------------------------------------------------
module lab2_ex4 #(parameter integer CLK_HZ = 50_000_000,
                  parameter [15:0] STUDENT_ID = 16'h3023)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);

  wire clk   = CLOCK_50;
  wire rst_n = KEY[3];
  wire clr   = ~KEY[0];
  wire run   = SW[0];
  wire tick_1hz, tick_100hz, tick;
  wire [3:0] s0, s1, m0, m1;            // seconds ones/tens, minutes ones/tens
  wire c0, c1, c2, c3;
  reg  blink;

  tick_gen #(.N(CLK_HZ))       t1  (.clk(clk), .rst_n(rst_n), .tick(tick_1hz));
  tick_gen #(.N(CLK_HZ / 100)) t2  (.clk(clk), .rst_n(rst_n), .tick(tick_100hz));
  assign tick = SW[17] ? tick_100hz : tick_1hz;

  // enable of the first stage: one tick, only while running
  wire en0 = tick & run;

  // four cascaded counters: en of each stage = co of the previous stage
  bcd_counter #(.MAX(4'd9)) u_s0 (.clk(clk), .rst_n(rst_n), .clr(clr), .en(en0), .q(s0), .co(c0));  // seconds ones
  bcd_counter #(.MAX(4'd5)) u_s1 (.clk(clk), .rst_n(rst_n), .clr(clr), .en(c0),  .q(s1), .co(c1));  // seconds tens
  bcd_counter #(.MAX(4'd9)) u_m0 (.clk(clk), .rst_n(rst_n), .clr(clr), .en(c1),  .q(m0), .co(c2));  // minutes ones
  bcd_counter #(.MAX(4'd5)) u_m1 (.clk(clk), .rst_n(rst_n), .clr(clr), .en(c2),  .q(m1), .co(c3));  // minutes tens

  always @(posedge clk or negedge rst_n)        // toggle once per counted second
    if (!rst_n)          blink <= 1'b0;
    else if (tick & run) blink <= ~blink;

  assign LEDR = {17'b0, run};
  assign LEDG = {8'b0, blink};
  hex7seg h0 (.hex(s0), .seg(HEX0));
  hex7seg h1 (.hex(s1), .seg(HEX1));
  hex7seg h2 (.hex(m0), .seg(HEX2));
  hex7seg h3 (.hex(m1), .seg(HEX3));
  hex7seg h4 (.hex(STUDENT_ID[3:0]),   .seg(HEX4));
  hex7seg h5 (.hex(STUDENT_ID[7:4]),   .seg(HEX5));
  hex7seg h6 (.hex(STUDENT_ID[11:8]),  .seg(HEX6));
  hex7seg h7 (.hex(STUDENT_ID[15:12]), .seg(HEX7));
endmodule
