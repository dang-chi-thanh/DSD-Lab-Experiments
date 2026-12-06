// ============================================================================
//  DSD Lab 3 - self-checking testbench for Experiments 1 - 5
//  Runs the five TOP-LEVEL modules with a 50 MHz clock; the tick generators
//  are scaled down with CLK_HZ so that one "second" lasts only a few clocks.
//  Dang Chi Thanh - EEEEIU23023
//  iverilog -g2012 -s tb_lab3 <design files> tb_lab3.v && vvp a.out
// ============================================================================
`timescale 1ns/1ps
module tb_lab3;
  reg clk = 1'b0;
  always #10 clk = ~clk;                          // 50 MHz
  integer errors = 0, e0, i, k, n;

  task check(input cond, input [8*64-1:0] msg);
    if (!cond) begin errors = errors + 1; $display("  ERROR: %0s (t = %0t)", msg, $time); end
  endtask

  // ------------------------------------------------------------------ Ex1
  reg  [3:0]  key1 = 4'b1111;
  wire [8:0]  g1;
  lab3_ex1 dut1 (.CLOCK_50(clk), .KEY(key1), .SW(18'd0), .LEDR(), .LEDG(g1),
                 .HEX0(), .HEX1(), .HEX2(), .HEX3(), .HEX4(), .HEX5(), .HEX6(), .HEX7());
  integer pulses = 0, plen = 0, maxplen = 0;
  always @(negedge clk) begin
    if (dut1.p_count) begin plen = plen + 1; if (plen > maxplen) maxplen = plen; end
    else begin if (plen > 0) pulses = pulses + 1; plen = 0; end
  end
  task press1(input integer len);                 // KEY1 low for len clocks
    begin @(negedge clk) key1[1] = 1'b0; repeat (len) @(negedge clk); key1[1] = 1'b1; repeat (20) @(negedge clk); end
  endtask

  // ------------------------------------------------------------------ Ex2
  reg  [3:0]  key2 = 4'b1111;
  reg  [17:0] sw2  = 18'd0;
  wire [17:0] r2;
  wire [8:0]  g2;
  lab3_ex2 dut2 (.CLOCK_50(clk), .KEY(key2), .SW(sw2), .LEDR(r2), .LEDG(g2),
                 .HEX0(), .HEX1(), .HEX2(), .HEX3(), .HEX4(), .HEX5(), .HEX6(), .HEX7());
  //                bit:  1  2  3  4  5  6  7  8  9 10 11
  reg [10:0] xs      = 11'b10110111011;           // x of bit 1 is bit 10 (MSB first)
  integer mz_pre [1:11], mo_st[1:11], mo_z[1:11], me_st[1:11];
  initial begin
    mz_pre[1]=0; mo_st[1]=1; mo_z[1]=0; me_st[1]=1;
    mz_pre[2]=0; mo_st[2]=2; mo_z[2]=0; me_st[2]=2;
    mz_pre[3]=0; mo_st[3]=3; mo_z[3]=0; me_st[3]=3;
    mz_pre[4]=1; mo_st[4]=4; mo_z[4]=1; me_st[4]=1;
    mz_pre[5]=0; mo_st[5]=2; mo_z[5]=0; me_st[5]=2;
    mz_pre[6]=0; mo_st[6]=3; mo_z[6]=0; me_st[6]=3;
    mz_pre[7]=1; mo_st[7]=4; mo_z[7]=1; me_st[7]=1;
    mz_pre[8]=0; mo_st[8]=1; mo_z[8]=0; me_st[8]=1;
    mz_pre[9]=0; mo_st[9]=2; mo_z[9]=0; me_st[9]=2;
    mz_pre[10]=0; mo_st[10]=3; mo_z[10]=0; me_st[10]=3;
    mz_pre[11]=1; mo_st[11]=4; mo_z[11]=1; me_st[11]=1;
  end

  // ------------------------------------------------------------------ Ex3
  reg  [3:0]  key3 = 4'b1111;
  reg  [17:0] sw3  = 18'd0;
  wire [17:0] r3;
  wire [8:0]  g3;
  lab3_ex3 #(.CLK_HZ(40)) dut3 (.CLOCK_50(clk), .KEY(key3), .SW(sw3), .LEDR(r3), .LEDG(g3),
                 .HEX0(), .HEX1(), .HEX2(), .HEX3(), .HEX4(), .HEX5(), .HEX6(), .HEX7());
  integer bad_lamps = 0;
  always @(negedge clk) begin                      // safety: never green/yellow on both roads
    if (key3[3] && (dut3.ns[2] == 1'b0) && (dut3.ew[2] == 1'b0)) bad_lamps = bad_lamps + 1;
  end
  // time spent in one state, in "seconds" (ticks)
  task wait_state_change(output integer st_old, output integer secs);
    integer c;
    begin
      st_old = dut3.st; c = 0;
      while (dut3.st == st_old) begin @(negedge clk); if (dut3.tick) c = c + 1; end
      secs = c;
    end
  endtask

  // ------------------------------------------------------------------ Ex4
  reg  [3:0]  key4 = 4'b1111;
  reg  [17:0] sw4  = 18'd0;
  wire [17:0] r4;
  wire [8:0]  g4;
  wire [6:0]  h40, h41, h42, h43, h44, h45, h46, h47;
  lab3_ex4 #(.CLK_HZ(16)) dut4 (.CLOCK_50(clk), .KEY(key4), .SW(sw4), .LEDR(r4), .LEDG(g4),
                 .HEX0(h40), .HEX1(h41), .HEX2(h42), .HEX3(h43),
                 .HEX4(h44), .HEX5(h45), .HEX6(h46), .HEX7(h47));
  localparam [6:0] cH = 7'b0001001, cE = 7'b0000110, cL = 7'b1000111, cO = 7'b1000000;
  integer steps4 = 0;
  always @(negedge clk) if (dut4.u_sc.step) steps4 = steps4 + 1;

  // ------------------------------------------------------------------ Ex5
  reg  [3:0]  key5 = 4'b1111;
  reg  [17:0] sw5  = 18'd0;
  wire [17:0] r5;
  wire [8:0]  g5;
  lab3_ex5 #(.CLK_HZ(40)) dut5 (.CLOCK_50(clk), .KEY(key5), .SW(sw5), .LEDR(r5), .LEDG(g5),
                 .HEX0(), .HEX1(), .HEX2(), .HEX3(), .HEX4(), .HEX5(), .HEX6(), .HEX7());
  task press5(input integer b, input [7:0] v);     // set SW7..0 = v, press KEY[b]
    begin @(negedge clk) sw5[7:0] = v; repeat (3) @(negedge clk); key5[b] = 1'b0; repeat (6) @(negedge clk);
          key5[b] = 1'b1; repeat (6) @(negedge clk); end
  endtask
  reg [8*40-1:0] seq;
  reg [8*3-1:0]  w3;
  task play5(input integer nwords);                // record the next nwords played words
    integer j, last;
    begin
      seq = 0; last = -1; j = 0;
      while (j < nwords) begin
        @(negedge clk);
        if (dut5.st == 2'd2 && dut5.addr != last) begin
          last = dut5.addr;
          @(negedge clk); @(negedge clk);          // synchronous read: q one clock later
          $sformat(w3, "%h ", r5[7:0]); seq = {seq, w3};
          j = j + 1;
        end
      end
    end
  endtask

  // ================================================================== tests
  integer so, secs, s;
  initial begin
    $dumpfile("lab3.vcd");
    $dumpvars(0, tb_lab3);
    {key1[3], key2[3], key3[3], key4[3], key5[3]} = 5'b0;   // reset all designs
    repeat (5) @(negedge clk);
    {key1[3], key2[3], key3[3], key4[3], key5[3]} = 5'b11111;
    repeat (5) @(negedge clk);

    // ---------------- Ex1: one press = one pulse, level counter counts clocks
    e0 = errors;
    press1(5); press1(40); press1(200);           // short, medium, long press
    check(dut1.presses == 8'd3, "Ex1 presses != 3");
    check(pulses == 3 && maxplen == 1, "Ex1 pulse not exactly one clock");
    check(dut1.level_cnt == 32'd245, "Ex1 level counter != 245 clocks");
    key1[0] = 1'b0; repeat (6) @(negedge clk); key1[0] = 1'b1; repeat (6) @(negedge clk);
    check(dut1.presses == 0 && dut1.level_cnt == 0, "Ex1 clear failed");
    $display("Ex1 key_pulse  : 3 presses (5, 40, 200 clocks) -> presses = 3, pulses = %0d of %0d clock, level count = 245 -> cleared by KEY0, errors = %0d",
             pulses, maxplen, errors - e0);

    // ---------------- Ex2: Moore / Mealy for the input 1 0 1 1 0 1 1 1 0 1 1
    e0 = errors;
    $display("Ex2  bit x | Mealy z before | Moore st z | Mealy st");
    for (i = 1; i <= 11; i = i + 1) begin
      sw2[0] = xs[11 - i]; repeat (3) @(negedge clk);
      n = dut2.z_mealy;
      check(n == mz_pre[i], "Ex2 Mealy z before press");
      key2[1] = 1'b0; repeat (6) @(negedge clk); key2[1] = 1'b1; repeat (6) @(negedge clk);
      check(dut2.st_moore == mo_st[i] && dut2.z_moore == mo_z[i] && dut2.st_mealy == me_st[i], "Ex2 state");
      $display("      %2d  %0d |       %0d        |    %0d    %0d  |    %0d", i, sw2[0], n, dut2.st_moore, dut2.z_moore, dut2.st_mealy);
    end
    check(dut2.hits == 8'd3 && r2[7:0] == 8'b10111011, "Ex2 hits / history");
    $display("Ex2 seq1011    : 11 bits, detections = %0d, history = %b, errors = %0d", dut2.hits, r2[7:0], errors - e0);

    // ---------------- Ex3: phase durations, safety, pedestrian request
    e0 = errors;
    key3[3] = 1'b0; repeat (3) @(negedge clk); key3[3] = 1'b1;
    wait_state_change(so, secs);                  // state 0 after reset (first phase)
    check(so == 0 && secs == 8, "Ex3 first phase");
    for (k = 0; k < 6; k = k + 1) begin
      wait_state_change(so, secs);
      $display("Ex3  state %0d lasted %0d s", so, secs);
      check(secs == ((so == 0 || so == 3) ? 8 : (so == 1 || so == 4) ? 2 : 1), "Ex3 duration");
    end
    // now in state 1 (NS yellow) - go round to state 0 and press KEY1 when t = 7
    while (!(dut3.st == 0 && dut3.t == 7)) @(negedge clk);
    key3[1] = 1'b0; repeat (6) @(negedge clk); key3[1] = 1'b1;
    check(dut3.req == 1'b1, "Ex3 req not set");
    while (!dut3.tick) @(negedge clk); @(negedge clk);
    check(dut3.t == 2, "Ex3 green not shortened to 2");
    wait_state_change(so, secs);
    check(dut3.st == 1 && dut3.req == 1'b0, "Ex3 req not cleared at yellow");
    $display("Ex3  KEY1 at t = 7 in state 0: t -> 2, yellow after %0d more s, req cleared = %0d", secs, !dut3.req);
    // KEY1 when only 2 s are left in state 3: no shortening
    while (!(dut3.st == 3 && dut3.t == 2)) @(negedge clk);
    key3[1] = 1'b0; repeat (6) @(negedge clk); key3[1] = 1'b1;
    wait_state_change(so, secs);
    check(dut3.st == 4, "Ex3 state 3 -> 4");
    $display("Ex3  KEY1 at t = 2 in state 3: phase ended normally (state %0d)", dut3.st);
    // fast mode
    sw3[17] = 1'b1;
    while (dut3.st != 0) @(negedge clk);
    s = 0;
    while (dut3.st == 0) begin @(negedge clk); s = s + 1; end
    check(s == 8 * 4, "Ex3 fast mode");
    check(bad_lamps == 0, "Ex3 two roads not red");
    $display("Ex3 traffic    : cycle 8-2-1-8-2-1 s, fast green = %0d clocks (CLK_HZ/10 = 4 per s), unsafe lamp states = %0d, errors = %0d",
             s, bad_lamps, errors - e0);

    // ---------------- Ex4: scrolling message
    e0 = errors;
    key4[3] = 1'b0; repeat (3) @(negedge clk); key4[3] = 1'b1;
    check(dut4.d == {56{1'b1}}, "Ex4 not blank after reset");
    steps4 = 0;
    while (steps4 < 5) @(negedge clk); @(negedge clk);
    check(h44 == cH && h43 == cE && h42 == cL && h41 == cL && h40 == cO, "Ex4 HELLO");
    $display("Ex4  after 5 steps HEX4..HEX0 = %b %b %b %b %b (H E L L O), LEDR = %0d", h44, h43, h42, h41, h40, r4[4:0]);
    while (steps4 < 28) @(negedge clk); @(negedge clk);
    check(r4[4:0] == 0, "Ex4 address did not wrap at 28");
    for (k = 0; k < 4; k = k + 1) begin            // speed 1, 2, 4, 8 characters per second
      sw4[1:0] = k; steps4 = 0; repeat (16 * 4) @(negedge clk);
      check(steps4 == (4 << k), "Ex4 speed");
      $display("Ex4  SW1-0 = %0d: %0d steps in 4 s", k, steps4);
    end
    sw4[2] = 1'b1; steps4 = 0; repeat (64) @(negedge clk);
    check(steps4 == 0 && g4[0] == 1'b1, "Ex4 pause");
    sw4[2] = 1'b0;
    $display("Ex4 scroller   : HELLO, wrap after 28 characters, 1/2/4/8 per s, pause, errors = %0d", errors - e0);

    // ---------------- Ex5: RAM recorder
    e0 = errors;
    key5[3] = 1'b0; repeat (3) @(negedge clk); key5[3] = 1'b1; repeat (3) @(negedge clk);
    check(g5[0] == 1 && dut5.len == 0 && dut5.addr == 0, "Ex5 reset");
    press5(1, 8'h3C); press5(1, 8'hA5); press5(1, 8'h81);
    check(dut5.len == 3 && dut5.addr == 3, "Ex5 len/addr after 3 stores");
    sw5[17] = 1'b1; play5(5);
    check(seq == "3c a5 81 3c a5 " && g5[1] == 1, "Ex5 play 3 words");
    $display("Ex5  play (len = %0d): %0s", dut5.len, seq);
    sw5[17] = 1'b0; repeat (4) @(negedge clk);
    press5(1, 8'h0F); sw5[17] = 1'b1; play5(6);
    check(seq == "3c a5 81 0f 3c a5 " && dut5.len == 4, "Ex5 play 4 words");
    $display("Ex5  play (len = %0d): %0s", dut5.len, seq);
    sw5[17] = 1'b0; repeat (4) @(negedge clk);
    for (k = 0; k < 14; k = k + 1) press5(1, 8'h10 + k);
    check(dut5.len == 16 && g5[2] == 1, "Ex5 full");
    $display("Ex5  after 12 + 2 more stores: len = %0d, LEDG2 (full) = %0d", dut5.len, g5[2]);
    press5(0, 8'h00); sw5[17] = 1'b1; repeat (100) @(negedge clk);
    check(dut5.len == 0 && g5[0] == 1 && g5[1] == 0, "Ex5 clear / no PLAY when empty");
    $display("Ex5 recorder   : clear -> len = %0d, SW17 = 1 stays in REC (LEDG0 = %0d), errors = %0d", dut5.len, g5[0], errors - e0);

    $display("RESULT: %0d errors -> %s", errors, (errors == 0) ? "PASS" : "FAIL");
    $finish;
  end
endmodule
