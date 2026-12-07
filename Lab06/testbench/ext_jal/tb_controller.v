// tb_controller: checks the PC-enable logic pcen = pcwrite | (branch & zero)  (Lab Exercise 12: + jal)
//                and alucontrol in the execute states
module tb_controller;
  reg        clk = 0, reset = 1, zero = 0;
  reg  [5:0] op, funct;
  wire       pcen, memwrite, irwrite, regwrite, alusrca, iord;
  wire [1:0] memtoreg, regdst;                        // NEW: 2 bits
  wire [1:0] alusrcb, pcsrc;
  wire [2:0] alucontrol;
  integer errors = 0;
  controller dut (clk, reset, op, funct, zero, pcen, memwrite, irwrite, regwrite,
                  alusrca, iord, memtoreg, regdst, alusrcb, pcsrc, alucontrol);
  always #5 clk = ~clk;
  task check(input e_pcen, input [2:0] e_alu, input [8*16-1:0] what);
    if (pcen !== e_pcen || alucontrol !== e_alu) begin
      $display("ERROR %s: pcen=%b alucontrol=%b (exp %b %b)", what, pcen, alucontrol, e_pcen, e_alu);
      errors = errors + 1;
    end else $display("ok  %-16s pcen=%b alucontrol=%b", what, pcen, alucontrol);
  endtask
  initial begin
    #16 reset = 0;             // after the edge at 15 ns
    op = 6'b000100; funct = 6'b100000;                  // beq
    @(negedge clk) check(1, 3'b010, "fetch: PC+4");
    @(negedge clk) check(0, 3'b010, "decode: BTA");
    zero = 0; @(negedge clk) check(0, 3'b110, "beq not taken");
    zero = 1; #1 check(1, 3'b110, "beq taken");
    op = 6'b000000; funct = 6'b100010; zero = 0;        // R-type sub
    @(negedge clk); @(negedge clk);
    @(negedge clk) check(0, 3'b110, "R-type sub");
    zero = 1; #1 check(0, 3'b110, "sub, zero=1");      // branch = 0 -> no PC write
    op = 6'b000011; zero = 0;                           // NEW: jal (after S7 and the next fetch)
    @(negedge clk); @(negedge clk); @(negedge clk);     // S7, S0, S1
    @(negedge clk) check(1, 3'b010, "jal: PC <- addr");  // S12: PCWrite
    if (regwrite !== 1 || regdst !== 2'b10 || memtoreg !== 2'b10) begin
      $display("ERROR jal: regwrite=%b regdst=%b memtoreg=%b (exp 1 10 10)", regwrite, regdst, memtoreg);
      errors = errors + 1;
    end else $display("ok  %-16s regwrite=%b regdst=%b memtoreg=%b", "jal: R31 <- PC", regwrite, regdst, memtoreg);
    $display("controller: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
