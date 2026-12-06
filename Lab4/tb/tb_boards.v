// tb_boards: simulation of the board top levels of Experiments 1, 3, 5, 7, 9 and 10
//   the buttons are pressed by tasks; the 1-second tick of Experiments 3 and 5 is shortened
`timescale 1ns/1ps
module tb_boards;
  reg         CLOCK_50 = 0;
  reg  [3:0]  KEY = 4'b1111;
  reg  [17:0] SW = 0;
  wire [17:0] LEDR1, LEDR3, LEDR5, LEDR7, LEDR9, LEDR10;
  wire [8:0]  LEDG1, LEDG3, LEDG5, LEDG7, LEDG9, LEDG10;
  integer errors = 0, i;
  always #10 CLOCK_50 = ~CLOCK_50;
  lab4_e1_top  e1  (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR1),  .LEDG(LEDG1),
                    .HEX0(), .HEX1(), .HEX2(), .HEX3(), .HEX4(), .HEX5(), .HEX6(), .HEX7());
  lab4_e3_top  e3  (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR3),  .LEDG(LEDG3),
                    .HEX0(), .HEX1(), .HEX2(), .HEX3(), .HEX4(), .HEX5(), .HEX6(), .HEX7());
  lab4_e5_top  e5  (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR5),  .LEDG(LEDG5),
                    .HEX0(), .HEX1(), .HEX2(), .HEX3(), .HEX4(), .HEX5(), .HEX6(), .HEX7());
  lab4_e7_top  e7  (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR7),  .LEDG(LEDG7),
                    .HEX0(), .HEX1(), .HEX2(), .HEX3(), .HEX4(), .HEX5(), .HEX6(), .HEX7());
  lab4_e9_top  e9  (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR9),  .LEDG(LEDG9),
                    .HEX0(), .HEX1(), .HEX2(), .HEX3(), .HEX4(), .HEX5(), .HEX6(), .HEX7());
  lab4_e10_top e10 (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR10), .LEDG(LEDG10),
                    .HEX0(), .HEX1(), .HEX2(), .HEX3(), .HEX4(), .HEX5(), .HEX6(), .HEX7());
  defparam e3.tg.N = 4;  defparam e5.tg.N = 4;              // 1 s -> 4 clocks in simulation
  task press(input integer k); begin
    KEY[k] = 0; repeat (5) @(posedge CLOCK_50); KEY[k] = 1; repeat (5) @(posedge CLOCK_50); end
  endtask
  task expect(input [8*28-1:0] what, input [31:0] got, input [31:0] exp); begin
    if (got !== exp) begin $display("ERROR %0s = %h, expected %h", what, got, exp); errors = errors + 1; end
    else $display("ok    %0s = %h", what, got);
  end endtask
  initial begin
    $dumpfile("boards.vcd"); $dumpvars(1, tb_boards);
    press(1);                                                // KEY1 = reset for E1, E3, E5
    SW = 18'h2ABCD; #100; expect("E1 q before KEY0", e1.q, 32'h0);
    press(0);         expect("E1 q after KEY0", e1.q, 32'h2ABCD);
    // (E3 and E5 were in run mode during this test because SW17 = 1; they are reset next)
    SW = 0; press(1);                                         // step mode, reset
    press(0); press(0); press(0);
    expect("E3 pc after 3 steps", e3.pc, 32'hc);
    expect("E5 instr at pc = 0xC", e5.instr, 32'h01098025);  // or $s0, $t0, $t1
    SW[17] = 1; repeat (40) @(posedge CLOCK_50); SW[17] = 0;  // run: 10 ticks
    expect("E5 pc after running", e5.pc, 32'hc + 10 * 4);
    // E7: write R[3] = 0x5A, R[4] = 0x77, read both
    SW = {5'd3, 5'd0, 8'h5A}; press(0);
    SW = {5'd4, 5'd3, 8'h77}; press(0);
    expect("E7 rd1 = R[4]", e7.rd1, 32'h77);
    expect("E7 rd2 = R[3]", e7.rd2, 32'h5A);
    SW = {5'd0, 5'd0, 8'hFF}; press(0);  expect("E7 R[0] stays 0", e7.rd1, 32'h0);
    // E9: write mem word 21 = 0x07 with SW17 = 1; KEY0 with SW17 = 0 must not write
    SW = {1'b1, 3'b0, 6'd21, 8'h07}; press(0);
    SW = {1'b0, 3'b0, 6'd21, 8'h99}; press(0);
    expect("E9 mem word 21", e9.rd, 32'h7);
    // E10: load $t0 = 32, $t1 = 55 (KEY2), then add $s1 = $t0 + $t1 (KEY0)
    SW = {3'b010, 5'd8, 10'd32}; press(2);
    SW = {3'b010, 5'd9, 10'd55}; press(2);
    SW = {3'b010, 5'd17, 5'd8, 5'd9}; #1;
    expect("E10 ALU before KEY0", e10.aluout, 32'd87);
    press(0);
    expect("E10 R[17] after KEY0", e10.rdval, 32'd87);
    SW = {3'b110, 5'd18, 5'd8, 5'd9}; press(0);
    expect("E10 sub = -23", e10.rdval, 32'hFFFFFFE9);
    $display("boards: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
