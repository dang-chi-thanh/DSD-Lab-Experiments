`timescale 1ns/1ps
// tb_top: self-checking system testbench of the pipelined processor (Lab Exercises 12-16)
//
//   vvp sim/tb_top +dir=sim/riscvtest [+trace] [+vcd]
//
//   loads <dir>/prog.hex into the instruction memory and <dir>/expected.tv (from rvgold.py),
//   then compares every register write (in Writeback) and every store (in Memory),
//   including the clock cycle in which it happens, with the golden model.
//   +trace prints the contents of the pipeline in every cycle; +vcd writes <dir>/wave.vcd
//
//   cycle 1 = the cycle in which the instruction at address 0 is fetched
//
//   The design under test is selected with -DDUT=<module>; default: top (complete processor)
`ifndef DUT
 `define DUT top
`endif
module tb_top;
  reg          clk = 0, reset = 1;
  wire [31:0]  WriteDataM, DataAdrM;
  wire         MemWriteM;
  reg  [1023:0] dir, f;
  reg  [127:0] ev [0:1023];             // expected events: {type, cycle, a, b}, 32 bits each
  integer      nev, i, cycle = 0, errors = 0, trace, nw = 0, ns = 0, iw, is, lastc = 0;
  integer      wi [0:1023], si [0:1023]; // indices of the write events and the store events

  `DUT dut(clk, reset, WriteDataM, DataAdrM, MemWriteM);

  always #5 clk = ~clk;                 // 10 ns period: rising edges at 5, 15, 25 ...

  initial begin
    if (!$value$plusargs("dir=%s", dir)) dir = "sim/riscvtest";
    trace = $test$plusargs("trace");
    for (i = 0; i < 64; i = i + 1) dut.imem.RAM[i] = 32'h00000013;
    $sformat(f, "%0s/prog.hex", dir);     $readmemh(f, dut.imem.RAM);
    for (i = 0; i < 1024; i = i + 1) ev[i] = {128{1'bx}};
    $sformat(f, "%0s/expected.tv", dir);  $readmemh(f, ev);
    nev = 0;
    while (nev < 1024 && ev[nev][127:96] !== 32'bx) begin
      if (ev[nev][127:96] == 1) begin wi[nw] = nev; nw = nw + 1; end
      else                      begin si[ns] = nev; ns = ns + 1; end
      if (ev[nev][95:64] > lastc) lastc = ev[nev][95:64];
      nev = nev + 1;
    end
    iw = 0; is = 0;
    if ($test$plusargs("vcd")) begin
      $sformat(f, "%0s/wave.vcd", dir); $dumpfile(f); $dumpvars(0, tb_top);
    end
    #17 reset = 0; cycle = 1;             // reset released between edges; cycle 1 starts
    if (trace)
      $display("cyc | F:PC | D:PC instr    | E:PC | M:PC | W:PC | FAE FBE StF StD FlD FlE | event");
  end

  always @(posedge clk) if (!reset) cycle <= cycle + 1;

  // events are sampled in the middle of the cycle (falling edge); the register file is written then
  always @(negedge clk) if (!reset) begin
    if (trace) show;
    if (dut.rv.RegWriteW && dut.rv.RdW != 0) begin
      if (iw >= nw || ev[wi[iw]][95:64] != cycle || ev[wi[iw]][63:32] != dut.rv.RdW ||
          ev[wi[iw]][31:0] !== dut.rv.dp.ResultW) begin
        $display("ERROR cycle %0d: got   x%0d <- %h", cycle, dut.rv.RdW, dut.rv.dp.ResultW);
        if (iw < nw) $display("                 expected x%0d <- %h in cycle %0d",
                              ev[wi[iw]][63:32], ev[wi[iw]][31:0], ev[wi[iw]][95:64]);
        errors = errors + 1;
      end
      iw = iw + 1;
    end
    if (MemWriteM) begin
      if (is >= ns || ev[si[is]][95:64] != cycle || ev[si[is]][63:32] !== DataAdrM ||
          ev[si[is]][31:0] !== WriteDataM) begin
        $display("ERROR cycle %0d: got   M[%0d] <- %h", cycle, DataAdrM, WriteDataM);
        if (is < ns) $display("                 expected M[%0d] <- %h in cycle %0d",
                              ev[si[is]][63:32], ev[si[is]][31:0], ev[si[is]][95:64]);
        errors = errors + 1;
      end
      is = is + 1;
    end
    if (errors >= 6) finish;
    if (cycle >= lastc + 3) finish;       // all expected events have had their chance
  end

  task finish;
    begin
      if (errors == 0 && iw == nw && is == ns)
        $display("PASS %0s : %0d events checked, last one in cycle %0d", dir, nev, lastc);
      else
        $display("FAIL %0s : %0d errors, %0d of %0d writes and %0d of %0d stores seen",
                 dir, errors, iw, nw, is, ns);
      $finish;
    end
  endtask

  // one line of the pipeline trace; a stage holding a bubble (cleared register) is shown as ----
  task show;
    reg [32*8-1:0] ln;
    begin
      $write("%3d | %h | ", cycle, dut.rv.dp.PCF[15:0]);
      if (dut.rv.dp.PCPlus4D == 0) $write("---- -------- | "); else $write("%h %h | ", dut.rv.dp.PCD[15:0], dut.rv.dp.InstrD);
      if (dut.rv.dp.PCPlus4E == 0) $write("---- | "); else $write("%h | ", dut.rv.dp.PCE[15:0]);
      if (dut.rv.dp.PCPlus4M == 0) $write("---- | "); else $write("%h | ", dut.rv.dp.PCPlus4M[15:0] - 16'd4);
      if (dut.rv.dp.PCPlus4W == 0) $write("---- | "); else $write("%h | ", dut.rv.dp.PCPlus4W[15:0] - 16'd4);
      $write(" %b  %b   %b   %b   %b   %b  | ", dut.rv.ForwardAE, dut.rv.ForwardBE,
             dut.rv.StallF, dut.rv.StallD, dut.rv.FlushD, dut.rv.FlushE);
      if (dut.rv.RegWriteW && dut.rv.RdW != 0) $write("x%0d<-%0h ", dut.rv.RdW, dut.rv.dp.ResultW);
      if (MemWriteM) $write("M[%0d]<-%0h", DataAdrM, WriteDataM);
      $write("\n");
    end
  endtask
endmodule
