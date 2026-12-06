// tb_top: AUTOMATIC (self-checking) testbench for the complete processor
//   PROG = name of the program: loads PROG.dat into the instruction memory and compares every
//   cycle with the expected trace PROG_trace.tv made by the golden model (mipsasm.py):
//     pc_instr_regwrite_reg_value_memwrite_addr_data   (hex, one line per executed instruction)
//   at the end it prints the non-zero registers - compare them with PROG_final.txt
//   run:  iverilog -o sim -P tb_top.PROG=\"prog_b_alu\" <rtl files> tb_top.v && vvp sim
`timescale 1ns/1ps
module tb_top;
  parameter PROG = "memfile";
  reg          clk, reset;
  wire [31:0]  writedata, dataadr;
  wire         memwrite;
  reg  [175:0] trace [0:511];
  reg  [175:0] t;
  integer n = 0, errors = 0, i;
  reg  [31:0]  e_pc, e_instr, e_val, e_addr, e_data;
  reg  [4:0]   e_reg;
  reg          e_we, e_mw;

  top #(.FILE({PROG, ".dat"})) dut (.clk(clk), .reset(reset), .writedata(writedata),
                                    .dataadr(dataadr), .memwrite(memwrite));
  initial begin reset = 1; #22; reset = 0; end
  always  begin clk = 1; #5; clk = 0; #5; end

  initial begin
    for (i = 0; i < 512; i = i + 1) trace[i] = 176'bx;
    $readmemh({PROG, "_trace.tv"}, trace);
    $dumpfile({PROG, ".vcd"}); $dumpvars(0, tb_top);
  end

  task report(input [8*24-1:0] what, input [31:0] got, input [31:0] exp);
    begin
      $display("ERROR cycle %0d pc=%h: %0s = %h, expected %h", n, e_pc, what, got, exp);
      errors = errors + 1;
    end
  endtask

  always @(negedge clk) if (!reset) begin
    t = trace[n];
    if (t[0] === 1'bx) begin                              // end of the expected trace
      $display("%s: %0d instructions checked, %0d errors -> %s", PROG, n, errors,
               errors ? "FAIL" : "PASS");
      $display("registers at the end (non-zero):");
      for (i = 1; i < 32; i = i + 1)
        if (^dut.mips.dp.rf.rf[i] !== 1'bx && dut.mips.dp.rf.rf[i] != 0)   // skip unwritten (x) and zero
          $display("  $%0d = %h", i, dut.mips.dp.rf.rf[i]);
      $finish;
    end
    {e_pc, e_instr} = t[175:112];
    e_we = t[108];  e_reg = t[104:100];  e_val = t[99:68];
    e_mw = t[64];   e_addr = t[63:32];   e_data = t[31:0];
    if (dut.mips.pc !== e_pc)       report("pc", dut.mips.pc, e_pc);
    if (dut.mips.instr !== e_instr) report("instr", dut.mips.instr, e_instr);
    if (e_we) begin                                       // a register must be written
      if (dut.mips.dp.regwrite !== 1'b1)        report("regwrite", dut.mips.dp.regwrite, 1);
      if (dut.mips.dp.writereg !== e_reg)       report("write register", dut.mips.dp.writereg, e_reg);
      if (dut.mips.dp.result !== e_val)         report("write value", dut.mips.dp.result, e_val);
    end else if (dut.mips.dp.regwrite !== 1'b0 && dut.mips.dp.writereg !== 5'd0)
      report("regwrite (must be 0)", dut.mips.dp.regwrite, 0);
    if (memwrite !== e_mw)                      report("memwrite", memwrite, e_mw);
    if (e_mw) begin
      if (dataadr !== e_addr)                   report("memory address", dataadr, e_addr);
      if (writedata !== e_data)                 report("memory data", writedata, e_data);
    end
    n = n + 1;
    if (errors > 10) begin $display("too many errors - stopped"); $finish; end
  end
endmodule
