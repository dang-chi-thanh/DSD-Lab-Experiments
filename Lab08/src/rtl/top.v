`timescale 1ns/1ps
// top: pipelined RISC-V processor + instruction memory + data memory
module top #(parameter MEMFILE = "riscvtest.txt")
            (input         clk, reset,
             output [31:0] WriteDataM, DataAdrM,
             output        MemWriteM);
  wire [31:0] PCF, InstrF, ReadDataM;
  riscv rv(clk, reset, PCF, InstrF, MemWriteM, DataAdrM, WriteDataM, ReadDataM);
  imem #(MEMFILE) imem(PCF, InstrF);
  dmem dmem(clk, MemWriteM, DataAdrM, WriteDataM, ReadDataM);
endmodule
