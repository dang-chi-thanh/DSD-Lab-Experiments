// ============================================================================
//  DSD Lab 3 - Experiment 2 : Sequence detector "1011" (overlapping)
//  Moore machine and Mealy machine side by side
//  The serial bit x is entered with SW[0]; each press of KEY[1] clocks ONE bit
//  in (a one-clock enable pulse from key_pulse) - the FSMs run on CLOCK_50.
//  Dang Chi Thanh - EEEEIU23023
// ============================================================================

// ---------------------------------------------------------------------------
// Moore: 5 states, output depends on the state only
//   S0 = nothing   S1 = "1"   S2 = "10"   S3 = "101"   S4 = "1011" (z = 1)
// ---------------------------------------------------------------------------
module seq1011_moore (input clk, input rst_n, input en, input x,
                      output z, output [2:0] state);
  localparam S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
  reg [2:0] st, nx;
  // (1) state register
  always @(posedge clk or negedge rst_n)
    if (!rst_n)  st <= S0;
    else if (en) st <= nx;
  // (2) next-state logic
  always @(*) begin
    nx = st;                                   // default: no latch
    case (st)
      S0: nx = x ? S1 : S0;
      S1: nx = x ? S1 : S2;
      S2: nx = x ? S3 : S0;
      S3: nx = x ? S4 : S2;
      S4: nx = x ? S1 : S2;                    // overlapping
      default: nx = S0;
    endcase
  end
  // (3) output logic - Moore: from the state only
  assign z = (st == S4);
  assign state = st;
endmodule

// ---------------------------------------------------------------------------
// Mealy: 4 states, output depends on the state AND the input
//   z = 1 when in S3 ("101") and x = 1
// ---------------------------------------------------------------------------
module seq1011_mealy (input clk, input rst_n, input en, input x,
                      output z, output [1:0] state);
  localparam S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;
  reg [1:0] st, nx;
  always @(posedge clk or negedge rst_n)
    if (!rst_n)  st <= S0;
    else if (en) st <= nx;
  always @(*) begin
    nx = st;
    case (st)
      S0: nx = x ? S1 : S0;
      S1: nx = x ? S1 : S2;
      S2: nx = x ? S3 : S0;
      S3: nx = x ? S1 : S2;                    // 1011 detected -> S1 (overlapping)
      default: nx = S0;
    endcase
  end
  assign z = (st == S3) & x;
  assign state = st;
endmodule

// ---------------------------------------------------------------------------
// Top level
//   SW[0] = x        KEY[1] = enter one bit      KEY[3] = reset
//   HEX0 = Moore state (0..4)    HEX2 = Mealy state (0..3)
//   HEX5-HEX4 = number of detections (Moore)      LEDR[7:0] = last 8 bits
//   LEDG[0] = Moore z            LEDG[1] = Mealy z
// ---------------------------------------------------------------------------
module lab3_ex2 (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
                 output [17:0] LEDR, output [8:0] LEDG,
                 output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3];
  wire step, held, z_moore, z_mealy;
  wire [2:0] st_moore;
  wire [1:0] st_mealy;
  reg  [7:0] history, hits;

  key_pulse     kp  (.clk(clk), .rst_n(rst_n), .key_n(KEY[1]), .pulse(step), .pressed(held));
  // VHDL step: change "seq1011_moore" on the next line to "seq1011_moore_vhd"
  seq1011_moore_vhd fm  (.clk(clk), .rst_n(rst_n), .en(step), .x(SW[0]),
                     .z(z_moore), .state(st_moore));
  seq1011_mealy fy  (.clk(clk), .rst_n(rst_n), .en(step), .x(SW[0]),
                     .z(z_mealy), .state(st_mealy));

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin history <= 8'd0; hits <= 8'd0; end
    else begin
      if (step)                    history <= {history[6:0], SW[0]};
      if (step && st_moore == 3'd3 && SW[0]) hits <= hits + 8'd1;   // entering S4
    end

  assign LEDR = {10'b0, history};
  assign LEDG = {7'b0, z_mealy, z_moore};
  hex7seg h0 (.hex({1'b0, st_moore}), .seg(HEX0));
  hex7seg h2 (.hex({2'b0, st_mealy}), .seg(HEX2));
  hex7seg h4 (.hex(hits[3:0]),        .seg(HEX4));
  hex7seg h5 (.hex(hits[7:4]),        .seg(HEX5));
  assign HEX1 = 7'h7F, HEX3 = 7'h7F, HEX6 = 7'h7F, HEX7 = 7'h7F;
endmodule
