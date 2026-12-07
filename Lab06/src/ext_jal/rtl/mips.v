// mips (jal extension): multicycle MIPS processor = controller + datapath
//   only change: memtoreg and regdst are 2 bits wide
module mips (input         clk, reset,
             output [31:0] adr, writedata,
             output        memwrite,
             input  [31:0] readdata);
  wire       zero, pcen, irwrite, regwrite;
  wire       alusrca, iord;
  wire [1:0] memtoreg, regdst;                          // NEW: 2 bits
  wire [1:0] alusrcb, pcsrc;
  wire [2:0] alucontrol;
  wire [5:0] op, funct;
  controller c  (clk, reset, op, funct, zero,
                 pcen, memwrite, irwrite, regwrite,
                 alusrca, iord, memtoreg, regdst,
                 alusrcb, pcsrc, alucontrol);
  datapath   dp (clk, reset, pcen, irwrite, regwrite,
                 alusrca, iord, memtoreg, regdst,
                 alusrcb, pcsrc, alucontrol,
                 op, funct, zero, adr, writedata, readdata);
endmodule
