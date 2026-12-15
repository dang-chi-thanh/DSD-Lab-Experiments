#!/usr/bin/env python3
"""step_expect.py - expected values for the partial pipelines of steps 1 to 5 (Lab Exercises 7-11).

usage:  python3 tools/step_expect.py prog.hex  ->  sim/step1 ... sim/step5 / expected.hex, table.txt

A cycle-by-cycle model of the partial pipeline written from the RISC-V instruction
definitions (decode() of rvgold.py), not from the Verilog:
  - the register file is preloaded with x_i = 0x10 * i and is never written (no Writeback yet)
  - the data memory is preloaded with word i = 0xD00D0000 + 4*i
  - there is no hazard unit: no forwarding, no stall, no flush; from step 4 on a taken
    branch or jump in Execute redirects the PC, but the two instructions behind it continue
Cycle 1 = the first cycle after reset (PCF = 0).
"""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from rvgold import decode, disasm, load_hex, sx

M = 0xFFFFFFFF
NOP = 0x13
REG = [0x10 * i for i in range(32)]

def controls(w):
    """main decoder + ALU decoder: returns dict of the Decode-stage control signals"""
    op = w & 0x7F; f3 = (w >> 12) & 7; f7b5 = (w >> 30) & 1
    tab = {0x03: (1, 0, 1, 0, 1, 0, 0, 0), 0x23: (0, 1, 1, 1, 0, 0, 0, 0),
           0x33: (1, 0, 0, 0, 0, 0, 2, 0), 0x63: (0, 2, 0, 0, 0, 1, 1, 0),
           0x13: (1, 0, 1, 0, 0, 0, 2, 0), 0x6F: (1, 3, 0, 0, 2, 0, 0, 1)}
    rw, imms, alusrc, mw, rs, br, aluop, j = tab.get(op, (0,) * 8)
    if aluop == 0: alc = 0
    elif aluop == 1: alc = 1
    else:
        alc = {0: 1 if (f7b5 and (op >> 5) & 1) else 0, 2: 5, 6: 3, 7: 2}[f3]
    return dict(RegWrite=rw, ImmSrc=imms, ALUSrc=alusrc, MemWrite=mw, ResultSrc=rs,
                Branch=br, Jump=j, ALUControl=alc)

def immext(w, imms):
    op, rd, f3, rs1, rs2, f7, iI, iS, iB, iJ = decode(w)
    return [iI, iS, iB, iJ][imms] & M

def alu(a, b, f):
    if f == 0: return (a + b) & M
    if f == 1: return (a - b) & M
    if f == 2: return a & b
    if f == 3: return a | b
    if f == 5: return 1 if sx(a, 32) < sx(b, 32) else 0
    return None

def simulate(prog, ncycles, redirect=True):
    mem = {i: 0xD00D0000 + 4 * i for i in range(64)}
    rows = []
    pcF = 0
    D = E = Mst = None                  # (pc, instr) in each stage; None = reset (all zero)
    for c in range(1, ncycles + 1):
        instrF = prog.get(pcF >> 2, NOP)
        row = dict(cycle=c, PCF=pcF, InstrF=instrF, PCPlus4F=(pcF + 4) & M)
        # Decode
        if D is None: pcD, wD = 0, 0
        else: pcD, wD = D
        op, rd, f3, rs1, rs2, f7, *_ = decode(wD)
        cD = controls(wD)
        row.update(PCD=pcD, InstrD=wD, Rs1D=rs1, Rs2D=rs2, RdD=rd, RD1D=REG[rs1], RD2D=REG[rs2],
                   ImmExtD=immext(wD, cD["ImmSrc"]), ctlD=cD)
        # Execute
        if E is None: pcE, wE = 0, 0
        else: pcE, wE = E
        op, rd, f3, rs1, rs2, f7, *_ = decode(wE)
        cE = controls(wE)
        srcA = REG[rs1]; wdE = REG[rs2]
        srcB = immext(wE, cE["ImmSrc"]) if cE["ALUSrc"] else wdE
        res = alu(srcA, srcB, cE["ALUControl"])
        zero = 1 if res == 0 else 0
        pcsrc = (cE["Branch"] & zero) | cE["Jump"]
        target = (pcE + immext(wE, cE["ImmSrc"])) & M
        row.update(PCE=pcE, InstrE=wE, SrcAE=srcA, SrcBE=srcB, ALUResultE=res, ZeroE=zero,
                   PCSrcE=pcsrc, PCTargetE=target, WriteDataE=wdE, ctlE=cE)
        # Memory
        if Mst is None: row.update(InstrM=0, ALUResultM=0, WriteDataM=0, MemWriteM=0, RdM=0, ResultSrcM=0, RegWriteM=0)
        else:
            wM, aM, dM = Mst
            cM = controls(wM)
            row.update(InstrM=wM, ALUResultM=aM, WriteDataM=dM, MemWriteM=cM["MemWrite"],
                       RdM=(wM >> 7) & 31, ResultSrcM=cM["ResultSrc"], RegWriteM=cM["RegWrite"])
        row["ReadDataM"] = mem.get((row["ALUResultM"] >> 2) & 63)
        rows.append(row)
        # rising edge at the end of the cycle
        if row["MemWriteM"]: mem[(row["ALUResultM"] >> 2) & 63] = row["WriteDataM"]
        Mst = (wE, res if res is not None else 0, wdE) if E is not None or True else None
        if E is None: Mst = (0, 0, 0)
        E = (pcD, wD) if D is not None else None
        D = (pcF, instrF)
        pcF = target if (pcsrc and redirect) else (pcF + 4) & M
    return rows

def name(w):
    return "bubble" if w == 0 else disasm(w)

if __name__ == "__main__":
    prog = load_hex(sys.argv[1])
    seq  = simulate(prog, 26, redirect=False)  # steps 1-3: no Execute stage, the PC only counts
    full = simulate(prog, 26)                   # steps 4-5: a taken branch/jump redirects the PC
    base = "sim"
    rows = lambda step: seq if step in ("step1", "step2", "step3") else full
    def out(step, fields, fmt_hdr, fmt_row, n):
        d = os.path.join(base, step); os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, "expected.hex"), "w") as f:
            for r in rows(step)[:n]:
                f.write("_".join("%08X" % (fx(r) & M) for fx in fields) + "\n")
        with open(os.path.join(d, "table.txt"), "w") as f:
            f.write(fmt_hdr + "\n")
            for r in rows(step)[:n]: f.write(fmt_row(r) + "\n")
    # step 1: PCF, InstrF, PCPlus4F (the testbench redirects to 0x28 in cycle 9, see tb_step1)
    out("step1", [lambda r: r["PCF"], lambda r: r["InstrF"], lambda r: r["PCPlus4F"]],
        "cyc  PCF       InstrF    PCPlus4F  instruction",
        lambda r: "%3d  %08X  %08X  %08X  %s" % (r["cycle"], r["PCF"], r["InstrF"], r["PCPlus4F"], name(r["InstrF"])), 12)
    out("step2", [lambda r: r["PCD"], lambda r: r["InstrD"], lambda r: r["RD1D"], lambda r: r["RD2D"]],
        "cyc  PCF       PCD       InstrD    rs1 rs2 rd  RD1D      RD2D      instruction in Decode",
        lambda r: "%3d  %08X  %08X  %08X  %3d %3d %3d %08X  %08X  %s" % (r["cycle"], r["PCF"], r["PCD"], r["InstrD"],
                  r["Rs1D"], r["Rs2D"], r["RdD"], r["RD1D"], r["RD2D"], name(r["InstrD"])), 22)
    def ctlword(c):
        return (c["RegWrite"] << 11 | c["ImmSrc"] << 9 | c["ALUSrc"] << 8 | c["MemWrite"] << 7 |
                c["ResultSrc"] << 5 | c["Branch"] << 4 | c["Jump"] << 3 | c["ALUControl"])
    out("step3", [lambda r: r["InstrD"], lambda r: r["ImmExtD"], lambda r: ctlword(r["ctlD"])],
        "cyc  instruction in Decode  ImmSrc ImmExtD   RegW ALUSrc MemW ResSrc Br J ALUCtl",
        lambda r: "%3d  %-22s %d%d     %08X   %d    %d     %d    %d%d     %d  %d %s" % (r["cycle"], name(r["InstrD"]),
                  r["ctlD"]["ImmSrc"] >> 1, r["ctlD"]["ImmSrc"] & 1, r["ImmExtD"], r["ctlD"]["RegWrite"],
                  r["ctlD"]["ALUSrc"], r["ctlD"]["MemWrite"], r["ctlD"]["ResultSrc"] >> 1, r["ctlD"]["ResultSrc"] & 1,
                  r["ctlD"]["Branch"], r["ctlD"]["Jump"], format(r["ctlD"]["ALUControl"], "03b")), 22)
    out("step4", [lambda r: r["PCF"], lambda r: r["PCE"], lambda r: r["SrcAE"], lambda r: r["SrcBE"],
                  lambda r: r["ALUResultE"] if r["ALUResultE"] is not None else 0,
                  lambda r: r["ZeroE"] << 4 | r["PCSrcE"], lambda r: r["PCTargetE"]],
        "cyc  PCF   PCE   instruction in Execute  SrcAE     SrcBE     ALUResultE Zero PCSrcE PCTargetE",
        lambda r: "%3d  %04X  %04X  %-22s  %08X  %08X  %08X    %d    %d     %04X" % (r["cycle"], r["PCF"], r["PCE"],
                  name(r["InstrE"]), r["SrcAE"], r["SrcBE"], r["ALUResultE"], r["ZeroE"], r["PCSrcE"], r["PCTargetE"] & 0xFFFF), 26)
    out("step5", [lambda r: r["ALUResultM"], lambda r: r["WriteDataM"], lambda r: r["MemWriteM"],
                  lambda r: r["ReadDataM"], lambda r: r["RdM"] << 8 | r["RegWriteM"] << 4 | r["ResultSrcM"]],
        "cyc  instruction in Memory   MemW ALUResultM WriteDataM ReadDataM  RegW RdM ResSrc",
        lambda r: "%3d  %-22s   %d   %08X   %08X   %08X    %d   %2d  %d%d" % (r["cycle"], name(r["InstrM"]),
                  r["MemWriteM"], r["ALUResultM"], r["WriteDataM"], r["ReadDataM"], r["RegWriteM"], r["RdM"],
                  r["ResultSrcM"] >> 1, r["ResultSrcM"] & 1), 26)
    print("expected values written to sim/step1 ... sim/step5")

# ---- tables for the lab manual (one '|' separated file per step) ----
def csv(step, header, fn, rows_):
    with open(os.path.join("sim", step, "table.csv"), "w") as f:
        f.write("|".join(header) + "\n")
        for r in rows_: f.write("|".join(fn(r)) + "\n")

if __name__ == "__main__":
    h = lambda v, n=8: ("%0*X" % (n, v & M)) if v is not None else "x"
    csv("step1", ["cycle", "PCF", "InstrF", "PCPlus4F", "instruction fetched"],
        lambda r: [str(r["cycle"]), h(r["PCF"]), h(r["InstrF"]), h(r["PCPlus4F"]), name(r["InstrF"])], seq[:12])
    csv("step2", ["cycle", "PCF", "PCD", "InstrD", "instruction in Decode", "rs1", "rs2", "rd", "RD1D", "RD2D"],
        lambda r: [str(r["cycle"]), h(r["PCF"], 4), h(r["PCD"], 4), h(r["InstrD"]), name(r["InstrD"]), str(r["Rs1D"]),
                   str(r["Rs2D"]), str(r["RdD"]), h(r["RD1D"]), h(r["RD2D"])], seq[:22])
    csv("step3", ["cycle", "instruction in Decode", "ImmSrc", "ImmExtD", "RegW", "ALUSrc", "MemW", "ResSrc", "Br", "J", "ALUCtl"],
        lambda r: [str(r["cycle"]), name(r["InstrD"]), format(r["ctlD"]["ImmSrc"], "02b"), h(r["ImmExtD"]),
                   str(r["ctlD"]["RegWrite"]), str(r["ctlD"]["ALUSrc"]), str(r["ctlD"]["MemWrite"]),
                   format(r["ctlD"]["ResultSrc"], "02b"), str(r["ctlD"]["Branch"]), str(r["ctlD"]["Jump"]),
                   format(r["ctlD"]["ALUControl"], "03b")], seq[:22])
    csv("step4", ["cycle", "PCF", "PCE", "instruction in Execute", "SrcAE", "SrcBE", "ALUResultE", "Zero", "PCSrc", "PCTargetE"],
        lambda r: [str(r["cycle"]), h(r["PCF"], 4), h(r["PCE"], 4), name(r["InstrE"]), h(r["SrcAE"]), h(r["SrcBE"]),
                   h(r["ALUResultE"]), str(r["ZeroE"]), str(r["PCSrcE"]), h(r["PCTargetE"], 4)], full[:26])
    csv("step5", ["cycle", "instruction in Memory", "MemW", "ALUResultM", "WriteDataM", "ReadDataM", "RegW", "RdM", "ResSrc"],
        lambda r: [str(r["cycle"]), name(r["InstrM"]), str(r["MemWriteM"]), h(r["ALUResultM"]), h(r["WriteDataM"]),
                   h(r["ReadDataM"]), str(r["RegWriteM"]), str(r["RdM"]), format(r["ResultSrcM"], "02b")], full[:26])
