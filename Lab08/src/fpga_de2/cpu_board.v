`timescale 1ns/1ps
// cpu_board (DE2 / Quartus II 9.0 version of fpga/cpu_board.v) - Lab Exercise 17
//   clocking : run = 0 -> one CPU clock cycle per press of the STEP button
//              run = 1 -> slow automatic clock (board clock / 2^(DIV+1))
//   display  : sel chooses the 32-bit value shown on the seven-segment digits
//              000 PCF        001 InstrD     010 ALUResultM (= DataAdrM)   011 register x[addr]
//              100 Mem[addr*4] 101 cycles   110 ResultW                    111 WriteDataM
//   hazard   : hz = {ForwardAE[1:0], ForwardBE[1:0], FlushE, FlushD, StallD}  (StallF = StallD)
//   done     : set when the program stores 25 to address 100 (riscvtest)
//   Only change against fpga/cpu_board.v: the two clock sources (debounced STEP and div[DIV]) are
//   re-sampled on the FALLING edge of the board clock before the clock multiplexer. On the DE2 with
//   Quartus II 9.0 the registers that drive the generated clock otherwise violate hold time (same fix
//   as in Lab 7).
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
  reg         step_n = 1'b0, div_n = 1'b0;

  debounce #(DB) dbr (clk, btn_reset, reset);
  debounce #(DB) dbs (clk, btn_step, step);
  always @(posedge clk) div <= div + 1'b1;
  always @(negedge clk) begin step_n <= step; div_n <= div[DIV]; end
  assign cpu_clk = run ? div_n : step_n;         // a generated clock (see the manual)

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
