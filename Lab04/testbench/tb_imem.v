// tb_imem: Experiment 4 - instruction memory (automatic checks against the program listing)
`timescale 1ns/1ps
module tb_imem;
  reg  [5:0]  a;
  wire [31:0] rd;
  reg  [31:0] expect_word [0:7];
  integer i, errors = 0;
  imem #(.FILE("lab4_prog.dat")) dut (.a(a), .rd(rd));
  initial begin
    // the first words of lab4_prog.lst - typed in by hand from the listing
    expect_word[0] = 32'h20080020; expect_word[1] = 32'h20090037;   // addi $t0,$zero,32 / addi $t1,$zero,55
    expect_word[2] = 32'h01098024; expect_word[3] = 32'h01098025;   // and / or
    expect_word[4] = 32'hac100004; expect_word[5] = 32'hac080008;   // sw / sw
    expect_word[6] = 32'h01098820; expect_word[7] = 32'h01099022;   // add / sub
    $display(" word  addr  instr");
    for (i = 0; i < 32; i = i + 1) begin
      a = i; #1;
      $display("  %2d    %h  %h", i, i * 4, rd);
      if (i < 8 && rd !== expect_word[i]) begin
        $display("ERROR word %0d = %h, expected %h", i, rd, expect_word[i]); errors = errors + 1;
      end
    end
    a = 31; #1 if (rd !== 32'h0800001f) begin $display("ERROR last word"); errors = errors + 1; end
    a = 40; #1 if (rd !== 32'h0)        begin $display("ERROR unused word not 0"); errors = errors + 1; end
    $display("imem: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
