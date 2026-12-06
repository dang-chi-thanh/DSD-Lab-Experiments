`timescale 1ns/1ps
// Self-checking testbench for Experiment 5: lfsr8, knight_rider, top level
module tb_ex5;
  integer err = 0, i, k, n;
  reg clk = 0; always #10 clk = ~clk;                // 50 MHz

  task chk(input cond, input [255:0] msg);
    begin if (!cond) begin err = err + 1; $display("  FAIL @%0t: %0s", $time, msg); end end
  endtask

  // software model of one LFSR step
  function [7:0] lstep(input [7:0] v);
    lstep = {v[6:0], v[7] ^ v[5] ^ v[4] ^ v[3]};
  endfunction

  // ---------------- lfsr8 alone ----------------
  reg lrst = 0, len = 0, lload = 0; reg [7:0] lseed = 8'h01; wire [7:0] lq;
  lfsr8 lf (.clk(clk), .rst_n(lrst), .en(len), .load(lload), .seed(lseed), .q(lq));
  reg [255:0] seen; reg [7:0] first12 [0:11];

  // ---------------- knight_rider alone (N = 6, as in Figure 8, and N = 18) ----------------
  reg krst = 0, ken = 0; wire [5:0] kq6; wire [17:0] kq18;
  knight_rider #(6)  kr6  (.clk(clk), .rst_n(krst), .en(ken), .q(kq6));
  knight_rider #(18) kr18 (.clk(clk), .rst_n(krst), .en(ken), .q(kq18));
  integer pos, dirm;

  // ---------------- top level (CLK_HZ = 200: ticks every 100/40/20/10 clocks) ----------------
  reg [3:0] KEY = 4'hF; reg [17:0] SW = 0;
  wire [17:0] LR; wire [8:0] LG; wire [6:0] H [0:7];
  lab2_ex5 #(.CLK_HZ(200)) top (clk, KEY, SW, LR, LG, H[0], H[1], H[2], H[3], H[4], H[5], H[6], H[7]);
  reg [6:0] ref7 [0:15];
  function integer dec(input [6:0] s);
    integer j; begin dec = -1; for (j = 0; j < 16; j = j + 1) if (ref7[j] == s) dec = j; end
  endfunction
  function integer hexval; input dummy; begin hexval = dec(H[1]) * 16 + dec(H[0]); end endfunction

  integer changes; reg [17:0] lastled;
  reg [7:0] model; reg [7:0] zero_seen_flag;

  initial begin
    ref7[0]=7'b1000000; ref7[1]=7'b1111001; ref7[2]=7'b0100100; ref7[3]=7'b0110000;
    ref7[4]=7'b0011001; ref7[5]=7'b0010010; ref7[6]=7'b0000010; ref7[7]=7'b1111000;
    ref7[8]=7'b0000000; ref7[9]=7'b0010000; ref7[10]=7'b0001000; ref7[11]=7'b0000011;
    ref7[12]=7'b1000110; ref7[13]=7'b0100001; ref7[14]=7'b0000110; ref7[15]=7'b0001110;
    first12[0]=8'h01; first12[1]=8'h02; first12[2]=8'h04; first12[3]=8'h08; first12[4]=8'h11; first12[5]=8'h23;
    first12[6]=8'h47; first12[7]=8'h8E; first12[8]=8'h1C; first12[9]=8'h38; first12[10]=8'h71; first12[11]=8'hE2;

    // =============== lfsr8 ===============
    #25; lrst = 1; @(posedge clk); #1;
    chk(lq === 8'h01, "lfsr reset value 01");
    for (i = 0; i < 12; i = i + 1) begin
      chk(lq === first12[i], "lfsr sequence 01 02 04 08 11 23 47 8E 1C 38 71 E2");
      len = 1; @(posedge clk); #1;
    end
    len = 0; k = lq; repeat (5) @(posedge clk); #1; chk(lq === k, "lfsr holds when en = 0");
    // period 255 and every non-zero value exactly once
    lrst = 0; #3; lrst = 1; @(posedge clk); #1; chk(lq === 8'h01, "lfsr back to 01 after reset");
    seen = 0; n = 0; len = 1;
    for (i = 0; i < 255; i = i + 1) begin
      if (lq === 8'h00) err = err + 1;
      if (seen[lq]) err = err + 1;
      seen[lq] = 1;
      @(posedge clk); #1; n = n + 1;
    end
    chk(lq === 8'h01, "lfsr period = 255 (returns to the seed)");
    $display("lfsr8: sequence, 255 distinct non-zero states, period 255 : errors = %0d", err);
    // load: zero seed replaced by 01, other seed loaded
    len = 0; lseed = 8'h00; lload = 1; @(posedge clk); #1; chk(lq === 8'h01, "zero seed -> 01");
    lseed = 8'hB8; @(posedge clk); #1; chk(lq === 8'hB8, "seed B8 loaded"); lload = 0;
    len = 1; @(posedge clk); #1; chk(lq === 8'h70, "B8 -> 70");
    for (i = 0; i < 600; i = i + 1) begin if (lq === 8'h00) err = err + 1; @(posedge clk); #1; end
    len = 0;
    $display("lfsr8: load, zero seed rejected, never 00 : errors = %0d", err);

    // =============== knight_rider ===============
    #25; krst = 1; @(posedge clk); #1;
    chk(kq6 === 6'b000001 && kq18 === 18'h00001, "knight rider reset: LED0 on");
    ken = 0; repeat (5) @(posedge clk); #1; chk(kq18 === 18'h00001, "holds when en = 0");
    ken = 1; pos = 0; dirm = 1;
    for (i = 0; i < 200; i = i + 1) begin
      @(posedge clk); #1;
      // model: positions 0,1,...,N-1,N-2,...,0,1,...
      if (dirm == 1) begin pos = pos + 1; if (pos == 17) dirm = 0; end
      else           begin pos = pos - 1; if (pos == 0)  dirm = 1; end
      chk(kq18 === (18'h1 << pos), "knight rider N=18 follows 0..17..0");
      chk((kq18 & (kq18 - 1)) === 0 && kq18 !== 0, "exactly one LED lit (N=18)");
      chk((kq6 & (kq6 - 1)) === 0 && kq6 !== 0, "exactly one LED lit (N=6)");
    end
    ken = 0;
    $display("knight_rider N=6 / N=18: single LED, bounces both ends     : errors = %0d", err);

    // =============== top level ===============
    SW = 18'h3FFFF; #1; SW = 0; #1;   // one input change so the combinational blocks evaluate
    KEY[3] = 0; #100; KEY[3] = 1; #1;
    chk(LR === 18'h00001, "step1: LEDR0 on after reset");
    chk(hexval(0) === 1, "step1: LFSR = 01");
    // speed 2, 5, 10, 20 steps/s -> LED changes in 2000 clocks: 20, 50, 100, 200
    for (k = 0; k < 4; k = k + 1) begin
      SW[1:0] = k; KEY[3] = 0; #50; KEY[3] = 1; #1;
      changes = 0; lastled = LR;
      repeat (2000) begin @(posedge clk); #1; if (LR !== lastled) changes = changes + 1; lastled = LR; end
      case (k)
        0: chk(changes >= 19 && changes <= 21,  "speed 00: 2 steps/s");
        1: chk(changes >= 49 && changes <= 51,  "speed 01: 5 steps/s");
        2: chk(changes >= 99 && changes <= 101, "speed 10: 10 steps/s");
        3: chk(changes >= 199 && changes <= 201,"speed 11: 20 steps/s");
      endcase
      $display("speed SW[1:0]=%0d : %0d LED steps in 2000 clocks", k, changes);
    end
    // LFSR run: 5 steps/s (every 40 clocks), compare with the software model
    SW[1:0] = 0; KEY[3] = 0; #50; KEY[3] = 1; #1;
    model = 8'h01; SW[2] = 1; #1; chk(LG[0] === 1, "LEDG0 = LFSR running");
    for (i = 0; i < 300; i = i + 1) begin
      @(posedge clk);
      if (top.t5 & SW[2]) model = lstep(model);
      #1;
      if (hexval(0) !== model) begin err = err + 1; if (err < 10) $display("  FAIL: lfsr display %0h model %0h", hexval(0), model); end
    end
    SW[2] = 0; repeat (100) @(posedge clk); #1; k = hexval(0);
    repeat (100) @(posedge clk); #1; chk(hexval(0) === k, "LFSR frozen when SW2 = 0");
    // zero seed rejected / seed B8
    SW[17:10] = 8'h00; KEY[1] = 0; @(posedge clk); @(posedge clk); #1; KEY[1] = 1;
    chk(hexval(0) === 1, "step4: seed 00 -> LFSR = 01");
    chk(H[5] === ref7[0] && H[4] === ref7[0], "HEX5-4 show the seed 00");
    SW[17:10] = 8'hB8; #1; chk(H[5] === ref7[11] && H[4] === ref7[8], "HEX5-4 show the seed B8");
    KEY[1] = 0; @(posedge clk); @(posedge clk); #1; KEY[1] = 1;
    chk(hexval(0) === 8'hB8, "step5: LFSR starts from B8");
    model = 8'hB8; SW[2] = 1; zero_seen_flag = 0;
    for (i = 0; i < 1500; i = i + 1) begin
      @(posedge clk); if (top.t5 & SW[2]) model = lstep(model); #1;
      if (hexval(0) !== model) err = err + 1;
      if (hexval(0) === 0) err = err + 1;
    end
    $display("top level: reset, 4 speeds, LFSR run, zero seed, seed B8 : errors = %0d", err);

    if (err == 0) $display("Ex5 : PASS"); else $display("Ex5 : FAIL (%0d errors)", err);
    $finish;
  end
endmodule
