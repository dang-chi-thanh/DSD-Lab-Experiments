`timescale 1ns/1ps
// Self-checking testbench for Experiment 3: element-level checks (as in tb_lab2)
// and the 9-step board procedure on the top level (KEY0/KEY1 are active low).
module tb_ex3;
  integer err = 0;

  // ---- element level ----
  reg d = 0, g = 0, en = 0, rs = 1, mclk = 0; reg [7:0] dr = 0;
  wire ql, qa, qs; wire [7:0] qr;
  d_latch   l1 (.g(g), .d(d), .q(ql));
  dff_async f1 (.clk(mclk), .rst_n(rs), .d(d), .q(qa));
  dff_sync  f2 (.clk(mclk), .rst_n(rs), .d(d), .q(qs));
  reg_en #(8) r1 (.clk(mclk), .rst_n(rs), .en(en), .d(dr), .q(qr));

  // ---- top level ----
  reg [17:0] SW = 0; reg [3:0] KEY = 4'hF;
  wire [17:0] LEDR; wire [8:0] LEDG;
  wire [6:0] H0, H1, H2, H3, H4, H5, H6, H7;
  lab2_ex3 top (.CLOCK_50(1'b0), .KEY(KEY), .SW(SW), .LEDR(LEDR), .LEDG(LEDG),
      .HEX0(H0), .HEX1(H1), .HEX2(H2), .HEX3(H3), .HEX4(H4), .HEX5(H5), .HEX6(H6), .HEX7(H7));
  reg [6:0] ref7 [0:15];

  task chk(input cond, input [255:0] msg);
    begin if (!cond) begin err = err + 1; $display("  FAIL: %0s", msg); end end
  endtask
  task press_key0; begin KEY[0] = 0; #5; end endtask   // clock = 1 (rising edge)
  task release_key0; begin KEY[0] = 1; #5; end endtask

  initial begin
    ref7[0]=7'b1000000; ref7[10]=7'b0001000; ref7[5]=7'b0010010;

    // ================= element level =================
    d = 1; g = 1; #5; chk(ql === 1, "latch transparent");
    g = 0; d = 0; #5; chk(ql === 1, "latch holds");
    mclk = 1; #5; mclk = 0; #5;                          // clock d = 0
    d = 1; mclk = 1; #5; mclk = 0; #5;                   // both FFs = 1
    chk(qa === 1 && qs === 1, "FFs capture d at the edge");
    rs = 0; #5;                                          // reset pressed, no clock
    chk(qa === 0, "async reset acts without clock");
    chk(qs === 1, "sync reset waits for the clock");
    mclk = 1; #5; mclk = 0; #5; rs = 1;
    chk(qs === 0, "sync reset acts at the clock edge");
    dr = 8'hA5; en = 0; mclk = 1; #5; mclk = 0; #5; chk(qr === 8'h00, "enable off: hold");
    en = 1;            mclk = 1; #5; mclk = 0; #5; chk(qr === 8'hA5, "enable on: load");
    $display("element level (as in tb_lab2)          : errors = %0d", err);

    // ================= board procedure =================
    // preparation: clear flip-flops (KEY1 down + one clock), then load them with 1
    KEY[1] = 0; press_key0; release_key0; KEY[1] = 1;
    SW[1] = 1; SW[0] = 1; #1; press_key0; release_key0;   // FFs = 1, latch = 1
    SW[1] = 0; #1;

    // step 1: press KEY1 (reset), SW1 = 0
    KEY[1] = 0; #1;
    chk(LEDR[1] === 0, "step1: async FF cleared");
    chk(LEDR[2] === 1, "step1: sync FF unchanged (no clock)");
    chk(LEDR[0] === 1, "step1: latch keeps old value");
    chk(LEDG[0] === 1, "step1: LEDG0 = reset active");
    KEY[1] = 1; #1; chk(LEDG[0] === 0, "step1: LEDG0 off after release");

    // step 2: SW1 = 1, toggle SW0
    SW[1] = 1; SW[0] = 0; #1; chk(LEDR[0] === 0, "step2: latch follows 0");
    SW[0] = 1; #1;            chk(LEDR[0] === 1, "step2: latch follows 1");
    SW[0] = 0; #1;            chk(LEDR[0] === 0, "step2: latch follows 0 again");
    chk(LEDR[1] === 0 && LEDR[2] === 1, "step2: FFs unchanged");

    // step 3: SW1 = 0, toggle SW0 -> latch holds
    SW[1] = 0; SW[0] = 1; #1; chk(LEDR[0] === 0, "step3: latch holds 0");
    SW[0] = 0; #1;            chk(LEDR[0] === 0, "step3: latch still holds");

    // step 4: SW0 = 1, press KEY0 once
    SW[0] = 1; #1;
    press_key0; chk(LEDG[8] === 1, "step4: LEDG8 = clock level");
    chk(LEDR[1] === 1 && LEDR[2] === 1, "step4: FFs = 1 when pressing");
    release_key0; chk(LEDG[8] === 0, "step4: clock level 0 after release");

    // step 5: SW0 = 0, no press -> FFs stay 1
    SW[0] = 0; #5; chk(LEDR[1] === 1 && LEDR[2] === 1, "step5: FFs wait for an edge");

    // step 6: SW0 = 1, press KEY0, then hold KEY1 down
    SW[0] = 1; #1; press_key0; release_key0;
    KEY[1] = 0; #1;
    chk(LEDR[1] === 0, "step6: async reset immediate");
    chk(LEDR[2] === 1, "step6: sync FF still 1");

    // step 7: keep KEY1 down, press KEY0
    press_key0; chk(LEDR[2] === 0, "step7: sync reset at the clock edge"); release_key0;

    // step 8: (release KEY1) SW17..10 = A5, SW2 = 0, press KEY0 -> unchanged
    KEY[1] = 1; #1;
    SW[17:10] = 8'hA5; SW[2] = 0; #1; press_key0; release_key0;
    chk(H0 === ref7[0] && H1 === ref7[0], "step8: HEX1-0 unchanged (enable off)");

    // step 9: SW2 = 1, press KEY0 -> A5
    SW[2] = 1; #1; press_key0; release_key0;
    chk(H1 === ref7[10] && H0 === ref7[5], "step9: HEX1-0 = A5");
    chk(LEDR[17:10] === 8'b10100101, "step9: LEDR17..10 = 10100101");
    chk(H2 === 7'h7F && H3 === 7'h7F && H4 === 7'h7F && H5 === 7'h7F && H6 === 7'h7F && H7 === 7'h7F, "HEX7-2 blank");
    $display("board procedure steps 1..9             : errors = %0d", err);

    if (err == 0) $display("Ex3 : PASS"); else $display("Ex3 : FAIL (%0d errors)", err);
    $finish;
  end
endmodule
