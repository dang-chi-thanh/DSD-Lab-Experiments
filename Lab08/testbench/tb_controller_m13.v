`timescale 1ns/1ps
// tb_controller: the pipelined control unit (Lab Exercise 5)
//   one instruction enters Decode per cycle; its control signals must appear
//   one cycle later in Execute, two cycles later in Memory and three cycles later in Writeback
module tb_controller;
  reg        clk = 0, reset, FlushE, ZeroE;
  reg  [31:0] instrD;
  wire [1:0] ImmSrcD, ResultSrcW;
  wire       PCSrcE, ALUSrcE, ResultSrcE0, MemWriteM, RegWriteM, RegWriteW;
  wire [2:0] ALUControlE;
  integer    cycle = 0, errors = 0;
  reg [11:0] expv [1:8];   // expected {ALUControlE, ALUSrcE, ResultSrcE0, PCSrcE, MemWriteM, RegWriteM, RegWriteW, ResultSrcW}
  reg [31:0] prog [0:4];
  reg [8*16-1:0] name [0:4];
  reg [8*5-1:0]  nD, nE, nM, nW;                // mnemonic of the instruction in each stage
  reg [8*5-1:0]  mn [0:4];

  controller c(clk, reset, instrD[6:0], instrD[14:12], instrD[30], ImmSrcD,
               FlushE, ZeroE, PCSrcE, ALUControlE, ALUSrcE, ResultSrcE0,
               MemWriteM, RegWriteM, RegWriteW, ResultSrcW);
  always #5 clk = ~clk;

  initial begin
    $dumpfile("logs/tb_controller.vcd"); $dumpvars(0, tb_controller);
    prog[0] = 32'h06002103; name[0] = "lw  x2,96(x0)   ";
    prog[1] = 32'h0471AA23; name[1] = "sw  x7,84(x3)   ";
    prog[2] = 32'h402383B3; name[2] = "sub x7,x7,x2    ";
    prog[3] = 32'h00020463; name[3] = "beq x4,x0,+8    ";
    prog[4] = 32'h008001EF; name[4] = "jal x3,+8       ";
    expv[1] = 12'b000_1_0_0_0_0_0_00;
    expv[2] = 12'b000_1_1_0_0_1_0_00;
    expv[3] = 12'b000_1_0_0_0_1_1_00;
    expv[4] = 12'b001_0_0_0_1_0_1_01;
    expv[5] = 12'b001_0_0_1_0_1_0_00;
    expv[6] = 12'b000_0_0_1_0_0_1_00;
    expv[7] = 12'b000_1_0_0_0_1_0_00;
    expv[8] = 12'b000_1_0_0_0_1_1_10;
    mn[0] = "lw   "; mn[1] = "sw   "; mn[2] = "sub  "; mn[3] = "beq  "; mn[4] = "jal  ";
    nD = "nop  "; nE = "bubbl"; nM = "bubbl"; nW = "bubbl";   // reset clears E, M, W
    reset = 1; FlushE = 0; ZeroE = 1; instrD = 32'h00000013; #12 reset = 0;
    $display("cyc | Decode           ImmSrcD | Execute ALUCtl ALUSrc RS0 PCSrc | Memory MemW RegW | Writeback RegW ResSrc");
    repeat (8) begin
      @(negedge clk);
      cycle = cycle + 1;
      nW = nM; nM = nE; nE = nD;                    // the rising edge moved every instruction on
      instrD = (cycle <= 5) ? prog[cycle-1] : 32'h00000013;
      nD = (cycle <= 5) ? mn[cycle-1] : "nop  ";
      #1 $display("%3d | %s %b      | %s    %b     %b     %b    %b   | %s   %b    %b   | %s      %b     %b",
                  cycle, (cycle <= 5) ? name[cycle-1] : "nop             ", ImmSrcD,
                  nE, ALUControlE, ALUSrcE, ResultSrcE0, PCSrcE, nM, MemWriteM, RegWriteM,
                  nW, RegWriteW, ResultSrcW);
      if ({ALUControlE, ALUSrcE, ResultSrcE0, PCSrcE, MemWriteM, RegWriteM, RegWriteW, ResultSrcW} !== expv[cycle]) begin
        errors = errors + 1; $display("FAIL cycle %0d", cycle);
      end
    end
    // flush test: a bubble enters Execute
    @(negedge clk) instrD = 32'h008001EF; FlushE = 1;
    @(negedge clk) FlushE = 0; #1
    $display("FlushE=1 while jal in Decode: in Execute PCSrcE=%b ALUSrcE=%b (bubble)", PCSrcE, ALUSrcE);
    if (PCSrcE !== 0 || ALUControlE !== 0) errors = errors + 1;
    // not-taken beq (ZeroE = 0): PCSrcE must stay 0 (kills mutant M13: PCSrcE = BranchE | JumpE)
    @(negedge clk) instrD = 32'h00020463; ZeroE = 0;
    @(negedge clk) instrD = 32'h00000013; #1
    $display("beq in Execute with ZeroE=0: PCSrcE=%b (must be 0, branch not taken)", PCSrcE);
    if (PCSrcE !== 0) errors = errors + 1;
    if (errors == 0) $display("PASS tb_controller"); else $display("FAIL tb_controller: %0d errors", errors);
    $finish;
  end
endmodule
