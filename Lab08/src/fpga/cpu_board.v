`timescale 1ns/1ps
// cpu_board: board-independent part of Lab Exercise 17 - the pipelined RISC-V on an FPGA kit
//   clocking : run = 0 -> one CPU clock cycle per press of the STEP button
//              run = 1 -> slow automatic clock (board clock / 2^(DIV+1))
//   display  : sel chooses the 32-bit value shown on the seven-segment digits
//              000 PCF        001 InstrD     010 ALUResultM (= DataAdrM)   011 register x[addr]
//              100 Mem[addr*4] 101 cycles   110 ResultW                    111 WriteDataM
//   hazard   : hz = {ForwardAE[1:0], ForwardBE[1:0], FlushE, FlushD, StallD}  (StallF = StallD)
//   done     : set when the program stores 25 to address 100 (riscvtest)
module cpu_board #(parameter DIV = 24, parameter DB = 20, parameter MEMFILE = "riscvtest64.txt")
                  (input         clk,             // board clock
                   input         btn_reset, btn_step,
                   input         run,
                   input  [2:0]  sel,
                   input  [4:0]  addr,
                   output reg [31:0] value,       // value to display
                   output [6:0]  hz,              // hazard signals
                   output        memwrite_led, done_led, cpu_clk_led);
  wire        reset, step, cpu_clk;
  reg  [DIV:0] div = 0;
  wire [31:0] PCF, InstrF, ReadDataM, ALUResultM, WriteDataM, regval, memval, InstrD, ResultW;
  wire        MemWriteM, StallD, FlushD, FlushE;
  wire [1:0]  ForwardAE, ForwardBE;
  reg  [31:0] cycles = 0;
  reg         done = 0;

  debounce #(DB) dbr (clk, btn_reset, reset);
  debounce #(DB) dbs (clk, btn_step, step);
  always @(posedge clk) div <= div + 1'b1;
  assign cpu_clk = run ? div[DIV] : step;        // a generated clock (see the manual)

  riscv_dbg cpu (cpu_clk, reset, PCF, InstrF, MemWriteM, ALUResultM, WriteDataM, ReadDataM,
                 addr, regval, InstrD, ResultW, ForwardAE, ForwardBE, StallD, FlushD, FlushE);
  imem_rom #(MEMFILE) imem (PCF, InstrF);
  dmem_dbg dmem (cpu_clk, MemWriteM, ALUResultM, WriteDataM, ReadDataM, {1'b0, addr}, memval);

  always @(posedge cpu_clk or posedge reset)
    if (reset) begin cycles <= 0; done <= 0; end
    else begin
      cycles <= cycles + 1;
      if (MemWriteM && ALUResultM == 100 && WriteDataM == 25) done <= 1;
    end

  always @(*)
    case (sel)
      3'b000: value = PCF;
      3'b001: value = InstrD;
      3'b010: value = ALUResultM;
      3'b011: value = regval;
      3'b100: value = memval;
      3'b101: value = cycles;
      3'b110: value = ResultW;
      default: value = WriteDataM;
    endcase

  assign hz           = {ForwardAE, ForwardBE, FlushE, FlushD, StallD};
  assign memwrite_led = MemWriteM;
  assign done_led     = done;
  assign cpu_clk_led  = cpu_clk;
endmodule
