// maindec: main decoder (Harris & Harris, Table 7.5) + bne (Lab Exercise 12, Exercise 3)
//   op      instr  RegWrite RegDst ALUSrc Branch MemWrite MemtoReg Jump ALUOp
//   000000  R-type    1       1      0      0      0        0      0    10
//   100011  lw        1       0      1      0      0        1      0    00
//   101011  sw        0       0      1      0      1        0      0    00
//   000100  beq       0       0      0      1      0        0      0    01
//   000101  bne       0       0      0      1      0        0      0    01   (new: same as beq, bne = 1)
//   001000  addi      1       0      1      0      0        0      0    00
//   000010  j         0       0      0      0      0        0      1    00
//   (don't-cares of Table 7.5 are set to 0, so that a bubble decodes to all zeros)
module maindec (input  [5:0] op,
                output       memtoreg, memwrite,
                output       branch, alusrc,
                output       regdst, regwrite,
                output       jump,
                output [1:0] aluop,
                output       bne);           // new: 1 for bne
  reg [8:0] controls;
  assign {regwrite, regdst, alusrc, branch, memwrite,
          memtoreg, jump, aluop} = controls;
  assign bne = (op == 6'b000101);
  always @(*)
    case (op)
      6'b000000: controls = 9'b110000010; // R-type (also an all-zero bubble, see note)
      6'b100011: controls = 9'b101001000; // lw
      6'b101011: controls = 9'b001010000; // sw
      6'b000100: controls = 9'b000100001; // beq
      6'b000101: controls = 9'b000100001; // bne (new)
      6'b001000: controls = 9'b101000000; // addi
      6'b000010: controls = 9'b000000100; // j
      default:   controls = 9'b000000000; // unsupported opcode: no operation
    endcase
endmodule
