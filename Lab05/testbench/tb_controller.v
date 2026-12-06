// tb_controller: automatic check of the controller for all 10 instructions (x = don't care)
//   checked: {regwrite, regdst, alusrc, memwrite, memtoreg, jump, pcsrc, alucontrol[2:0]}
//   beq is tested twice: zero = 0 (not taken, pcsrc = 0) and zero = 1 (taken, pcsrc = 1)
`timescale 1ns/1ps
module tb_controller;
  reg  [5:0] op, funct;
  reg        zero;
  wire       memtoreg, memwrite, pcsrc, alusrc, regdst, regwrite, jump, branch;
  wire [2:0] alucontrol;
  reg  [9:0] got;
  integer errors = 0, k, n = 0;
  controller dut (.op(op), .funct(funct), .zero(zero), .memtoreg(memtoreg), .memwrite(memwrite),
                  .pcsrc(pcsrc), .alusrc(alusrc), .regdst(regdst), .regwrite(regwrite),
                  .jump(jump), .alucontrol(alucontrol), .branch(branch));
  task t(input [8*5-1:0] name, input [5:0] o, input [5:0] f, input z, input [9:0] e);
    reg bad;
    begin
      op = o; funct = f; zero = z; #1; n = n + 1;
      got = {regwrite, regdst, alusrc, memwrite, memtoreg, jump, pcsrc, alucontrol};
      bad = 0;
      for (k = 0; k < 10; k = k + 1)
        if (e[k] !== 1'bx && got[k] !== e[k]) bad = 1;
      $display("%-5s zero=%b -> RegW=%b RegDst=%b ALUSrc=%b MemW=%b MemtoReg=%b Jump=%b PCSrc=%b ALUCtl=%b  %s",
               name, z, regwrite, regdst, alusrc, memwrite, memtoreg, jump, pcsrc, alucontrol,
               bad ? "<-- ERROR" : "ok");
      if (bad) errors = errors + 1;
    end
  endtask
  initial begin
    //        name     op         funct      zero  RW RD AS MW MR J  PS ALU
    t("add",  6'b000000, 6'b100000, 0, 10'b1_1_0_0_0_0_0_010);
    t("sub",  6'b000000, 6'b100010, 0, 10'b1_1_0_0_0_0_0_110);
    t("and",  6'b000000, 6'b100100, 0, 10'b1_1_0_0_0_0_0_000);
    t("or",   6'b000000, 6'b100101, 0, 10'b1_1_0_0_0_0_0_001);
    t("slt",  6'b000000, 6'b101010, 0, 10'b1_1_0_0_0_0_0_111);
    t("addi", 6'b001000, 6'bxxxxxx, 0, 10'b1_0_1_0_0_0_0_010);
    t("lw",   6'b100011, 6'bxxxxxx, 0, 10'b1_0_1_0_1_0_0_010);
    t("sw",   6'b101011, 6'bxxxxxx, 0, 10'b0_x_1_1_x_0_0_010);
    t("beq",  6'b000100, 6'bxxxxxx, 0, 10'b0_x_0_0_x_0_0_110);   // not taken
    t("beq",  6'b000100, 6'bxxxxxx, 1, 10'b0_x_0_0_x_0_1_110);   // taken
    t("j",    6'b000010, 6'bxxxxxx, 0, 10'b0_x_x_0_x_1_0_xxx);
    $display("controller: %0d rows, %0d errors -> %s", n, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
