// ============================================================================
//  DSD Lab 3 - Experiment 3 : Traffic-light controller
//  Controller (FSM) + datapath (down-counting timer) - the basic structure of
//  every RTL design.  Pedestrian button shortens the current green phase.
//  Dang Chi Thanh - EEEEIU23023
// ============================================================================

// ---------------------------------------------------------------------------
// Datapath: 4-bit down counter (remaining seconds of the current phase)
// ---------------------------------------------------------------------------
module tl_timer (input clk, input rst_n, input load, input [3:0] load_val,
                 input dec, output reg [3:0] t, output last);
  always @(posedge clk or negedge rst_n)
    if (!rst_n)    t <= 4'd0;
    else if (load) t <= load_val;          // load has priority
    else if (dec)  t <= t - 4'd1;
  assign last = (t == 4'd1);               // final second of the phase
endmodule

// ---------------------------------------------------------------------------
// Controller: 6-state Moore FSM
//   NS_G -> NS_Y -> ALL_R1 -> EW_G -> EW_Y -> ALL_R2 -> NS_G ...
//   lights = {R, Y, G}
// ---------------------------------------------------------------------------
module tl_fsm #(parameter [3:0] T_G = 4'd8, T_Y = 4'd2, T_R = 4'd1, T_SHORT = 4'd2)
  (input clk, input rst_n, input tick, input ped, input [3:0] t, input last,
   output reg load, output reg [3:0] load_val, output reg dec,
   output reg [2:0] ns, output reg [2:0] ew, output [2:0] state, output reg req);
  localparam NS_G = 3'd0, NS_Y = 3'd1, ALL_R1 = 3'd2, EW_G = 3'd3, EW_Y = 3'd4, ALL_R2 = 3'd5;
  reg [2:0] st, nx;
  reg       started;                          // first clock after reset loads the first phase
  reg [3:0] d_cur, d_nxt;                     // duration of this phase / of the next phase
  wire      adv   = started & tick & last;    // phase over -> advance
  wire      green = (st == NS_G) || (st == EW_G);

  // (1) state register - alone in its own always block
  always @(posedge clk or negedge rst_n)
    if (!rst_n) st <= NS_G;
    else        st <= nx;

  // (2) next-state logic: fixed cycle, advances when the phase is over
  always @(*) begin
    nx = st;                                  // default: stay
    case (st)
      NS_G:    if (adv) nx = NS_Y;
      NS_Y:    if (adv) nx = ALL_R1;
      ALL_R1:  if (adv) nx = EW_G;
      EW_G:    if (adv) nx = EW_Y;
      EW_Y:    if (adv) nx = ALL_R2;
      ALL_R2:  if (adv) nx = NS_G;
      default: nx = NS_G;
    endcase
  end

  // (3) Moore outputs - decoded from the state only:
  //     lights {R, Y, G} of both roads and the phase durations for the timer
  always @(*)
    case (st)
      NS_G:    begin ns = 3'b001; ew = 3'b100; d_cur = T_G; d_nxt = T_Y; end
      NS_Y:    begin ns = 3'b010; ew = 3'b100; d_cur = T_Y; d_nxt = T_R; end
      ALL_R1:  begin ns = 3'b100; ew = 3'b100; d_cur = T_R; d_nxt = T_G; end
      EW_G:    begin ns = 3'b100; ew = 3'b001; d_cur = T_G; d_nxt = T_Y; end
      EW_Y:    begin ns = 3'b100; ew = 3'b010; d_cur = T_Y; d_nxt = T_R; end
      default: begin ns = 3'b100; ew = 3'b100; d_cur = T_R; d_nxt = T_G; end  // ALL_R2
    endcase

  // control signals for the datapath (combinational)
  always @(*) begin
    load     = 1'b0;
    load_val = d_cur;
    dec      = 1'b0;
    if (!started) begin                       // after reset: load the first phase
      load     = 1'b1;
      load_val = d_cur;
    end else if (tick) begin
      if (last) begin                         // phase over: load the next phase
        load     = 1'b1;
        load_val = d_nxt;
      end else if (green && req && (t > T_SHORT)) begin
        load     = 1'b1;                      // pedestrian: shorten the green
        load_val = T_SHORT;
      end else
        dec      = 1'b1;                      // count down one second
    end
  end

  // start flag + pedestrian request flag
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      started <= 1'b0;
      req     <= 1'b0;
    end else begin
      started <= 1'b1;
      if (ped)                req <= 1'b1;    // remember request
      else if (adv && green)  req <= 1'b0;    // green ends -> yellow starts
    end

  assign state = st;
endmodule

// ---------------------------------------------------------------------------
// Top level
//   KEY[1] = pedestrian request    KEY[3] = reset    SW[17] = fast (x10)
//   North-South: LEDR[17] red, LEDR[16] yellow, LEDG[7] green
//   East-West  : LEDR[1]  red, LEDR[0]  yellow, LEDG[0] green
//   HEX0 = seconds left    HEX4 = state number    LEDG[4] = request pending
// ---------------------------------------------------------------------------
module lab3_ex3 #(parameter integer CLK_HZ = 50_000_000)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3];
  wire t1, t10, tick, ped, held, load, dec, last, req;
  wire [3:0] t, load_val;
  wire [2:0] ns, ew, st;

  tick_gen #(.N(CLK_HZ))      g1  (.clk(clk), .rst_n(rst_n), .tick(t1));
  tick_gen #(.N(CLK_HZ / 10)) g10 (.clk(clk), .rst_n(rst_n), .tick(t10));
  assign tick = SW[17] ? t10 : t1;
  key_pulse kp (.clk(clk), .rst_n(rst_n), .key_n(KEY[1]), .pulse(ped), .pressed(held));

  tl_timer u_dp  (.clk(clk), .rst_n(rst_n), .load(load), .load_val(load_val), .dec(dec),
                  .t(t), .last(last));
  tl_fsm   u_fsm (.clk(clk), .rst_n(rst_n), .tick(tick), .ped(ped), .t(t), .last(last),
                  .load(load), .load_val(load_val), .dec(dec),
                  .ns(ns), .ew(ew), .state(st), .req(req));

  assign LEDR = {ns[2], ns[1], 14'b0, ew[2], ew[1]};
  assign LEDG = {1'b0, ns[0], 2'b0, req, 3'b0, ew[0]};
  hex7seg h0 (.hex(t),          .seg(HEX0));
  hex7seg h4 (.hex({1'b0, st}), .seg(HEX4));
  assign HEX1 = 7'h7F, HEX2 = 7'h7F, HEX3 = 7'h7F, HEX5 = 7'h7F, HEX6 = 7'h7F, HEX7 = 7'h7F;
endmodule