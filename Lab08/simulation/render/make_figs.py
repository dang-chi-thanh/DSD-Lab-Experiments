import sys
sys.path.insert(0, '/home/claude/lab8')
sys.path.insert(0, '/home/claude/lab8/eda/pk/tools')
from wave import draw
import rvgold

V = '/home/claude/lab8/res/out/'
F = '/home/claude/lab8/fig/'
C = (15, 10, 1)            # cycle k spans 15+10(k-1) .. 25+10(k-1) (reset released at 17 ns)
def tw(c0, c1):            # time window of cycles c0..c1
    return 15 + 10 * (c0 - 1), 25 + 10 * (c1 - 1)
def dis(n):
    return rvgold.disasm(n)

# Ex1
draw(V + "tb_flops.vcd", [("clk", "tb_flops.clk"), ("reset", "tb_flops.reset"), ("en", "tb_flops.en"),
     ("clear", "tb_flops.clear"), ("d[7:0]", "tb_flops.d"), ("flopr q", "tb_flops.qr"), ("flopenr q", "tb_flops.qen"),
     ("floprc q", "tb_flops.qrc"), ("flopenrc q", "tb_flops.qenc")], 0, 64, F + "ex1_tb_flops.png",
     marks=[(25, "stall (en=0)", "#d0021b"), (35, "flush (clear=1)", "#7b1fa2"), (45, "clear > en", "#7b1fa2"),
            (62, "async reset", "#555")])
# Ex3: the ten directed vectors
draw(V + "tb_alu.vcd", [("ALUControl", "tb_alu.f", "bin"), ("a", "tb_alu.a"), ("b", "tb_alu.b"), ("result y", "tb_alu.y"),
     ("zero", "tb_alu.zero")], 0, 10, F + "ex3_tb_alu.png", cycles=(0, 1, 1), cycle_name="vector",
     spans=[(8, 10, "#ff9800")])
# Ex4: register file write at the falling edge
draw(V + "tb_regfile.vcd", [("clk", "tb_regfile.clk"), ("we3", "tb_regfile.we3"), ("a3", "tb_regfile.a3", "dec"),
     ("wd3", "tb_regfile.wd3"), ("a1", "tb_regfile.a1", "dec"), ("rd1", "tb_regfile.rd1")], 320, 350,
     F + "ex4_tb_regfile.png", marks=[(335, "rising edge: write data applied", "#555"),
                                      (340, "falling edge: x9 written", "#d0021b")],
     spans=[(335, 340, "#90caf9"), (340, 345, "#ffcc80")])
draw(V + "tb_mem.vcd", [("clk", "tb_mem.clk"), ("we", "tb_mem.we"), ("a", "tb_mem.a"), ("wd", "tb_mem.wd"),
     ("rd", "tb_mem.rd")], 20, 50, F + "ex4_tb_mem.png",
     marks=[(35, "rising edge: Mem[96] <- 7", "#d0021b"), (45, "rising edge: Mem[100] <- 25", "#d0021b")])
# Ex5
draw(V + "tb_controller.vcd", [("clk", "tb_controller.clk"), ("instrD", "tb_controller.instrD"),
     ("ImmSrcD", "tb_controller.ImmSrcD", "bin"), ("ALUControlE", "tb_controller.ALUControlE", "bin"),
     ("ALUSrcE", "tb_controller.ALUSrcE"), ("ResultSrcE0", "tb_controller.ResultSrcE0"), ("ZeroE", "tb_controller.ZeroE"),
     ("PCSrcE", "tb_controller.PCSrcE"), ("MemWriteM", "tb_controller.MemWriteM"), ("RegWriteM", "tb_controller.RegWriteM"),
     ("RegWriteW", "tb_controller.RegWriteW"), ("ResultSrcW", "tb_controller.ResultSrcW", "bin"),
     ("FlushE", "tb_controller.FlushE")], 15, 125, F + "ex5_tb_controller.png", cycles=C)
# Ex7: step 1
draw(V + "tb_step1.vcd", [("clk", "tb_step1.clk"), ("reset", "tb_step1.reset"), ("PCSrcE", "tb_step1.PCSrcE"),
     ("PCTargetE", "tb_step1.PCTargetE"), ("PCF", "tb_step1.PCF"), ("PCPlus4F", "tb_step1.PCPlus4F"),
     ("InstrF", "tb_step1.InstrF")], *tw(1, 16), F + "ex7_tb_step1.png", cycles=C,
     marks=[(tw(13, 13)[0], "PCSrcE=1, PCTargetE=0x10", "#d0021b"), (tw(14, 14)[0], "PCF = 0x10", "#d0021b")])
# Ex8: step 2, cycles 1-12
draw(V + "tb_step2.vcd", [("clk", "tb_step2.clk"), ("PCF", "tb_step2.PCF"), ("PCD", "tb_step2.PCD"),
     ("InstrD", "tb_step2.InstrD"), ("Rs1D", "tb_step2.Rs1D", "dec"), ("Rs2D", "tb_step2.Rs2D", "dec"),
     ("RdD", "tb_step2.RdD", "dec"), ("RD1D", "tb_step2.RD1D"), ("RD2D", "tb_step2.RD2D")], *tw(1, 12),
     F + "ex8_tb_step2.png", cycles=C)
# Ex9: step 3, cycles 13-22
draw(V + "tb_step3.vcd", [("clk", "tb_step3.clk"), ("InstrD", "tb_step3.InstrD"), ("ImmSrcD", "tb_step3.ImmSrcD", "bin"),
     ("ImmExtD", "tb_step3.ImmExtD"), ("RegWriteD", "tb_step3.RegWriteD"), ("ALUSrcD", "tb_step3.ALUSrcD"),
     ("MemWriteD", "tb_step3.MemWriteD"), ("ResultSrcD", "tb_step3.ResultSrcD", "bin"), ("BranchD", "tb_step3.BranchD"),
     ("JumpD", "tb_step3.JumpD"), ("ALUControlD", "tb_step3.ALUControlD", "bin")], *tw(13, 22),
     F + "ex9_tb_step3.png", cycles=C)
# Ex10: step 4, cycles 3-14 and 17-24
rows10 = [("clk", "tb_step4.clk"), ("PCF", "tb_step4.PCF"), ("PCE", "tb_step4.PCE"), ("SrcAE", "tb_step4.SrcAE"),
          ("SrcBE", "tb_step4.SrcBE"), ("ALUResultE", "tb_step4.ALUResultE"), ("ZeroE", "tb_step4.ZeroE"),
          ("PCSrcE", "tb_step4.PCSrcE"), ("PCTargetE", "tb_step4.PCTargetE")]
draw(V + "tb_step4.vcd", rows10, *tw(3, 14), F + "ex10_tb_step4.png", cycles=C)
draw(V + "tb_step4.vcd", rows10, *tw(17, 26), F + "ex10_tb_step4_b.png", cycles=C,
     marks=[(tw(19, 19)[0], "jal in E: PCSrcE=1", "#d0021b"), (tw(24, 24)[0], "beq x2,x2 taken", "#d0021b")])
# Ex11: step 5, cycles 14-22
draw(V + "tb_step5.vcd", [("clk", "tb_step5.clk"), ("PCE", "tb_step5.PCE"), ("MemWriteM", "tb_step5.MemWriteM"),
     ("ALUResultM", "tb_step5.ALUResultM"), ("WriteDataM", "tb_step5.WriteDataM"), ("ReadDataM", "tb_step5.ReadDataM"),
     ("RegWriteM", "tb_step5.RegWriteM"), ("RdM", "tb_step5.RdM", "dec"), ("ResultSrcM", "tb_step5.ResultSrcM", "bin")],
     *tw(14, 22), F + "ex11_tb_step5.png", cycles=C,
     marks=[(tw(17, 17)[0] + 5, "sw writes Mem[0x84]", "#d0021b"), (tw(18, 18)[0] + 5, "lw reads Mem[0x60]", "#1565c0")])
# Ex13: step 7 forwarding
rows13 = [("clk", "tb_top.clk"), ("PCF", "rv.PCF"), ("InstrD", "dp.InstrD"), ("Rs1E", "rv.Rs1E", "dec"),
          ("Rs2E", "rv.Rs2E", "dec"), ("RdM", "rv.RdM", "dec"), ("RegWriteM", "rv.RegWriteM"), ("RdW", "rv.RdW", "dec"),
          ("RegWriteW", "rv.RegWriteW"), ("ForwardAE", "rv.ForwardAE", "bin"), ("ForwardBE", "rv.ForwardBE", "bin"),
          ("SrcAE", "dp.SrcAE"), ("SrcBE", "dp.SrcBE"), ("ALUResultE", "dp.ALUResultE")]
draw(V + "wave_step7_fwd.vcd", rows13, *tw(1, 13), F + "ex13_step7_fwd.png", cycles=C,
     spans=[(tw(5, 5)[0], tw(10, 10)[1], "#fff59d")])
draw(V + "wave_step7_t1.vcd", rows13, *tw(1, 18), F + "ex13_step7_t1.png", cycles=C)
# Ex14: step 8 stall (t2_lwstall)
rows14 = [("clk", "tb_top.clk"), ("PCF", "rv.PCF"), ("InstrD", "dp.InstrD"), ("Rs1D", "rv.Rs1D", "dec"),
          ("Rs2D", "rv.Rs2D", "dec"), ("RdE", "rv.RdE", "dec"), ("ResultSrcE0", "rv.ResultSrcE0"),
          ("StallF", "rv.StallF"), ("StallD", "rv.StallD"), ("FlushE", "rv.FlushE"), ("ForwardAE", "rv.ForwardAE", "bin"),
          ("ForwardBE", "rv.ForwardBE", "bin"), ("ResultW", "dp.ResultW")]
draw(V + "wave_step8_t2.vcd", rows14, *tw(1, 16), F + "ex14_step8_t2_a.png", cycles=C)
draw(V + "wave_step8_t2.vcd", rows14, *tw(16, 31), F + "ex14_step8_t2_b.png", cycles=C)
# Ex15: complete processor on riscvtest
rows15 = [("clk", "tb_top.clk"), ("PCF", "rv.PCF"), ("InstrD", "dp.InstrD"), ("PCE", "dp.PCE"), ("PCSrcE", "rv.PCSrcE"),
          ("PCTargetE", "dp.PCTargetE"), ("StallF", "rv.StallF"), ("StallD", "rv.StallD"), ("FlushD", "rv.FlushD"),
          ("FlushE", "rv.FlushE"), ("ForwardAE", "rv.ForwardAE", "bin"), ("ForwardBE", "rv.ForwardBE", "bin"),
          ("SrcAE", "dp.SrcAE"), ("SrcBE", "dp.SrcBE"), ("ResultW", "dp.ResultW")]
draw(V + "wave_top_riscvtest.vcd", rows15, *tw(9, 14), F + "ex15_top_branch.png", cycles=C,
     marks=[(tw(11, 11)[0] + 5, "beq x4,x0 taken", "#d0021b")])
draw(V + "wave_top_riscvtest.vcd", rows15, *tw(16, 23), F + "ex15_top_stall_jal.png", cycles=C,
     marks=[(tw(18, 18)[0] + 5, "load-use stall", "#d0021b"), (tw(20, 20)[0] + 5, "FAE=01 from W", "#1565c0"),
            (tw(21, 21)[0] + 5, "jal flush", "#7b1fa2")])
rows15b = [("clk", "tb_top.clk"), ("PCF", "rv.PCF"), ("InstrD", "dp.InstrD"), ("PCSrcE", "rv.PCSrcE"),
           ("StallD", "rv.StallD"), ("FlushD", "rv.FlushD"), ("FlushE", "rv.FlushE"), ("ForwardAE", "rv.ForwardAE", "bin"),
           ("ForwardBE", "rv.ForwardBE", "bin"), ("RegWriteW", "rv.RegWriteW"), ("RdW", "rv.RdW", "dec"),
           ("ResultW", "dp.ResultW"), ("MemWriteM", "tb_top.MemWriteM"), ("DataAdrM", "tb_top.DataAdrM"),
           ("WriteDataM", "tb_top.WriteDataM")]
draw(V + "wave_top_riscvtest.vcd", rows15b, *tw(1, 14), F + "ex15_top_1_14.png", cycles=C)
draw(V + "wave_top_riscvtest.vcd", rows15b, *tw(14, 28), F + "ex15_top_14_28.png", cycles=C,
     marks=[(tw(26, 26)[0] + 5, "M[100] <- 25", "#d0021b")])
print("figures done")
