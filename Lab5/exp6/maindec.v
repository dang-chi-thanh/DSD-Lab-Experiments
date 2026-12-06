`timescale 1ns/1ps
// maindec (Experiment 6): main decoder extended with bne and ori
//   controls = {regwrite, regdst, alusrc, branch, bne, memwrite, memtoreg, jump, zeroext, aluop[1:0]}
//   new signals:  bne     = 1 for bne  -> PCSrc = Branch&Zero | Bne&~Zero
//                 zeroext = 1 for ori  -> the immediate is ZERO-extended (logical instructions)
//                 aluop   = 11 for ori -> the ALU does OR
module maindec (input  [5:0] op,
                output       memtoreg, memwrite, branch, bne, alusrc,
                output       regdst, regwrite, jump, zeroext,
                output [1:0] aluop);
  reg [10:0] controls;
  assign {regwrite, regdst, alusrc, branch, bne, memwrite,
          memtoreg, jump, zeroext, aluop} = controls;
  always @(*)
    case (op)
      6'b000000: controls = 11'b11000000010;  // R-type
      6'b100011: controls = 11'b10100010000;  // lw
      6'b101011: controls = 11'b00100100000;  // sw
      6'b000100: controls = 11'b00010000001;  // beq
      6'b000101: controls = 11'b00001000001;  // bne (NEW: subtract, branch if NOT zero)
      6'b001000: controls = 11'b10100000000;  // addi
      6'b001101: controls = 11'b10100000111;  // ori (NEW: zero-extend, ALU = OR)
      6'b000010: controls = 11'b00000001000;  // j
      default:   controls = 11'bxxxxxxxxxxx;  // illegal opcode
    endcase
endmodule
