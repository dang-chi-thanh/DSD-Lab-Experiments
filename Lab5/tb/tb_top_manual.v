// tb_top_manual: MANUAL-check testbench for the complete processor
//   prints one line per clock cycle; compare it with the program listing and the expected trace
`timescale 1ns/1ps
module tb_top_manual;
  reg         clk, reset;
  wire [31:0] writedata, dataadr;
  wire        memwrite;
  integer cycle = 0;
  top #(.FILE("memfile.dat")) dut (.clk(clk), .reset(reset), .writedata(writedata),
                                   .dataadr(dataadr), .memwrite(memwrite));
  initial begin reset = 1; #22; reset = 0; end           // reset for the first 22 ns
  always  begin clk = 1; #5; clk = 0; #5; end            // 10 ns clock
  initial begin
    $dumpfile("top.vcd"); $dumpvars(0, tb_top_manual);
    $display("cycle  pc        instr     | regwrite  reg  value     | memwrite  addr  data");
  end
  always @(negedge clk) if (!reset) begin                // signals are stable mid-cycle
    $display("%3d    %h  %h  |    %b     $%-2d  %h  |    %b      %3d   %h",
      cycle, dut.mips.pc, dut.mips.instr,
      dut.mips.dp.regwrite, dut.mips.dp.writereg, dut.mips.dp.result,
      memwrite, dataadr, writedata);
    cycle = cycle + 1;
    if (memwrite && dataadr === 84) begin
      $display("Wrote %0d to address 84 - compare with the expected value 7", writedata);
      $finish;
    end
    if (cycle > 40) begin $display("Timeout"); $finish; end
  end
endmodule
