// ============================================================================
//  DSD Lab 3 - Experiment 4 : ROM - scrolling message on the 8 HEX displays
//  The ROM stores 7-segment patterns (one character per word).  A 56-bit
//  shift register holds the eight displayed characters; on every tick it
//  shifts left by one character and the next ROM word enters at HEX0.
//  Dang Chi Thanh - EEEEIU23023 - board: Terasic DE2 (Cyclone II EP2C35F672C6)
// ============================================================================

// ---------------------------------------------------------------------------
// msg_rom : 32 x 7 ROM with SYNCHRONOUS read (q valid one clock after addr)
//           -> Quartus can map it to an embedded memory block (M4K on the
//              Cyclone II of the DE2) or to logic elements if it is tiny
//   7-segment codes, active low, gfedcba
// ---------------------------------------------------------------------------
module msg_rom (input clk, input [4:0] addr, output reg [6:0] q);
  localparam BL = 7'b1111111,  DASH = 7'b0111111,
             cH = 7'b0001001,  cE = 7'b0000110,  cL = 7'b1000111,  cO = 7'b1000000,
             cd = 7'b0100001,  cS = 7'b0010010,  cA = 7'b0001000,  cb = 7'b0000011,
             c3 = 7'b0110000,  cP = 7'b0001100,
             cI = 7'b1111001,  cU = 7'b1000001,  c0 = 7'b1000000,  c2 = 7'b0100100;
  always @(posedge clk)
    case (addr)                          // message: "HELLO dSd LAb3 - EIU23023   "
      5'd0:  q <= cH;    5'd1:  q <= cE;    5'd2:  q <= cL;    5'd3:  q <= cL;
      5'd4:  q <= cO;    5'd5:  q <= BL;    5'd6:  q <= cd;    5'd7:  q <= cS;
      5'd8:  q <= cd;    5'd9:  q <= BL;    5'd10: q <= cL;    5'd11: q <= cA;
      5'd12: q <= cb;    5'd13: q <= c3;    5'd14: q <= BL;    5'd15: q <= DASH;
      5'd16: q <= BL;
      // student ID EEEEIU23023 -> last 8 characters "EIU23023"
      5'd17: q <= cE;    5'd18: q <= cI;    5'd19: q <= cU;    5'd20: q <= c2;
      5'd21: q <= c3;    5'd22: q <= c0;    5'd23: q <= c2;    5'd24: q <= c3;
      5'd25: q <= BL;    5'd26: q <= BL;    5'd27: q <= BL;
      default: q <= BL;
    endcase
endmodule

// ---------------------------------------------------------------------------
// scroller : address counter + 8-character shift register
// ---------------------------------------------------------------------------
module scroller #(parameter [4:0] LEN = 5'd28)
  (input clk, input rst_n, input step, output [55:0] disp, output [4:0] addr_o);
  reg  [4:0]  addr;
  reg  [55:0] sh;
  wire [6:0]  ch;
  msg_rom rom (.clk(clk), .addr(addr), .q(ch));

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      addr <= 5'd0;
      sh   <= {56{1'b1}};                     // all eight characters blank
    end else if (step) begin
      sh   <= {sh[48:0], ch};                 // shift left, new character at HEX0
      addr <= (addr == LEN - 5'd1) ? 5'd0 : addr + 5'd1;
    end

  assign disp   = sh;
  assign addr_o = addr;
endmodule

// ---------------------------------------------------------------------------
// Top level
//   SW[1:0] speed (1, 2, 4, 8 characters/s)   SW[2] = pause   KEY[3] = reset
//   HEX7..HEX0 = scrolling text        LEDR[4:0] = ROM address
// ---------------------------------------------------------------------------
module lab3_ex4 #(parameter integer CLK_HZ = 50_000_000)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3];
  wire t1, t2, t4, t8, tick;
  wire [55:0] d;
  wire [4:0]  a;
  tick_gen #(.N(CLK_HZ))     g1 (.clk(clk), .rst_n(rst_n), .tick(t1));
  tick_gen #(.N(CLK_HZ / 2)) g2 (.clk(clk), .rst_n(rst_n), .tick(t2));
  tick_gen #(.N(CLK_HZ / 4)) g4 (.clk(clk), .rst_n(rst_n), .tick(t4));
  tick_gen #(.N(CLK_HZ / 8)) g8 (.clk(clk), .rst_n(rst_n), .tick(t8));
  assign tick = (SW[1:0] == 2'd0) ? t1 : (SW[1:0] == 2'd1) ? t2 : (SW[1:0] == 2'd2) ? t4 : t8;

  scroller #(.LEN(5'd28)) u_sc (.clk(clk), .rst_n(rst_n), .step(tick & ~SW[2]),
                               .disp(d), .addr_o(a));

  assign {HEX7, HEX6, HEX5, HEX4, HEX3, HEX2, HEX1, HEX0} = d;
  assign LEDR = {13'b0, a};
  assign LEDG = {8'b0, SW[2]};
endmodule
