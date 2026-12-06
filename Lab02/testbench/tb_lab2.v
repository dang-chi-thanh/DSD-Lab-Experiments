// ============================================================================
//  Self-checking testbench for all Lab 2 Verilog designs
//  see run_sim.txt
// ============================================================================
`timescale 1ns/1ps
module tb_lab2;
  integer err = 0, i, j;
  // ------------------------------------------------ Ex1: hex7seg exhaustive
  reg  [3:0] hx; wire [6:0] sg;
  hex7seg dut1 (.hex(hx), .seg(sg));
  reg [6:0] ref7 [0:15];
  // ------------------------------------------------ Ex2: ALU exhaustive
  reg [3:0] a, b; reg [2:0] op;
  wire [3:0] y; wire c, v, z, n;
  alu4 dut2 (.a(a), .b(b), .op(op), .y(y), .c(c), .v(v), .z(z), .n(n));
  reg [3:0] ey; reg ec, ev; reg [4:0] t;
  // ------------------------------------------------ Ex3 / Ex4 / Ex5 clocked
  reg clk = 0, rst_n = 0; always #10 clk = ~clk;      // 50 MHz
  reg d = 0, g = 0, en = 0, rs = 1; reg mclk = 0;
  wire ql, qa, qs; wire [7:0] qr; reg [7:0] dr = 0;
  d_latch   l1 (.g(g), .d(d), .q(ql));
  dff_async f1 (.clk(mclk), .rst_n(rs), .d(d), .q(qa));
  dff_sync  f2 (.clk(mclk), .rst_n(rs), .d(d), .q(qs));
  reg_en #(8) r1 (.clk(mclk), .rst_n(rs), .en(en), .d(dr), .q(qr));
  // stopwatch with a 10-cycle "second"
  reg [3:0] KEY = 4'hF; reg [17:0] SW = 0;
  wire [17:0] LR4; wire [8:0] LG4; wire [6:0] H4[0:7];
  lab2_ex4 #(.CLK_HZ(1000), .STUDENT_ID(16'h2468)) sw4 (clk, KEY, SW, LR4, LG4,
      H4[0], H4[1], H4[2], H4[3], H4[4], H4[5], H4[6], H4[7]);
  wire [17:0] LR5; wire [8:0] LG5; wire [6:0] H5[0:7];
  lab2_ex5 #(.CLK_HZ(200)) sw5 (clk, KEY, SW, LR5, LG5, H5[0], H5[1], H5[2], H5[3], H5[4], H5[5], H5[6], H5[7]);
  wire [7:0] lq; reg len = 0, lload = 0;
  lfsr8 lf (.clk(clk), .rst_n(rst_n), .en(len), .load(lload), .seed(8'h01), .q(lq));

  function [6:0] seg_of(input [6:0] s); seg_of = s; endfunction
  function integer dec(input [6:0] s);          // 7-seg pattern -> digit
    integer k; begin dec = -1; for (k = 0; k < 16; k = k + 1) if (ref7[k] == s) dec = k; end
  endfunction

  initial begin
    $dumpfile("lab2.vcd"); $dumpvars(0, tb_lab2);
    ref7[0]=7'b1000000; ref7[1]=7'b1111001; ref7[2]=7'b0100100; ref7[3]=7'b0110000;
    ref7[4]=7'b0011001; ref7[5]=7'b0010010; ref7[6]=7'b0000010; ref7[7]=7'b1111000;
    ref7[8]=7'b0000000; ref7[9]=7'b0010000; ref7[10]=7'b0001000; ref7[11]=7'b0000011;
    ref7[12]=7'b1000110; ref7[13]=7'b0100001; ref7[14]=7'b0000110; ref7[15]=7'b0001110;
    // ---- Ex1
    for (i = 0; i < 16; i = i + 1) begin hx = i; #1; if (sg !== ref7[i]) err = err + 1; end
    $display("Ex1 hex7seg      : 16 patterns checked, errors so far = %0d", err);
    // ---- Ex2
    for (i = 0; i < 2048; i = i + 1) begin
      {op, b, a} = i; #1;
      ec = 0; ev = 0;
      case (op)
        0: begin t = a + b; ey = t[3:0]; ec = t[4]; ev = ($signed(a) + $signed(b) > 7) || ($signed(a) + $signed(b) < -8); end
        1: begin t = {1'b0,a} + {1'b0,~b} + 1; ey = t[3:0]; ec = (a >= b); ev = ($signed(a) - $signed(b) > 7) || ($signed(a) - $signed(b) < -8); end
        2: ey = a & b;  3: ey = a | b;  4: ey = a ^ b;  5: ey = ~a;
        6: begin ey = a << 1; ec = a[3]; end
        7: begin ey = a >> 1; ec = a[0]; end
      endcase
      if (y !== ey || c !== ec || v !== ev || z !== (ey == 0) || n !== ey[3]) err = err + 1;
    end
    $display("Ex2 alu4         : 2048 vectors checked, errors so far = %0d", err);
    // ---- Ex3 : latch transparent / hold, async vs sync reset, register enable
    d = 1; g = 1; #5; if (ql !== 1) err = err + 1;
    g = 0; d = 0; #5; if (ql !== 1) err = err + 1;               // holds
    mclk = 1; #5; mclk = 0; #5;                                  // clock d = 0
    d = 1; mclk = 1; #5; mclk = 0; #5;                           // both FFs = 1
    if (qa !== 1 || qs !== 1) err = err + 1;
    rs = 0; #5;                                                  // reset pressed, no clock
    if (qa !== 0 || qs !== 1) err = err + 1;                     // async clears, sync waits
    mclk = 1; #5; mclk = 0; #5; rs = 1;
    if (qs !== 0) err = err + 1;                                 // sync cleared at the edge
    dr = 8'hA5; en = 0; mclk = 1; #5; mclk = 0; #5; if (qr !== 8'h00) err = err + 1;
    en = 1;            mclk = 1; #5; mclk = 0; #5; if (qr !== 8'hA5) err = err + 1;
    $display("Ex3 storage      : latch/FF/reset/enable checks, errors so far = %0d", err);
    // ---- Ex4 : stopwatch, 1 s = 1000 clocks, fast mode = 10 clocks
    rst_n = 1; KEY[3] = 0; #100; KEY[3] = 1;
    SW[0] = 1; SW[17] = 1;                          // run, fast
    repeat (10 * 75 + 5) @(posedge clk);            // 75 "seconds"
    #1;
    if (dec(H4[1]) * 10 + dec(H4[0]) !== 15 || dec(H4[3]) * 10 + dec(H4[2]) !== 1) err = err + 1;
    $display("Ex4 stopwatch    : after 75 s display = %0d%0d:%0d%0d (expect 01:15), ID = %0h%0h%0h%0h, errors so far = %0d",
             dec(H4[3]), dec(H4[2]), dec(H4[1]), dec(H4[0]), dec(H4[7]), dec(H4[6]), dec(H4[5]), dec(H4[4]), err);
    SW[0] = 0; repeat (200) @(posedge clk); #1;     // stopped: no change
    if (dec(H4[0]) !== 5) err = err + 1;
    KEY[0] = 0; @(posedge clk); @(posedge clk); KEY[0] = 1; #1;
    if (dec(H4[0]) !== 0 || dec(H4[1]) !== 0 || dec(H4[2]) !== 0) err = err + 1;
    $display("Ex4 stop & clear : errors so far = %0d", err);
    // ---- Ex5 : LFSR period 255, Knight Rider bounce
    len = 1; lload = 0;
    @(posedge clk); #1;
    j = 0;
    begin : per
      for (i = 1; i < 300; i = i + 1) begin
        @(posedge clk); #1;
        if (lq == 8'h01 && j == 0) j = i;
      end
    end
    if (j !== 254) err = err + 1;                   // returned to seed after 255 steps
    $display("Ex5 lfsr8        : period = %0d (expect 255), errors so far = %0d", j + 1, err);
    SW = 0; KEY[3] = 0; #50; KEY[3] = 1;
    j = 0;
    for (i = 0; i < 40; i = i + 1) begin
      @(posedge sw5.t2); #1;
      if (LR5 == 18'h20000) j = j + 1;              // reached the MSB end
      if ($countones(LR5) !== 1) err = err + 1;     // exactly one LED lit
    end
    if (j < 1) err = err + 1;
    $display("Ex5 knight rider : one LED lit, bounced at MSB %0d time(s), errors so far = %0d", j, err);
    $display("RESULT: %0d errors -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
