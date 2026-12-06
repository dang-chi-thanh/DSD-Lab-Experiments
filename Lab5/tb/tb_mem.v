// tb_mem: imem = MANUAL check of the program listing, dmem = AUTOMATIC check (incl. debug port)
`timescale 1ns/1ps
module tb_mem;
  reg  [5:0]  ia;
  wire [31:0] instr, rd, rd2;
  reg         clk = 0, we = 0;
  reg  [31:0] a, wd;
  reg  [5:0]  a2;
  integer i, errors = 0;
  imem #(.FILE("memfile.dat")) im (.a(ia), .rd(instr));
  dmem dm (.clk(clk), .we(we), .a(a), .wd(wd), .rd(rd), .a2(a2), .rd2(rd2));
  always #5 clk = ~clk;
  task wr(input [31:0] ad, input [31:0] d);           // write one word
    begin a = ad; wd = d; @(posedge clk); #1; end
  endtask
  task chk(input [31:0] ad, input [31:0] e);          // read and compare (both read ports)
    begin a = ad; a2 = ad[7:2]; #1;
      if (rd !== e || rd2 !== e) begin
        $display("ERROR mem[%0d]=%h / %h exp %h", ad, rd, rd2, e); errors = errors + 1;
      end
    end
  endtask
  initial begin
    for (i = 0; i < 18; i = i + 1) begin              // imem: print, compare with the listing
      ia = i; #1 $display("pc=%h instr=%h", i * 4, instr);
    end
    we = 1; wr(80, 32'h7); wr(84, 32'hCAFEF00D); wr(0, 32'h12345678);
    we = 0; chk(80, 32'h7); chk(84, 32'hCAFEF00D); chk(0, 32'h12345678);
    wr(84, 32'h0); chk(84, 32'hCAFEF00D);             // we = 0: no write
    chk(4, 32'h0);                                    // never written: initialised to 0
    $display("dmem: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
