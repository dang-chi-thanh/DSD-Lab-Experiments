#!/usr/bin/env python3
"""mutate.py - fault injection (mutation analysis) of the test suite (Lab Exercise 16)

usage:  python3 tools/mutate.py

Each mutant is a copy of src/ with ONE deliberate design error.  For every mutant the unit
tests and the system tests are run; a mutant is KILLED when at least one test fails.
A test suite that leaves a mutant alive is incomplete: some behaviour is never checked.
"""
import subprocess, shutil, os, sys
sys.path.insert(0, os.path.dirname(__file__))

MUTANTS = [
 ("M1",  "no forwarding from Memory (SrcA)", "hazard.v",
         "if      ((Rs1E == RdM) & RegWriteM) ForwardAE = 2'b10;", "if      ((Rs1E == RdM) & RegWriteM) ForwardAE = 2'b00;"),
 ("M2",  "forwarding priority W before M", "hazard.v",
         "      if      ((Rs1E == RdM) & RegWriteM) ForwardAE = 2'b10;\n      else if ((Rs1E == RdW) & RegWriteW) ForwardAE = 2'b01;",
         "      if      ((Rs1E == RdW) & RegWriteW) ForwardAE = 2'b01;\n      else if ((Rs1E == RdM) & RegWriteM) ForwardAE = 2'b10;"),
 ("M3",  "forwarding ignores the x0 check", "hazard.v", "if (Rs1E != 5'b0) begin", "if (1'b1) begin"),
 ("M4",  "no forwarding on SrcB / WriteData", "hazard.v",
         "if      ((Rs2E == RdM) & RegWriteM) ForwardBE = 2'b10;", "if      ((Rs2E == RdM) & RegWriteM) ForwardBE = 2'b00;"),
 ("M5",  "no load-use stall", "hazard.v", "assign lwStallD = ResultSrcE0 &", "assign lwStallD = 1'b0 &"),
 ("M6",  "stall checks only Rs1D", "hazard.v", "((Rs1D == RdE) | (Rs2D == RdE))", "(Rs1D == RdE)"),
 ("M7",  "FlushD missing", "hazard.v", "assign FlushD = PCSrcE;", "assign FlushD = 1'b0;"),
 ("M8",  "FlushE missing on branch", "hazard.v", "assign FlushE = lwStallD | PCSrcE;", "assign FlushE = lwStallD;"),
 ("M9",  "FlushE missing on stall", "hazard.v", "assign FlushE = lwStallD | PCSrcE;", "assign FlushE = PCSrcE;"),
 ("M10", "StallF missing", "hazard.v", "assign StallF = lwStallD;", "assign StallF = 1'b0;"),
 ("M11", "Decode register not stalled", "datapath.v", "flopenrc #(96) regD(clk, reset, FlushD, ~StallD,", "flopenrc #(96) regD(clk, reset, FlushD, 1'b1,"),
 ("M12", "Execute control register never cleared", "controller.v", "controlregE(clk, reset, FlushE,", "controlregE(clk, reset, 1'b0,"),
 ("M13", "branch taken without Zero", "controller.v", "(BranchE & ZeroE) | JumpE", "BranchE | JumpE"),
 ("M14", "register file written on the rising edge", "regfile.v", "always @(negedge clk)", "always @(posedge clk)"),
 ("M15", "slt without overflow correction", "alu.v", "sum[31] ^ v}", "sum[31]}"),
 ("M16", "B-type immediate bit 11 lost", "extend.v", "instr[7], instr[30:25], instr[11:8], 1'b0", "1'b0, instr[30:25], instr[11:8], 1'b0"),
 ("M17", "jal writes the ALU result, not PC+4", "datapath.v", "resultmux(ALUResultW, ReadDataW, PCPlus4W,", "resultmux(ALUResultW, ReadDataW, ALUResultW,"),
 ("M18", "sub decoded for I-type (RtypeSub = funct7b5)", "aludec.v", "wire RtypeSub = funct7b5 & opb5;", "wire RtypeSub = funct7b5;"),
]
UNIT = ["tb_flops", "tb_mux", "tb_extend", "tb_alu", "tb_regfile", "tb_decoders", "tb_hazard", "tb_controller"]
SYSTEM = ["riscvtest", "t1_forward", "t2_lwstall", "t3_branch"]

def run(cmd):
    return subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, universal_newlines=True).stdout

def check(srcdir):
    files = sorted(os.path.join(srcdir, f) for f in os.listdir(srcdir) if f.endswith(".v"))
    unit = None
    for t in UNIT:
        run(["iverilog", "-g2005", "-s", t, "-o", "sim/mut/" + t, "tb/%s.v" % t] + files)
        if "PASS" not in run(["vvp", "-n", "sim/mut/" + t]): unit = t; break
    run(["iverilog", "-g2005", "-s", "tb_top", "-o", "sim/mut/tb_top", "tb/tb_top.v"] + files)
    system = None
    for t in SYSTEM:
        if "PASS" not in run(["vvp", "-n", "sim/mut/tb_top", "+dir=sim/" + t]): system = t; break
    if system is None:                                     # constrained-random programs
        for seed in range(200):
            d = "sim/rand/r%03d" % seed
            if os.path.exists(d) and "PASS" not in run(["vvp", "-n", "sim/mut/tb_top", "+dir=" + d]):
                system = "random r%03d" % seed; break
    return unit, system

if __name__ == "__main__":
    os.makedirs("sim/mut", exist_ok=True)
    print("%-4s %-44s %-15s %s" % ("", "design error", "unit tests", "system tests"))
    ku = ks = 0
    for mid, desc, fn, old, new in MUTANTS:
        d = "sim/mut/src"
        shutil.rmtree(d, ignore_errors=True); shutil.copytree("src", d)
        s = open(os.path.join(d, fn)).read()
        assert s.count(old) >= 1, (mid, "pattern not found")
        open(os.path.join(d, fn), "w").write(s.replace(old, new, 1))
        unit, system = check(d)
        ku += unit is not None; ks += system is not None
        print("%-4s %-44s %-15s %s" % (mid, desc, unit or "-- alive --", system or "-- alive --"))
    print("killed by unit tests: %d of %d    killed by system tests: %d of %d" % (ku, len(MUTANTS), ks, len(MUTANTS)))
