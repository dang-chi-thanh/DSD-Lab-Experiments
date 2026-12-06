`timescale 1ns/1ps
// ============================================================================
//  lab8_top: the single-cycle MIPS processor on the DE2-115
//
//  KEY[0]  STEP  - execute ONE instruction per press (when SW[17] = 0)
//  KEY[1]  RESET - PC = 0, instruction counter = 0, PASS LED off (registers and memory keep their values)
//  SW[17]  RUN   - 1: run continuously, SW[16] = 0: 2 instructions/s, SW[16] = 1: 50 instructions/s
//  SW[12]  PROGRAM - 0: PROG0 (memfile.dat), 1: PROG1 (test_ext.dat for Exp. 6, fib.dat for Exp. 5); press RESET after changing it
//  SW[15:13] DISPLAY on HEX7..HEX0 (32 bits, hexadecimal):
//          000 PC                 001 instruction          010 ALU result / data address
//          011 WriteData (R[rt])  100 register R[SW[4:0]]  101 data memory word SW[10:5]
//          110 instructions executed                        111 ReadData (data memory output)
//  LEDR[8:0]  = {PCSrc, Zero, Jump, Branch, MemtoReg, MemWrite, ALUSrc, RegDst, RegWrite}
//  LEDR[11:9] = ALUControl        LEDR[17] = run mode       LEDR[16:12] = SW[4:0] (register number)
//  LEDG[0] PASS (the program wrote 7 to address 84)   LEDG[1] MemWrite   LEDG[2] RegWrite
//  LEDG[7] "halted": the current instruction is a jump to itself (end: j end)
//  LEDG[8] blinks on every executed instruction
//
//  The processor runs on CLOCK_50 with a clock ENABLE (en): no gated or divided clock.
// ============================================================================
module lab8_top #(parameter PROG0  = "memfile.dat",
                  parameter PROG1  = "test_ext.dat",   // Experiment 6 (was "fib.dat" for Experiment 5)
                  parameter N_SLOW = 25_000_000,       // 2 Hz at 50 MHz
                  parameter N_FAST = 1_000_000)        // 50 Hz
  (input         CLOCK_50,
   input  [3:0]  KEY,
   input  [17:0] SW,
   output [17:0] LEDR,
   output [8:0]  LEDG,
   output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);

  wire clk = CLOCK_50;

  // ---- reset: KEY[1], synchronized to the clock (released synchronously) ----
  reg [1:0] rsync;
  always @(posedge clk or negedge KEY[1])
    if (!KEY[1]) rsync <= 2'b11;
    else         rsync <= {rsync[0], 1'b0};
  wire reset = rsync[1];

  // ---- clock enable: one pulse per KEY[0] press, or a tick in run mode ------
  wire step, tick_slow, tick_fast, pressed0;
  key_pulse kp0 (.clk(clk), .rst_n(1'b1), .key_n(KEY[0]), .pulse(step), .pressed(pressed0));
  tick_gen #(.N(N_SLOW)) ts (.clk(clk), .rst_n(~reset), .tick(tick_slow));
  tick_gen #(.N(N_FAST)) tf (.clk(clk), .rst_n(~reset), .tick(tick_fast));
  wire en = ~reset & (SW[17] ? (SW[16] ? tick_fast : tick_slow) : step);

  // ---- the processor and its memories ---------------------------------------
  wire [31:0] pc, instr, instr0, instr1, dataadr, writedata, readdata, regval, memval;
  wire        memwrite;
  wire [8:0]  ctrl;
  wire [2:0]  alucontrol;
  reg         prog;                                   // program select, taken at reset
  always @(posedge clk) if (reset) prog <= SW[12];

  mips cpu (.clk(clk), .reset(reset), .en(en), .pc(pc), .instr(instr), .memwrite(memwrite),
            .aluout(dataadr), .writedata(writedata), .readdata(readdata),
            .dbg_ra(SW[4:0]), .dbg_rd(regval), .dbg_ctrl(ctrl), .dbg_alucontrol(alucontrol));
  imem #(.FILE(PROG0)) im0 (.a(pc[7:2]), .rd(instr0));
  imem #(.FILE(PROG1)) im1 (.a(pc[7:2]), .rd(instr1));
  assign instr = prog ? instr1 : instr0;
  dmem dm  (.clk(clk), .we(memwrite & en), .a(dataadr), .wd(writedata), .rd(readdata),
            .a2(SW[10:5]), .rd2(memval));

  // ---- instruction counter, PASS and halt detection -------------------------
  reg [31:0] count;
  reg        pass, blink;
  always @(posedge clk)
    if (reset) begin count <= 0; pass <= 1'b0; blink <= 1'b0; end
    else if (en) begin
      count <= count + 1;
      blink <= ~blink;
      if (memwrite && dataadr == 32'd84 && writedata == 32'd7) pass <= 1'b1;
    end
  wire halted = (instr[31:26] == 6'b000010) && ({pc[31:28], instr[25:0], 2'b00} == pc);

  // ---- display multiplexer and 8 hex digits ---------------------------------
  reg [31:0] show;
  always @(*)
    case (SW[15:13])
      3'd0:    show = pc;
      3'd1:    show = instr;
      3'd2:    show = dataadr;
      3'd3:    show = writedata;
      3'd4:    show = regval;
      3'd5:    show = memval;
      3'd6:    show = count;
      default: show = readdata;
    endcase
  hex7seg h0 (.hex(show[3:0]),   .seg(HEX0));
  hex7seg h1 (.hex(show[7:4]),   .seg(HEX1));
  hex7seg h2 (.hex(show[11:8]),  .seg(HEX2));
  hex7seg h3 (.hex(show[15:12]), .seg(HEX3));
  hex7seg h4 (.hex(show[19:16]), .seg(HEX4));
  hex7seg h5 (.hex(show[23:20]), .seg(HEX5));
  hex7seg h6 (.hex(show[27:24]), .seg(HEX6));
  hex7seg h7 (.hex(show[31:28]), .seg(HEX7));

  assign LEDR = {SW[17], SW[4:0], alucontrol, ctrl};
  assign LEDG = {blink, halted, 4'b0000, ctrl[0], memwrite, pass};
endmodule