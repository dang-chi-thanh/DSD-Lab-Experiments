`timescale 1ns/1ps
// Self-checking testbench for Experiment 2 (ALU exhaustive + lab test table on the top level)
module tb_ex2;
  integer err = 0, i, k;

  // ---- exhaustive check of alu4 (op, b, a = 2048 vectors) ----
  reg  [3:0] a, b; reg [2:0] op;
  wire [3:0] y; wire c, v, z, n;
  alu4 dut (.a(a), .b(b), .op(op), .y(y), .c(c), .v(v), .z(z), .n(n));
  reg [3:0] ey; reg ec, ev; reg [4:0] t;
  integer sa, sb, ssum;

  // ---- top level ----
  reg  [17:0] SW; reg [3:0] KEY = 4'hF;
  wire [17:0] LEDR; wire [8:0] LEDG;
  wire [6:0] H0, H1, H2, H3, H4, H5, H6, H7;
  lab2_ex2 top (.CLOCK_50(1'b0), .KEY(KEY), .SW(SW), .LEDR(LEDR), .LEDG(LEDG),
      .HEX0(H0), .HEX1(H1), .HEX2(H2), .HEX3(H3),
      .HEX4(H4), .HEX5(H5), .HEX6(H6), .HEX7(H7));

  reg [6:0] ref7 [0:15];

  // one row of the lab test table
  task row(input [3:0] ta, tb_, input [2:0] top_op, input [3:0] ty, input [3:0] nvcz);
    begin
      SW = 18'h0; SW[3:0] = ta; SW[7:4] = tb_; SW[10:8] = top_op; #1;
      if (H0 !== ref7[ty])      begin err = err + 1; $display("  row A=%h B=%h op=%b : Y wrong", ta, tb_, top_op); end
      if (LEDG[3:0] !== nvcz)   begin err = err + 1; $display("  row A=%h B=%h op=%b : flags %b expected %b", ta, tb_, top_op, LEDG[3:0], nvcz); end
      if (H6 !== ref7[ta] || H4 !== ref7[tb_] || H2 !== ref7[{1'b0, top_op}]) err = err + 1;
      if (H1 !== 7'h7F || H3 !== 7'h7F || H5 !== 7'h7F || H7 !== 7'h7F) err = err + 1;
      if (LEDR !== {7'b0, SW[10:0]}) err = err + 1;
    end
  endtask

  initial begin
    ref7[0]=7'b1000000; ref7[1]=7'b1111001; ref7[2]=7'b0100100; ref7[3]=7'b0110000;
    ref7[4]=7'b0011001; ref7[5]=7'b0010010; ref7[6]=7'b0000010; ref7[7]=7'b1111000;
    ref7[8]=7'b0000000; ref7[9]=7'b0010000; ref7[10]=7'b0001000; ref7[11]=7'b0000011;
    ref7[12]=7'b1000110; ref7[13]=7'b0100001; ref7[14]=7'b0000110; ref7[15]=7'b0001110;

    // exhaustive ALU
    for (i = 0; i < 2048; i = i + 1) begin
      {op, b, a} = i; #1;
      ec = 0; ev = 0; ey = 0;
      sa = (a[3]) ? a - 16 : a;  sb = (b[3]) ? b - 16 : b;
      case (op)
        0: begin t = {1'b0,a} + {1'b0,b}; ey = t[3:0]; ec = t[4];
                 ssum = sa + sb; ev = (ssum > 7) || (ssum < -8); end
        1: begin t = {1'b0,a} + {1'b0,~b} + 1; ey = t[3:0]; ec = (a >= b);
                 ssum = sa - sb; ev = (ssum > 7) || (ssum < -8); end
        2: ey = a & b;
        3: ey = a | b;
        4: ey = a ^ b;
        5: ey = ~a;
        6: begin ey = a << 1; ec = a[3]; end
        7: begin ey = a >> 1; ec = a[0]; end
      endcase
      if (y !== ey || c !== ec || v !== ev || z !== (ey == 0) || n !== ey[3]) begin
        err = err + 1; if (err < 5) $display("  MISMATCH op=%b a=%h b=%h", op, a, b);
      end
    end
    $display("alu4 exhaustive (2048 vectors)         : errors = %0d", err);

    // lab test table: A B op Y {N V C Z}
    row(4'h3, 4'h4, 3'b000, 4'h7, 4'b0000);
    row(4'h7, 4'h1, 3'b000, 4'h8, 4'b1100);
    row(4'h9, 4'h8, 3'b000, 4'h1, 4'b0110);
    row(4'h6, 4'h6, 3'b001, 4'h0, 4'b0011);
    row(4'h3, 4'h5, 3'b001, 4'hE, 4'b1000);
    row(4'h8, 4'h1, 3'b001, 4'h7, 4'b0110);
    row(4'hC, 4'hA, 3'b010, 4'h8, 4'b1000);
    row(4'hC, 4'hA, 3'b011, 4'hE, 4'b1000);
    row(4'hC, 4'hA, 3'b100, 4'h6, 4'b0000);
    row(4'h5, 4'h0, 3'b101, 4'hA, 4'b1000);
    row(4'h9, 4'h0, 3'b110, 4'h2, 4'b0010);
    row(4'h9, 4'h0, 3'b111, 4'h4, 4'b0010);
    $display("top level, 12-row lab test table      : errors = %0d", err);

    if (err == 0) $display("Ex2 : PASS"); else $display("Ex2 : FAIL (%0d errors)", err);
    $finish;
  end
endmodule
