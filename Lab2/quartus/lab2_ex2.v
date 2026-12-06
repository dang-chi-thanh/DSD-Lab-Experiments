// ============================================================================
//  DSD Lab 2 - Experiment 2 : 4-bit ALU with status flags (Z, C, V, N)
//  (uses hex7seg from lab2_ex1.v - keep both files in the project)
// ============================================================================
//  op  | operation        | y            | C (carry flag)          | V (overflow)
//  000 | ADD   a + b      | a + b        | carry out               | signed overflow
//  001 | SUB   a - b      | a + ~b + 1   | 1 = no borrow (a >= b)  | signed overflow
//  010 | AND              | a & b        | 0                       | 0
//  011 | OR               | a | b        | 0                       | 0
//  100 | XOR              | a ^ b        | 0                       | 0
//  101 | NOT a            | ~a           | 0                       | 0
//  110 | SHL a            | a << 1       | bit shifted out (a[3])  | 0
//  111 | SHR a (logical)  | a >> 1       | bit shifted out (a[0])  | 0
//  Z = (y == 0)      N = y[3] (sign of the result)
// ============================================================================
module alu4 (input  [3:0] a, input [3:0] b, input [2:0] op,
             output reg [3:0] y, output reg c, output reg v,
             output z, output n);
  reg [4:0] t;                         // 5-bit result keeps the carry
  always @(*) begin
    t = 5'b0; y = 4'b0; c = 1'b0; v = 1'b0;      // defaults: no latch
    case (op)
      3'b000: begin                    // ADD
        t = {1'b0, a} + {1'b0, b};
        y = t[3:0];
        c = t[4];
        v = (a[3] ~^ b[3]) & (y[3] ^ a[3]);   // same sign in, different sign out
      end
      3'b001: begin                    // SUB  a - b = a + ~b + 1
        t = {1'b0, a} + {1'b0, ~b} + 5'd1;
        y = t[3:0];
        c = t[4];                      // 1 = no borrow (a >= b)
        v = (a[3] ^ b[3]) & (y[3] ^ a[3]);    // different signs in, sign of y differs from a
      end
      3'b010: y = a & b;               // AND
      3'b011: y = a | b;               // OR
      3'b100: y = a ^ b;               // XOR
      3'b101: y = ~a;                  // NOT a
      3'b110: begin                    // SHL a
        y = {a[2:0], 1'b0};
        c = a[3];                      // bit shifted out
      end
      3'b111: begin                    // SHR a (logical)
        y = {1'b0, a[3:1]};
        c = a[0];                      // bit shifted out
      end
      default: ;                       // all 8 codes used above
    endcase
  end

  assign z = (y == 4'b0000);           // zero flag
  assign n = y[3];                     // negative flag (sign bit)
endmodule

// ---------------------------------------------------------------------------
// Top level.  A = SW[3:0], B = SW[7:4], op = SW[10:8]
//   HEX6 = A, HEX4 = B, HEX2 = op, HEX0 = Y        (HEX7, 5, 3, 1 blank)
//   LEDG[3:0] = {N, V, C, Z}   LEDR[10:0] = switches
// ---------------------------------------------------------------------------
module lab2_ex2 (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
                 output [17:0] LEDR, output [8:0] LEDG,
                 output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [3:0] a = SW[3:0];
  wire [3:0] b = SW[7:4];
  wire [3:0] y;
  wire [2:0] op = SW[10:8];
  wire c, v, z, n;

  alu4 u_alu (.a(a), .b(b), .op(op), .y(y), .c(c), .v(v), .z(z), .n(n));

  assign LEDR = {7'b0, SW[10:0]};
  assign LEDG = {5'b0, n, v, c, z};
  hex7seg h0 (.hex(y),           .seg(HEX0));
  hex7seg h2 (.hex({1'b0, op}),  .seg(HEX2));
  hex7seg h4 (.hex(b),           .seg(HEX4));
  hex7seg h6 (.hex(a),           .seg(HEX6));
  assign HEX1 = 7'h7F, HEX3 = 7'h7F, HEX5 = 7'h7F, HEX7 = 7'h7F;
endmodule
