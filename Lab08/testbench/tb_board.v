`timescale 1ns/1ps
// tb_board: simulation of the FPGA wrapper cpu_board before programming the kit (Lab Exercise 17)
//   small DIV and DB so that the simulation is short; the STEP button is pressed 27 times
module tb_board;
  reg         clk = 0, btn_reset = 0, btn_step = 0, run = 0;
  reg  [2:0]  sel = 0;
  reg  [4:0]  addr = 0;
  wire [31:0] value;
  wire [6:0]  hz;
  wire        mw, done, cclk;
  integer     k, errors = 0;

  cpu_board #(.DIV(3), .DB(2), .MEMFILE("riscvtest64.txt"))
    dut (clk, btn_reset, btn_step, run, sel, addr, value, hz, mw, done, cclk);
  always #5 clk = ~clk;                          // board clock

  task press(input integer which);               // 0 = reset button, 1 = step button
    begin
      if (which == 0) btn_reset = 1; else btn_step = 1;
      repeat (12) @(posedge clk);                // longer than the debounce time
      if (which == 0) btn_reset = 0; else btn_step = 0;
      repeat (12) @(posedge clk);
    end
  endtask

  task show(input [2:0] s, input [4:0] a, output [31:0] v);
    begin sel = s; addr = a; #1 v = value; end
  endtask

  reg [31:0] pc, ins, cyc, v;
  initial begin
    $dumpfile("logs/tb_board.vcd"); $dumpvars(0, tb_board);
    press(0);
    $display("press | cycles PCF      InstrD   | FAE FBE FlE FlD StD | MemW done");
    for (k = 1; k <= 27; k = k + 1) begin
      show(3'b101, 0, cyc); show(3'b000, 0, pc); show(3'b001, 0, ins);
      $display(" %3d  |  %3d   %h %h |  %b  %b   %b   %b   %b  |  %b    %b",
               k - 1, cyc, pc, ins, hz[6:5], hz[4:3], hz[2], hz[1], hz[0], mw, done);
      press(1);
    end
    show(3'b011, 5'd2, v);  $display("register x2   = %h", v);  if (v !== 32'd25) errors = errors + 1;
    show(3'b011, 5'd9, v);  $display("register x9   = %h", v);  if (v !== 32'd18) errors = errors + 1;
    show(3'b100, 5'd25, v); $display("Mem[100]      = %h", v);  if (v !== 32'd25) errors = errors + 1;
    show(3'b100, 5'd24, v); $display("Mem[96]       = %h", v);  if (v !== 32'd7)  errors = errors + 1;
    show(3'b101, 5'd0, v);  $display("cycle counter = %0d", v);
    if (done !== 1) errors = errors + 1;
    // run mode: the slow clock keeps the processor in its final loop
    run = 1; repeat (200) @(posedge clk); run = 0;
    show(3'b000, 0, v); $display("after run mode: PCF = %h (final loop 0x50..0x58)", v);
    if (errors == 0) $display("PASS tb_board"); else $display("FAIL tb_board: %0d errors", errors);
    $finish;
  end
endmodule
