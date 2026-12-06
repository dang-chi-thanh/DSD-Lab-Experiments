// tb_controller_x: Experiment 6 - controller with bne and ori (x = don't care)
//   checked: {regwrite, regdst, alusrc, memwrite, memtoreg, jump, zeroext, pcsrc, alucontrol[2:0]}
`timescale 1ns/1ps
module tb_controller_x;
  reg  [5:0] op, funct;
  reg        zero;
  wire       memtoreg, memwrite, pcsrc, alusrc, regdst, regwrite, jump, zeroext, branch;
  wire [2:0] alucontrol;
  reg  [10:0] got;
  integer errors = 0, k, n = 0;
  controller dut (.op(op), .funct(funct), .zero(zero), .memtoreg(memtoreg), .memwrite(memwrite),
                  .pcsrc(pcsrc), .alusrc(alusrc), .regdst(regdst), .regwrite(regwrite),
                  .jump(jump), .zeroext(zeroext), .alucontrol(alucontrol), .branch(branch));
  task t(input [8*5-1:0] name, input [5:0] o, input [5:0] f, input z, input [10:0] e);
    reg bad;
    begin
      op = o; funct = f; zero = z; #1; n = n + 1;
      got = {regwrite, regdst, alusrc, memwrite, memtoreg, jump, zeroext, pcsrc, alucontrol};
      bad = 0;
      for (k = 0; k < 11; k = k + 1)
        if (e[k] !== 1'bx && got[k] !== e[k]) bad = 1;
      $display("%-5s zero=%b -> RegW=%b RegDst=%b ALUSrc=%b MemW=%b MemtoReg=%b Jump=%b ZeroExt=%b PCSrc=%b ALUCtl=%b  %s",
               name, z, regwrite, regdst, alusrc, memwrite, memtoreg, jump, zeroext, pcsrc, alucontrol,
               bad ? "<-- ERROR" : "ok");
      if (bad) errors = errors + 1;
    end
  endtask
  initial begin
    //        name     op         funct      zero   RW RD AS MW MR J  ZE PS ALU
    t("add",  6'b000000, 6'b100000, 0, 11'b1_1_0_0_0_0_x_0_010);
    t("slt",  6'b000000, 6'b101010, 0, 11'b1_1_0_0_0_0_x_0_111);
    t("addi", 6'b001000, 6'bxxxxxx, 0, 11'b1_0_1_0_0_0_0_0_010);
    t("lw",   6'b100011, 6'bxxxxxx, 0, 11'b1_0_1_0_1_0_0_0_010);
    t("sw",   6'b101011, 6'bxxxxxx, 0, 11'b0_x_1_1_x_0_0_0_010);
    t("beq",  6'b000100, 6'bxxxxxx, 0, 11'b0_x_0_0_x_0_0_0_110);
    t("beq",  6'b000100, 6'bxxxxxx, 1, 11'b0_x_0_0_x_0_0_1_110);
    t("bne",  6'b000101, 6'bxxxxxx, 0, 11'b0_x_0_0_x_0_0_1_110);   // NOT equal -> taken
    t("bne",  6'b000101, 6'bxxxxxx, 1, 11'b0_x_0_0_x_0_0_0_110);   // equal -> not taken
    t("ori",  6'b001101, 6'bxxxxxx, 0, 11'b1_0_1_0_0_0_1_0_001);
    t("j",    6'b000010, 6'bxxxxxx, 0, 11'b0_x_x_0_x_1_x_0_xxx);
    $display("controller (Exp. 6): %0d rows, %0d errors -> %s", n, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
