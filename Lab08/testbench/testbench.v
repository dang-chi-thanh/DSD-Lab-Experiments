`timescale 1ns/1ps
// testbench: textbook system test (Verilog version of H&H HDL Example 7.12)
module testbench;
  reg         clk, reset;
  wire [31:0] WriteData, DataAdr;
  wire        MemWrite;
  integer     cycle;
 
  top dut(clk, reset, WriteData, DataAdr, MemWrite);
 
  initial begin
    $dumpfile("logs/riscvtest.vcd"); $dumpvars(0, testbench);
    cycle = 0;
    reset = 1; #22; reset = 0;
  end
  always begin clk = 1; #5; clk = 0; #5; end
  always @(posedge clk) if (!reset) cycle = cycle + 1;
 
  always @(negedge clk)
    if (MemWrite) begin
      if (DataAdr === 100 && WriteData === 25) begin
        $display("Simulation succeeded  (cycle %0d)", cycle);
        $finish;
      end else if (DataAdr !== 96) begin
        $display("Simulation failed: wrote %0d to address %0d", WriteData, DataAdr);
        $finish;
      end
    end
  initial begin #2000; $display("TIMEOUT"); $finish; end
endmodule
