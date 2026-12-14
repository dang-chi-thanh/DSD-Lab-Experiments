// regfile_dbg: register file with a third (debug) read port for the FPGA display
module regfile_dbg (input         clk,
                    input         we3,
                    input  [4:0]  ra1, ra2, wa3,
                    input  [31:0] wd3,
                    output [31:0] rd1, rd2,
                    input  [4:0]  ra4,          // debug read address
                    output [31:0] rd4);         // debug read data
  // DE2 / Quartus II 9.0: keep the registers in logic cells. Otherwise Quartus maps the rs/rt read
  // ports to M4K blocks (address register = InstrD, write on the other clock edge) and a register
  // written by Writeback is NOT seen by the instruction in Decode in the same cycle.
  (* ramstyle = "logic" *) reg [31:0] regs [31:0];
  integer i;
  initial for (i = 0; i < 32; i = i + 1) regs[i] = 32'b0;   // FPGA power-up value
  always @(negedge clk)
    if (we3) regs[wa3] <= wd3;
  assign rd1 = (ra1 != 0) ? regs[ra1] : 32'b0;
  assign rd2 = (ra2 != 0) ? regs[ra2] : 32'b0;
  assign rd4 = (ra4 != 0) ? regs[ra4] : 32'b0;
endmodule
