// tb_maindec: automatic check of the main decoder (x = don't care)
`timescale 1ns/1ps
module tb_maindec;
  reg  [5:0] op;
  wire       memtoreg, memwrite, branch, alusrc, regdst, regwrite, jump;
  wire [1:0] aluop;
  reg  [8:0] got;
  integer errors = 0, k;
  maindec dut (.op(op), .memtoreg(memtoreg), .memwrite(memwrite), .branch(branch), .alusrc(alusrc),
               .regdst(regdst), .regwrite(regwrite), .jump(jump), .aluop(aluop));
  // e = {regwrite, regdst, alusrc, branch, memwrite, memtoreg, jump, aluop}
  task t(input [5:0] o, input [8:0] e);
    reg bad;
    begin
      op = o; #1;
      got = {regwrite, regdst, alusrc, branch, memwrite, memtoreg, jump, aluop};
      bad = 0;
      for (k = 0; k < 9; k = k + 1)          // compare only the defined bits
        if (e[k] !== 1'bx && got[k] !== e[k]) bad = 1;
      $display("op=%b -> %b  expected %b  %s", op, got, e, bad ? "ERROR" : "ok");
      if (bad) errors = errors + 1;
    end
  endtask
  initial begin
    t(6'b000000, 9'b110000010);   // R-type
    t(6'b100011, 9'b101001000);   // lw
    t(6'b101011, 9'b0x101x000);   // sw
    t(6'b000100, 9'b0x010x001);   // beq
    t(6'b001000, 9'b101000000);   // addi
    t(6'b000010, 9'b0xxx0x1xx);   // j
    $display("maindec: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
