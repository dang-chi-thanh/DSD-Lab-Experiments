`timescale 1ns/1ps
// tb_decoders: unit test of the main decoder and the ALU decoder (Lab Exercise 5)
//   one line per instruction = one row of the control truth table
module tb_decoders;
  reg  [6:0] op;
  reg  [2:0] funct3;
  reg        funct7b5;
  wire [1:0] ResultSrc, ImmSrc, ALUOp;
  wire       MemWrite, Branch, ALUSrc, RegWrite, Jump;
  wire [2:0] ALUControl;
  integer    errors = 0;

  maindec md(op, ResultSrc, MemWrite, Branch, ALUSrc, RegWrite, Jump, ImmSrc, ALUOp);
  aludec  ad(op[5], funct3, funct7b5, ALUOp, ALUControl);

  // exp = {RegWrite, ImmSrc[1:0], ALUSrc, MemWrite, ResultSrc[1:0], Branch, Jump, ALUControl[2:0]}
  task t(input [6:0] o, input [2:0] f3, input f7, input [11:0] exp, input [8*6-1:0] name);
    begin
      op = o; funct3 = f3; funct7b5 = f7; #1;
      if ({RegWrite, ImmSrc, ALUSrc, MemWrite, ResultSrc, Branch, Jump, ALUControl} === exp)
        $display("ok   %s RegW=%b ImmSrc=%b ALUSrc=%b MemW=%b ResSrc=%b Br=%b J=%b ALUOp=%b ALUCtl=%b",
                 name, RegWrite, ImmSrc, ALUSrc, MemWrite, ResultSrc, Branch, Jump, ALUOp, ALUControl);
      else begin
        $display("FAIL %s got %b expected %b", name,
                 {RegWrite, ImmSrc, ALUSrc, MemWrite, ResultSrc, Branch, Jump, ALUControl}, exp);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    //           op         f3     f7   RW Imm AS MW RS Br J ALUC
    t(7'b0000011,3'b010,1'b0,12'b1_00_1_0_01_0_0_000,"lw    ");
    t(7'b0100011,3'b010,1'b0,12'b0_01_1_1_00_0_0_000,"sw    ");
    t(7'b0110011,3'b000,1'b0,12'b1_00_0_0_00_0_0_000,"add   ");
    t(7'b0110011,3'b000,1'b1,12'b1_00_0_0_00_0_0_001,"sub   ");
    t(7'b0110011,3'b111,1'b0,12'b1_00_0_0_00_0_0_010,"and   ");
    t(7'b0110011,3'b110,1'b0,12'b1_00_0_0_00_0_0_011,"or    ");
    t(7'b0110011,3'b010,1'b0,12'b1_00_0_0_00_0_0_101,"slt   ");
    t(7'b1100011,3'b000,1'b0,12'b0_10_0_0_00_1_0_001,"beq   ");
    t(7'b0010011,3'b000,1'b0,12'b1_00_1_0_00_0_0_000,"addi  ");
    t(7'b0010011,3'b000,1'b1,12'b1_00_1_0_00_0_0_000,"addi* ");   // imm[10]=1: still add (opb5=0)
    t(7'b0010011,3'b111,1'b0,12'b1_00_1_0_00_0_0_010,"andi  ");
    t(7'b0010011,3'b110,1'b0,12'b1_00_1_0_00_0_0_011,"ori   ");
    t(7'b0010011,3'b010,1'b0,12'b1_00_1_0_00_0_0_101,"slti  ");
    t(7'b1101111,3'b000,1'b0,12'b1_11_0_0_10_0_1_000,"jal   ");
    t(7'b0000000,3'b000,1'b0,12'b0_00_0_0_00_0_0_000,"bubble");
    if (errors == 0) $display("PASS tb_decoders"); else $display("FAIL tb_decoders: %0d errors", errors);
    $finish;
  end
endmodule
