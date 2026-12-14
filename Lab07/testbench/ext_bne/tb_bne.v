// tb_bne: Lab Exercise 12, Exercise 3 - unit test of the changed main decoder and controller
`timescale 1ns/1ps
module tb_bne;
  reg  [5:0] op;
  wire       memtoreg, memwrite, branch, alusrc, regdst, regwrite, jump, bne;
  wire [1:0] aluop;
  reg        clk = 0, reset = 1, FlushE = 0, EqualD;
  reg  [5:0] opD, functD = 6'b0;
  wire       PCSrcD, BranchD, JumpD, MemtoRegE, ALUSrcE, RegDstE, RegWriteE, MemtoRegM, MemWriteM, RegWriteM, MemtoRegW, RegWriteW;
  wire [2:0] ALUControlE;
  integer errors = 0, k;
  maindec u(op, memtoreg, memwrite, branch, alusrc, regdst, regwrite, jump, aluop, bne);
  controller c(clk, reset, opD, functD, EqualD, PCSrcD, BranchD, JumpD, FlushE, MemtoRegE, ALUSrcE, RegDstE,
               RegWriteE, ALUControlE, MemtoRegM, MemWriteM, RegWriteM, MemtoRegW, RegWriteW);
  initial begin
    op = 6'b000100; #1;
    $display("beq: controls=%b%b%b%b%b%b%b aluop=%b bne=%b", regwrite, regdst, alusrc, branch, memwrite, memtoreg, jump, aluop, bne);
    if ({regwrite, regdst, alusrc, branch, memwrite, memtoreg, jump, aluop, bne} !== 10'b0001000010) errors = errors + 1;
    op = 6'b000101; #1;
    $display("bne: controls=%b%b%b%b%b%b%b aluop=%b bne=%b", regwrite, regdst, alusrc, branch, memwrite, memtoreg, jump, aluop, bne);
    if ({regwrite, regdst, alusrc, branch, memwrite, memtoreg, jump, aluop, bne} !== 10'b0001000011) errors = errors + 1;
    for (k = 0; k < 4; k = k + 1) begin
      opD = k[1] ? 6'b000101 : 6'b000100; EqualD = k[0]; #1;
      $display("%s  EqualD=%b -> PCSrcD=%b", k[1] ? "bne" : "beq", EqualD, PCSrcD);
      if (PCSrcD !== (k[1] ? ~k[0] : k[0])) errors = errors + 1;
    end
    opD = 6'b000000; EqualD = 1; #1;                       // an R-type never branches
    if (PCSrcD !== 0) errors = errors + 1;
    if (errors == 0) $display("PASS tb_bne"); else $display("FAIL tb_bne: %0d errors", errors);
    $finish;
  end
endmodule
