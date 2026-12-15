`timescale 1ns/1ps
// tb_alu: unit test of the ALU (Lab Exercise 3)
//   part 1: directed cases with known answers (printed as a truth table)
//   part 2: 2000 random vectors compared with a behavioural reference model
module tb_alu;
  reg  [31:0] a, b;
  reg  [2:0]  f;
  wire [31:0] y;
  wire        zero;
  integer     errors = 0, i, n = 0;

  alu dut(a, b, f, y, zero);

  function [31:0] ref(input [31:0] a, b, input [2:0] f);
    case (f)
      3'b000: ref = a + b;
      3'b001: ref = a - b;
      3'b010: ref = a & b;
      3'b011: ref = a | b;
      3'b101: ref = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
      default: ref = 32'bx;
    endcase
  endfunction

  task t(input [2:0] ff, input [31:0] aa, bb, ey, input ez, input [8*20-1:0] name);
    begin
      f = ff; a = aa; b = bb; #1; n = n + 1;
      if (y === ey && zero === ez)
        $display("ok   %s ALUControl=%b a=%h b=%h  result=%h zero=%b", name, f, a, b, y, zero);
      else begin
        $display("FAIL %s ALUControl=%b a=%h b=%h  result=%h zero=%b expected %h %b",
                 name, f, a, b, y, zero, ey, ez);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("logs/tb_alu.vcd"); $dumpvars(0, tb_alu);
    //  ALUCtl  a             b             result        zero
    t(3'b000, 32'd2,        32'd3,        32'd5,        0, "add 2+3            ");
    t(3'b000, 32'hFFFFFFFF, 32'd1,        32'd0,        1, "add -1+1           ");
    t(3'b001, 32'd5,        32'd5,        32'd0,        1, "sub 5-5 (beq taken)");
    t(3'b001, 32'd3,        32'd5,        32'hFFFFFFFE, 0, "sub 3-5            ");
    t(3'b010, 32'h0000000C, 32'h00000007, 32'h00000004, 0, "and 12&7           ");
    t(3'b011, 32'h00000003, 32'h00000005, 32'h00000007, 0, "or  3|5            ");
    t(3'b101, 32'hFFFFFFF6, 32'd2,        32'd1,        0, "slt -10<2          ");
    t(3'b101, 32'd12,       32'd7,        32'd0,        1, "slt 12<7           ");
    t(3'b101, 32'h7FFFFFFF, 32'h80000000, 32'd0,        1, "slt max<min (ovf)  ");
    t(3'b101, 32'h80000000, 32'h7FFFFFFF, 32'd1,        0, "slt min<max (ovf)  ");
    for (i = 0; i < 2000; i = i + 1) begin
      a = $random; b = $random;
      if (i % 4 == 0) b = a;                       // exercise zero = 1 often
      case (i % 5) 0: f = 3'b000; 1: f = 3'b001; 2: f = 3'b010; 3: f = 3'b011; default: f = 3'b101; endcase
      #1; n = n + 1;
      if (y !== ref(a, b, f) || zero !== (ref(a, b, f) == 0)) begin
        errors = errors + 1;
        if (errors < 10) $display("FAIL f=%b a=%h b=%h y=%h expected %h", f, a, b, y, ref(a, b, f));
      end
    end
    $display("     %0d vectors checked (10 directed + 2000 random)", n);
    if (errors == 0) $display("PASS tb_alu"); else $display("FAIL tb_alu: %0d errors", errors);
    $finish;
  end
endmodule
