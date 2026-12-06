// tb_lab8_top: simulation of the DE2-115 top level (buttons, run mode, display, PASS LED)
//   the tick dividers are made very short (N_SLOW = 8, N_FAST = 2) so the simulation is fast
`timescale 1ns/1ps
module tb_lab8_top;
  reg         CLOCK_50 = 0;
  reg  [3:0]  KEY = 4'b1111;
  reg  [17:0] SW = 0;
  wire [17:0] LEDR;
  wire [8:0]  LEDG;
  wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7;
  integer errors = 0, i;
  lab8_top #(.PROG0("memfile.dat"), .PROG1("fib.dat"), .N_SLOW(8), .N_FAST(2)) dut
    (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR), .LEDG(LEDG),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
  always #10 CLOCK_50 = ~CLOCK_50;                          // 50 MHz
  task press(input integer k); begin                        // press and release a key
    KEY[k] = 0; repeat (5) @(posedge CLOCK_50); KEY[k] = 1; repeat (5) @(posedge CLOCK_50);
  end endtask
  task expect(input [8*30-1:0] what, input [31:0] got, input [31:0] exp); begin
    if (got !== exp) begin $display("ERROR %0s = %h, expected %h", what, got, exp); errors = errors + 1; end
    else $display("ok    %0s = %h", what, got);
  end endtask
  initial begin
    $dumpfile("lab8_top.vcd"); $dumpvars(0, tb_lab8_top);
    SW[12] = 0; press(1);                                   // program 0 (memfile), reset
    expect("PC after reset", dut.pc, 32'h0);
    press(0); expect("PC after 1 step", dut.pc, 32'h4);     // single step
    press(0); press(0); expect("PC after 3 steps", dut.pc, 32'hc);
    SW[4:0] = 5'd7; SW[15:13] = 3'd4; #1;
    expect("display R[7] (= 3)", dut.show, 32'h3);
    SW[17] = 1; SW[16] = 1;                                 // run fast until the program ends
    for (i = 0; i < 400 && !LEDG[0]; i = i + 1) @(posedge CLOCK_50);
    expect("PASS LED", LEDG[0], 1);
    SW[17] = 0; SW[15:13] = 3'd5; SW[10:5] = 6'd21; #1;     // memory word 21 = address 84
    expect("display mem[84]", dut.show, 32'h7);
    SW[12] = 1; press(1); SW[17] = 1; SW[16] = 1;           // program 1 (fib), reset, run
    for (i = 0; i < 2000 && !LEDG[7]; i = i + 1) @(posedge CLOCK_50);
    expect("halted LED", LEDG[7], 1);
    SW[15:13] = 3'd4; SW[4:0] = 5'd16; #1;                  // $s0 = F(16) = 987 = 0x3db
    expect("display $s0", dut.show, 32'h3db);
    SW[15:13] = 3'd5; SW[10:5] = 6'd15; #1;                 // mem[60] = F(15) = 610 = 0x262
    expect("display mem[60]", dut.show, 32'h262);
    expect("HEX0 shows 2", HEX0, 7'b0100100);
    $display("lab8_top: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
