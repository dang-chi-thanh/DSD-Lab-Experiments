`timescale 1ns/1ps
// Self-checking testbench for Experiment 4: tick_gen, bcd_counter, stopwatch
module tb_ex4;
  integer err = 0, i;
  reg clk = 0; always #10 clk = ~clk;                // 50 MHz

  task chk(input cond, input [255:0] msg);
    begin if (!cond) begin err = err + 1; $display("  FAIL @%0t: %0s", $time, msg); end end
  endtask

  // ---------------- tick_gen alone (N = 7) ----------------
  reg rst_tg = 0; wire tg_tick;
  tick_gen #(.N(7)) tg (.clk(clk), .rst_n(rst_tg), .tick(tg_tick));
  integer since = 0, tg_cnt = 0; reg prev_t = 0, seen = 0;
  always @(posedge clk) if (rst_tg) begin
    if (tg_tick) begin
      if (prev_t) begin err = err + 1; $display("  FAIL: tick wider than 1 clock"); end
      if (seen && since != 7) begin err = err + 1; $display("  FAIL: tick spacing %0d", since); end
      seen = 1; since = 1; tg_cnt = tg_cnt + 1;
    end else since = since + 1;
    prev_t = tg_tick;
  end

  // ---------------- bcd_counter alone (MAX = 5) ----------------
  reg brst = 0, bclr = 0, ben = 0; wire [3:0] bq; wire bco;
  bcd_counter #(.MAX(4'd5)) bc (.clk(clk), .rst_n(brst), .clr(bclr), .en(ben), .q(bq), .co(bco));

  // ---------------- stopwatch ----------------
  reg [3:0] KEY = 4'hF; reg [17:0] SW = 0;
  wire [17:0] LR; wire [8:0] LG; wire [6:0] H [0:7];
  lab2_ex4 #(.CLK_HZ(1000), .STUDENT_ID(16'h3023)) sw4 (clk, KEY, SW, LR, LG,
      H[0], H[1], H[2], H[3], H[4], H[5], H[6], H[7]);

  reg [6:0] ref7 [0:15];
  function integer dec(input [6:0] s);
    integer k; begin dec = -1; for (k = 0; k < 16; k = k + 1) if (ref7[k] == s) dec = k; end
  endfunction
  function integer secs;                              // display value in seconds
    input dummy;
    begin secs = (dec(H[3]) * 10 + dec(H[2])) * 60 + dec(H[1]) * 10 + dec(H[0]); end
  endfunction

  // reference counter of counted ticks (mod 3600) and of blink toggles
  integer tc = 0, tot = 0;
  always @(posedge clk) begin
    if (!KEY[3])                   begin tc <= 0; tot <= 0; end
    else begin
      if (sw4.tick & SW[0])        tot <= tot + 1;
      if (!KEY[0])                 tc <= 0;
      else if (sw4.tick & SW[0])   tc <= (tc == 3599) ? 0 : tc + 1;
    end
  end

  initial begin
    ref7[0]=7'b1000000; ref7[1]=7'b1111001; ref7[2]=7'b0100100; ref7[3]=7'b0110000;
    ref7[4]=7'b0011001; ref7[5]=7'b0010010; ref7[6]=7'b0000010; ref7[7]=7'b1111000;
    ref7[8]=7'b0000000; ref7[9]=7'b0010000; ref7[10]=7'b0001000; ref7[11]=7'b0000011;
    ref7[12]=7'b1000110; ref7[13]=7'b0100001; ref7[14]=7'b0000110; ref7[15]=7'b0001110;

    // ---- tick_gen
    #55; rst_tg = 1; repeat (100) @(posedge clk); #1;
    chk(tg_cnt >= 13, "tick_gen produced about 100/7 ticks");
    $display("tick_gen N=7 (width 1, spacing 7)      : %0d ticks, errors = %0d", tg_cnt, err);

    // ---- bcd_counter: counts 0..5, wraps, co only with en
    #35; brst = 1; @(posedge clk); #1;
    chk(bq === 0 && bco === 0, "bcd reset state");
    @(posedge clk); #1; chk(bq === 0, "bcd holds with en = 0");
    ben = 1; #1; chk(bco === 0, "co low at q = 0");
    for (i = 1; i <= 5; i = i + 1) begin @(posedge clk); #1; chk(bq === i, "bcd counts up"); end
    chk(bco === 1, "co = 1 at MAX with en");
    ben = 0; #1; chk(bco === 0, "co = 0 at MAX without en");
    ben = 1; @(posedge clk); #1; chk(bq === 0, "bcd wraps MAX -> 0");
    @(posedge clk); #1; @(posedge clk); #1;               // q = 2
    bclr = 1; #1; chk(bq === 2, "clear is synchronous (no change before the edge)");
    @(posedge clk); #1; chk(bq === 0, "clear acts at the edge"); bclr = 0; ben = 0;
    brst = 0; $display("bcd_counter (MAX 5, co, clear)           : errors = %0d", err);

    // ---- stopwatch (1 s = 1000 clocks, fast mode: 10 clocks)
    KEY[3] = 0; #100; KEY[3] = 1;
    chk(secs(0) === 0, "step1: 00:00 after reset");
    SW[0] = 1; SW[17] = 1;                                   // run, fast
    repeat (10 * 75 + 5) @(posedge clk); #1;
    chk(secs(0) === 75, "fast: 75 'seconds' -> 01:15");
    $display("stopwatch after 75 s (fast) = %0d%0d:%0d%0d (expect 01:15), ID = %0d%0d%0d%0d",
             dec(H[3]), dec(H[2]), dec(H[1]), dec(H[0]), dec(H[7]), dec(H[6]), dec(H[5]), dec(H[4]));
    chk(dec(H[7]) === 3 && dec(H[6]) === 0 && dec(H[5]) === 2 && dec(H[4]) === 3, "ID digits 3023");

    SW[0] = 0; repeat (200) @(posedge clk); #1;              // stop: frozen
    chk(secs(0) === 75, "step3: frozen while SW0 = 0");
    SW[0] = 1; repeat (100) @(posedge clk); #1;              // run again: continues
    chk(secs(0) > 75, "step3: continues from the same value");
    SW[0] = 0; #1;

    KEY[0] = 0; @(posedge clk); @(posedge clk); KEY[0] = 1; #1;   // clear
    chk(secs(0) === 0, "step4: clear -> 00:00");

    // normal speed: 1 s = 1000 clocks
    SW[17] = 0; SW[0] = 1; repeat (2500) @(posedge clk); #1;
    chk(secs(0) === tc, "normal mode: display = number of 1 s ticks");
    chk(tc === 2 || tc === 3, "normal mode: about 1 count per 1000 clocks");
    $display("normal mode, 2500 clocks               : display = %0d s (ticks counted = %0d)", secs(0), tc);

    // fast mode wrap: 59:59 -> 00:00
    KEY[0] = 0; @(posedge clk); @(posedge clk); KEY[0] = 1; SW[17] = 1;
    while (tc !== 3599) @(posedge clk);
    #1; chk(secs(0) === 3599, "fast: 59:59 reached");
    while (tc !== 0) @(posedge clk);
    #1; chk(secs(0) === 0, "fast: wraps 59:59 -> 00:00");
    repeat (10 * 61) @(posedge clk); #1;
    chk(secs(0) === tc, "fast: keeps counting after the wrap");
    $display("fast mode wrap 59:59 -> 00:00          : errors = %0d", err);

    // blink LED toggles once per counted second
    chk(LG[0] === tot[0], "LEDG0 toggles once per counted second");

    // asynchronous reset in the middle of counting
    KEY[3] = 0; #1; chk(secs(0) === 0, "async reset clears at once (no clock needed)");
    KEY[3] = 1;

    if (err == 0) $display("Ex4 : PASS"); else $display("Ex4 : FAIL (%0d errors)", err);
    $finish;
  end
endmodule
