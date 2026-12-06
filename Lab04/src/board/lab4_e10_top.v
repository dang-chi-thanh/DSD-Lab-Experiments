`timescale 1ns/1ps
// lab4_e10_top: Experiment 10 - register file + ALU: executing R-type operations by hand
//   SW17-15 = ALUControl  SW14-10 = rd  SW9-5 = rs  SW4-0 = rt
//   KEY0 = execute R[rd] = R[rs] op R[rt]     KEY2 = load R[rd] = SW9-0 (start values)
//   HEX7-4 = R[rd][15:0]   HEX3-0 = ALU result[15:0] (the value KEY0 would write)   LEDG0 = zero
module lab4_e10_top (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
           output [17:0] LEDR, output [8:0] LEDG,
           output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire        exec, load;
  wire [31:0] srca, srcb, aluout, rdval;
  wire        zero;
  key_pulse kp0 (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[0]), .pulse(exec), .pressed());
  key_pulse kp2 (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[2]), .pulse(load), .pressed());
  rtype_dp dp (.clk(CLOCK_50), .we(exec | load), .load(load),
               .rs(SW[9:5]), .rt(SW[4:0]), .rd(SW[14:10]), .alucontrol(SW[17:15]),
               .imm({22'b0, SW[9:0]}), .srca(srca), .srcb(srcb), .aluout(aluout),
               .rdval(rdval), .zero(zero));
  wire [31:0] show = {rdval[15:0], aluout[15:0]};
  assign LEDR = SW;
  assign LEDG = {8'b0, zero};
  // ---- eight hex displays: HEX7 (left) ... HEX0 (right) show the 32-bit value show
  hex7seg h7 (.hex(show[31:28]), .seg(HEX7));  hex7seg h6 (.hex(show[27:24]), .seg(HEX6));
  hex7seg h5 (.hex(show[23:20]), .seg(HEX5));  hex7seg h4 (.hex(show[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(show[15:12]), .seg(HEX3));  hex7seg h2 (.hex(show[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),   .seg(HEX1));  hex7seg h0 (.hex(show[3:0]),   .seg(HEX0));
endmodule
