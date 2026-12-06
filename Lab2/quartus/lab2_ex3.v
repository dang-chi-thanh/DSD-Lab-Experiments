// ============================================================================
//  DSD Lab 2 - Experiment 3 : Latch versus flip-flop, asynchronous versus
//  synchronous reset, register with load enable
//  KEY[0] is used as a MANUAL clock in this experiment only (one press = one
//  rising edge) so that every clock edge can be seen by eye.
//  (uses hex7seg from lab2_ex1.v - keep that file in the project)
// ============================================================================

// gated D latch: transparent while g = 1  (an inferred latch - on purpose!)
module d_latch (input g, input d, output reg q);
  always @(*)
    if (g) q = d;            // no else: q keeps its value while g = 0  -> latch
endmodule

// D flip-flop with ASYNCHRONOUS active-low reset
module dff_async (input clk, input rst_n, input d, output reg q);
  always @(posedge clk or negedge rst_n)
    if (!rst_n) q <= 1'b0;   // reset is tested first and acts immediately
    else        q <= d;
endmodule

// D flip-flop with SYNCHRONOUS active-low reset
module dff_sync (input clk, input rst_n, input d, output reg q);
  always @(posedge clk)      // only the clock is in the sensitivity list
    if (!rst_n) q <= 1'b0;   // reset acts only at the next clock edge
    else        q <= d;
endmodule

// N-bit register with synchronous load enable and asynchronous reset
module reg_en #(parameter N = 8)
  (input clk, input rst_n, input en, input [N-1:0] d, output reg [N-1:0] q);
  always @(posedge clk or negedge rst_n)
    if (!rst_n)  q <= {N{1'b0}};   // async reset to 0
    else if (en) q <= d;           // load only when en = 1, otherwise hold
endmodule

// ---------------------------------------------------------------------------
// Top level
//   SW[0] = d (1-bit elements)   SW[1] = g (latch gate)   SW[2] = en (register)
//   SW[17:10] = register data    KEY[0] = clock (press)   KEY[1] = rst_n
//   LEDR[0] latch q   LEDR[1] dff_async q   LEDR[2] dff_sync q
//   LEDR[17:10] register q, also on HEX1-HEX0      LEDG[8] = clock
// ---------------------------------------------------------------------------
module lab2_ex3 (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
                 output [17:0] LEDR, output [8:0] LEDG,
                 output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk   = ~KEY[0];          // pressed -> 1 : rising edge on press
  wire rst_n =  KEY[1];          // pressed -> 0 : reset active
  wire q_lat, q_async, q_sync;
  wire [7:0] q_reg;

  d_latch    u_lat   (.g(SW[1]), .d(SW[0]), .q(q_lat));
  dff_async  u_async (.clk(clk), .rst_n(rst_n), .d(SW[0]), .q(q_async));
  dff_sync   u_sync  (.clk(clk), .rst_n(rst_n), .d(SW[0]), .q(q_sync));
  reg_en #(8) u_reg  (.clk(clk), .rst_n(rst_n), .en(SW[2]), .d(SW[17:10]), .q(q_reg));

  assign LEDR = {q_reg, 7'b0, q_sync, q_async, q_lat};
  assign LEDG = {clk, 7'b0, ~rst_n};
  hex7seg h0 (.hex(q_reg[3:0]), .seg(HEX0));
  hex7seg h1 (.hex(q_reg[7:4]), .seg(HEX1));
  assign HEX2 = 7'h7F, HEX3 = 7'h7F, HEX4 = 7'h7F, HEX5 = 7'h7F, HEX6 = 7'h7F, HEX7 = 7'h7F;
endmodule
