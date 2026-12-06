// ============================================================================
//  DSD Lab 3 - common modules (from Lab 2): hex7seg, tick_gen
//  Dang Chi Thanh - EEEEIU23023 - board: Terasic DE2 (Cyclone II EP2C35F672C6)
// ============================================================================

// ---------------------------------------------------------------------------
// hex7seg : 4-bit hex digit -> 7-segment pattern, ACTIVE LOW (0 = segment on)
//           seg[0] = a, seg[1] = b, ... seg[6] = g
// ---------------------------------------------------------------------------
module hex7seg (input [3:0] hex, output reg [6:0] seg);
  always @(*) begin
    case (hex)                  //  gfedcba
      4'h0: seg = 7'b1000000;
      4'h1: seg = 7'b1111001;
      4'h2: seg = 7'b0100100;
      4'h3: seg = 7'b0110000;
      4'h4: seg = 7'b0011001;
      4'h5: seg = 7'b0010010;
      4'h6: seg = 7'b0000010;
      4'h7: seg = 7'b1111000;
      4'h8: seg = 7'b0000000;
      4'h9: seg = 7'b0010000;
      4'hA: seg = 7'b0001000;
      4'hB: seg = 7'b0000011;
      4'hC: seg = 7'b1000110;
      4'hD: seg = 7'b0100001;
      4'hE: seg = 7'b0000110;
      4'hF: seg = 7'b0001110;
      default: seg = 7'b1111111;
    endcase
  end
endmodule

// ---------------------------------------------------------------------------
// tick_gen : one-clock-wide pulse every N clock cycles
//            N = 50_000_000 -> 1 Hz tick from the 50 MHz board clock
//  Quartus II 9.0 does not support $clog2 -> fixed width W = 26 (2^26 > 50 000 000)
// ---------------------------------------------------------------------------
module tick_gen #(parameter integer N = 50_000_000)
  (input clk, input rst_n, output reg tick);
  localparam W = 26;
  reg [W-1:0] cnt;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      cnt  <= 0;
      tick <= 1'b0;
    end else if (cnt == N - 1) begin
      cnt  <= 0;
      tick <= 1'b1;
    end else begin
      cnt  <= cnt + 1'b1;
      tick <= 1'b0;
    end
endmodule

// ============================================================================
//  DSD Lab 3 - key_pulse : synchronizer + falling-edge detector for a push-button
//  Written in Experiment 1 and reused in Experiments 2, 3 and 5.
// ============================================================================

// ---------------------------------------------------------------------------
// key_pulse : KEY is asynchronous to CLOCK_50 and active LOW.
//   1) two flip-flops synchronize it into the clock domain (metastability)
//   2) a third flip-flop remembers the previous value
//   3) pulse = 1 for exactly one clock when the key goes from released (1)
//      to pressed (0)
// ---------------------------------------------------------------------------
module key_pulse (input clk, input rst_n, input key_n,
                  output pulse, output pressed);
  reg s1, s2, s3;                    // s1, s2 = synchronizer, s3 = previous value
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      s1 <= 1'b1;                    // reset value 1 = released
      s2 <= 1'b1;
      s3 <= 1'b1;
    end else begin
      s1 <= key_n;                   // may go metastable
      s2 <= s1;                      // synchronized level
      s3 <= s2;                      // previous synchronized level
    end
  assign pulse   = s3 & ~s2;         // was released (1), now pressed (0)
  assign pressed = ~s2;              // synchronized, active-high level
endmodule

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
  seq1011_moore     fm  (.clk(clk), .rst_n(rst_n), .en(step), .x(SW[0]),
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
// ============================================================================
//  DSD Lab 3 - Experiment 4 : ROM - scrolling message on the 8 HEX displays
//  The ROM stores 7-segment patterns (one character per word).  A 56-bit
//  shift register holds the eight displayed characters; on every tick it
//  shifts left by one character and the next ROM word enters at HEX0.
//  Dang Chi Thanh - EEEEIU23023 - board: Terasic DE2 (Cyclone II EP2C35F672C6)
// ============================================================================

// ---------------------------------------------------------------------------
// msg_rom : 32 x 7 ROM with SYNCHRONOUS read (q valid one clock after addr)
//           -> Quartus can map it to an embedded memory block (M4K on the
//              Cyclone II of the DE2) or to logic elements if it is tiny
//   7-segment codes, active low, gfedcba
// ---------------------------------------------------------------------------
module msg_rom (input clk, input [4:0] addr, output reg [6:0] q);
  localparam BL = 7'b1111111,  DASH = 7'b0111111,
             cH = 7'b0001001,  cE = 7'b0000110,  cL = 7'b1000111,  cO = 7'b1000000,
             cd = 7'b0100001,  cS = 7'b0010010,  cA = 7'b0001000,  cb = 7'b0000011,
             c3 = 7'b0110000,  cP = 7'b0001100,
             cI = 7'b1111001,  cU = 7'b1000001,  c0 = 7'b1000000,  c2 = 7'b0100100;
  always @(posedge clk)
    case (addr)                          // message: "HELLO dSd LAb3 - EIU23023   "
      5'd0:  q <= cH;    5'd1:  q <= cE;    5'd2:  q <= cL;    5'd3:  q <= cL;
      5'd4:  q <= cO;    5'd5:  q <= BL;    5'd6:  q <= cd;    5'd7:  q <= cS;
      5'd8:  q <= cd;    5'd9:  q <= BL;    5'd10: q <= cL;    5'd11: q <= cA;
      5'd12: q <= cb;    5'd13: q <= c3;    5'd14: q <= BL;    5'd15: q <= DASH;
      5'd16: q <= BL;
      // student ID EEEEIU23023 -> last 8 characters "EIU23023"
      5'd17: q <= cE;    5'd18: q <= cI;    5'd19: q <= cU;    5'd20: q <= c2;
      5'd21: q <= c3;    5'd22: q <= c0;    5'd23: q <= c2;    5'd24: q <= c3;
      5'd25: q <= BL;    5'd26: q <= BL;    5'd27: q <= BL;
      default: q <= BL;
    endcase
endmodule

// ---------------------------------------------------------------------------
// scroller : address counter + 8-character shift register
// ---------------------------------------------------------------------------
module scroller #(parameter [4:0] LEN = 5'd28)
  (input clk, input rst_n, input step, output [55:0] disp, output [4:0] addr_o);
  reg  [4:0]  addr;
  reg  [55:0] sh;
  wire [6:0]  ch;
  msg_rom rom (.clk(clk), .addr(addr), .q(ch));

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      addr <= 5'd0;
      sh   <= {56{1'b1}};                     // all eight characters blank
    end else if (step) begin
      sh   <= {sh[48:0], ch};                 // shift left, new character at HEX0
      addr <= (addr == LEN - 5'd1) ? 5'd0 : addr + 5'd1;
    end

  assign disp   = sh;
  assign addr_o = addr;
endmodule

// ---------------------------------------------------------------------------
// Top level
//   SW[1:0] speed (1, 2, 4, 8 characters/s)   SW[2] = pause   KEY[3] = reset
//   HEX7..HEX0 = scrolling text        LEDR[4:0] = ROM address
// ---------------------------------------------------------------------------
module lab3_ex4 #(parameter integer CLK_HZ = 50_000_000)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3];
  wire t1, t2, t4, t8, tick;
  wire [55:0] d;
  wire [4:0]  a;
  tick_gen #(.N(CLK_HZ))     g1 (.clk(clk), .rst_n(rst_n), .tick(t1));
  tick_gen #(.N(CLK_HZ / 2)) g2 (.clk(clk), .rst_n(rst_n), .tick(t2));
  tick_gen #(.N(CLK_HZ / 4)) g4 (.clk(clk), .rst_n(rst_n), .tick(t4));
  tick_gen #(.N(CLK_HZ / 8)) g8 (.clk(clk), .rst_n(rst_n), .tick(t8));
  assign tick = (SW[1:0] == 2'd0) ? t1 : (SW[1:0] == 2'd1) ? t2 : (SW[1:0] == 2'd2) ? t4 : t8;

  scroller #(.LEN(5'd28)) u_sc (.clk(clk), .rst_n(rst_n), .step(tick & ~SW[2]),
                               .disp(d), .addr_o(a));

  assign {HEX7, HEX6, HEX5, HEX4, HEX3, HEX2, HEX1, HEX0} = d;
  assign LEDR = {13'b0, a};
  assign LEDG = {8'b0, SW[2]};
endmodule

// ============================================================================
//  DSD Lab 3 - Experiment 5 : RAM - pattern recorder and player
//  A small digital system: controller FSM + address/length registers + RAM
//  Dang Chi Thanh - EEEEIU23023 - board: Terasic DE2 (Cyclone II EP2C35F672C6)
// ============================================================================

// ---------------------------------------------------------------------------
// ram16x8 : single-port RAM, synchronous write and synchronous read
//           (read-first: dout shows the OLD word during a write)
//           Quartus infers an embedded memory block from this template
//           (M4K on the Cyclone II of the DE2, M9K on the Cyclone IV).
// ---------------------------------------------------------------------------
module ram16x8 (input clk, input we, input [3:0] addr, input [7:0] din,
                output reg [7:0] dout);
  reg [7:0] mem [0:15];
  always @(posedge clk) begin
    if (we) mem[addr] <= din;       // synchronous write
    dout <= mem[addr];              // synchronous read (old data during a write)
  end
endmodule

// ---------------------------------------------------------------------------
// recorder : controller FSM
//   REC   : wait for a 'store' pulse (KEY1) -> WRITE
//   WRITE : one clock with we = 1, then addr+1, len+1 -> REC
//   PLAY  : on every tick show the next stored word, loop over 0..len-1
//   mode = 0 record, 1 play;  clear empties the memory (len = 0)
//   In REC the address always points to the next free word (addr = len).
// ---------------------------------------------------------------------------
module recorder (input clk, input rst_n, input mode, input store, input clear,
                 input tick, output reg we, output reg [3:0] addr,
                 output reg [4:0] len, output [1:0] state);
  localparam REC = 2'd0, WRITE = 2'd1, PLAY = 2'd2;
  reg [1:0] st;
  wire full = (len == 5'd16);

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      st   <= REC;
      we   <= 1'b0;
      addr <= 4'd0;
      len  <= 5'd0;
    end else begin
      we <= 1'b0;                                   // default: no write
      if (clear) begin                              // clear has priority
        st   <= REC;
        addr <= 4'd0;
        len  <= 5'd0;
      end else
        case (st)
          REC:
            if (mode) begin
              if (len != 5'd0) begin                // PLAY only if something is stored
                st   <= PLAY;
                addr <= 4'd0;
              end
            end else if (store && !full) begin      // ignore KEY1 when full
              st <= WRITE;
              we <= 1'b1;                           // we = 1 during the WRITE clock
            end
          WRITE: begin                              // mem[addr] is written at this edge
            addr <= addr + 4'd1;
            len  <= len + 5'd1;
            st   <= REC;
          end
          PLAY:
            if (!mode) begin                        // back to record: next free word
              st   <= REC;
              addr <= len[3:0];
            end else if (tick)
              addr <= (addr == len[3:0] - 4'd1) ? 4'd0 : addr + 4'd1;
          default: st <= REC;
        endcase
    end

  assign state = st;
endmodule

// ---------------------------------------------------------------------------
// Top level
//   SW[7:0] = data to record   SW[17] = mode (0 record, 1 play)
//   KEY[1] = store (record one word)   KEY[0] = clear memory   KEY[3] = reset
//   LEDR[7:0] = played word (play) or switch data (record)
//   HEX1-HEX0 = RAM output    HEX5-HEX4 = address    HEX7-HEX6 = length
//   LEDG[0] = REC, LEDG[1] = PLAY, LEDG[2] = memory full
// ---------------------------------------------------------------------------
module lab3_ex5 #(parameter integer CLK_HZ = 50_000_000)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3];
  wire tick, store, clear, h1, h0, we;
  wire [3:0] addr;
  wire [4:0] len;
  wire [1:0] st;
  wire [7:0] q;

  tick_gen #(.N(CLK_HZ / 2)) g2 (.clk(clk), .rst_n(rst_n), .tick(tick));     // 2 words/s
  key_pulse k1 (.clk(clk), .rst_n(rst_n), .key_n(KEY[1]), .pulse(store), .pressed(h1));
  key_pulse k0 (.clk(clk), .rst_n(rst_n), .key_n(KEY[0]), .pulse(clear), .pressed(h0));

  recorder u_ctl (.clk(clk), .rst_n(rst_n), .mode(SW[17]), .store(store), .clear(clear),
                  .tick(tick), .we(we), .addr(addr), .len(len), .state(st));
  ram16x8  u_ram (.clk(clk), .we(we), .addr(addr), .din(SW[7:0]), .dout(q));

  assign LEDR = {10'b0, (st == 2'd2) ? q : SW[7:0]};
  assign LEDG = {6'b0, len == 5'd16, st == 2'd2, st != 2'd2};
  hex7seg h_0 (.hex(q[3:0]),           .seg(HEX0));
  hex7seg h_1 (.hex(q[7:4]),           .seg(HEX1));
  hex7seg h_4 (.hex(addr),             .seg(HEX4));
  hex7seg h_5 (.hex(4'd0),             .seg(HEX5));
  hex7seg h_6 (.hex(len[3:0]),         .seg(HEX6));
  hex7seg h_7 (.hex({3'b0, len[4]}),   .seg(HEX7));
  assign HEX2 = 7'h7F, HEX3 = 7'h7F;
endmodule

