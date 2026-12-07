// tb_cpu_board_jal: Lab Exercise 12 - simulate the FPGA wrapper with the jal CPU
//   program prog/jal (jal_test.asm); small DIV / DB so that the simulation is short
//   STEP mode: addi (4 presses) + jal (3 presses) -> PC = 0x0c, R[31] = 0x08
//   RUN mode : until done (sw 7 -> address 84), then check registers, memory, cycles
module tb_cpu_board_jal;
  reg        clk = 0, btn_reset = 1, btn_step = 0, run = 0;
  reg  [2:0] sel = 0;
  reg  [4:0] addr = 0;
  wire [31:0] value;
  wire [3:0]  state;
  wire        mw, done, cclk;
  integer     errors = 0, i;
  cpu_board #(.DIV(2), .DB(2), .MEMFILE("../ext_jal/prog/jal/memfile.dat"))
            dut (clk, btn_reset, btn_step, run, sel, addr, value, state, mw, done, cclk);
  always #5 clk = ~clk;                               // board clock
  task press; begin btn_step = 1; #100; btn_step = 0; #100; end endtask
  task show(input [2:0] s, input [4:0] a, input [31:0] exp, input [8*12-1:0] what);
    begin
      sel = s; addr = a; #1;
      if (value !== exp) begin $display("ERROR %s = %h, expected %h", what, value, exp); errors = errors + 1; end
      else $display("ok  %-12s = %h", what, value);
    end
  endtask
  initial begin
    $dumpfile("cpu_board_jal.vcd"); $dumpvars(0, tb_cpu_board_jal);
    #200 btn_reset = 0; #200;
    $display("STEP mode:");
    for (i = 0; i < 7; i = i + 1) begin                 // addi: S0 S1 S9 S10, jal: S0 S1 S12
      press; sel = 0; #1 $display("  press %0d: state S%0d  PC=%h", i + 1, state, value);
    end
    show(0, 0, 32'h0000000c, "PC");                     // jal jumped to body
    show(3, 31, 32'h00000008, "R[31]");                 // return address = 0x04 + 4
    show(5, 0, 32'd7, "cycles");
    $display("RUN mode:");
    run = 1;
    wait (done); #50;
    show(3, 31, 32'h00000028, "R[31]");                 // second jal at 0x24
    show(3, 7, 32'd7, "R[7]");
    show(3, 2, 32'd2, "R[2]");
    show(4, 20, 32'h00000008, "Mem[80]");
    show(4, 21, 32'd7, "Mem[84]");
    show(5, 0, 32'd50, "cycles");
    $display("cpu_board_jal: done LED = %b, %0d errors -> %s", done, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
