#!/usr/bin/env python3
"""rvgold.py - golden reference model of the 5-stage pipelined RISC-V processor.

usage:  python3 tools/rvgold.py prog.hex outdir [--ext]

The model has two parts:
  1. an instruction-set simulator (what each instruction computes), and
  2. a timing model (in which clock cycle each result reaches Writeback),
     written from the hazard rules of the lecture, not from the Verilog:
        - one instruction enters the pipeline per cycle;
        - a load followed by an instruction that reads its destination costs 1 stall cycle
          (the comparison uses the raw rs1/rs2 fields, exactly like the hazard unit);
        - a taken branch or jump is resolved in Execute: 2 wrong-path instructions are flushed.
  Cycle 1 is the cycle in which the instruction at address 0 is fetched, so the first
  instruction is in Writeback in cycle 5.

outputs in outdir:
  expected.tv  one line per event, hexadecimal fields  type_cycle_a_b
                 type 1: register write  in cycle (Writeback)  a = rd,      b = value
                 type 2: memory store    in cycle (Memory)     a = address, b = data
  trace.txt    readable listing: address, instruction, Writeback cycle, effect
  final.txt    register file and the data memory words written, at the end of the program
"""
import sys, os

def sx(v, bits):                       # sign-extend a bits-wide value
    v &= (1 << bits) - 1
    return v - (1 << bits) if v >> (bits - 1) else v

def decode(w):
    op = w & 0x7F; rd = (w >> 7) & 31; f3 = (w >> 12) & 7
    rs1 = (w >> 15) & 31; rs2 = (w >> 20) & 31; f7 = w >> 25
    iI = sx(w >> 20, 12)
    iS = sx(((w >> 25) << 5) | ((w >> 7) & 31), 12)
    iB = sx(((w >> 31) << 12) | (((w >> 7) & 1) << 11) | (((w >> 25) & 63) << 5) | (((w >> 8) & 15) << 1), 13)
    iJ = sx(((w >> 31) << 20) | (((w >> 12) & 255) << 12) | (((w >> 20) & 1) << 11) | (((w >> 21) & 1023) << 1), 21)
    return op, rd, f3, rs1, rs2, f7, iI, iS, iB, iJ

R = ["x%d" % i for i in range(32)]
def disasm(w):
    op, rd, f3, rs1, rs2, f7, iI, iS, iB, iJ = decode(w)
    if w == 0x13: return "nop"
    if op == 0x33:
        n = {(0, 0): "add", (0, 32): "sub", (7, 0): "and", (6, 0): "or", (2, 0): "slt"}.get((f3, f7), "?")
        return "%s %s,%s,%s" % (n, R[rd], R[rs1], R[rs2])
    if op == 0x13:
        n = {0: "addi", 7: "andi", 6: "ori", 2: "slti"}.get(f3, "?")
        return "%s %s,%s,%d" % (n, R[rd], R[rs1], iI)
    if op == 0x03: return "lw %s,%d(%s)" % (R[rd], iI, R[rs1])
    if op == 0x23: return "sw %s,%d(%s)" % (R[rs2], iS, R[rs1])
    if op == 0x63: return "%s %s,%s,%+d" % ("beq" if f3 == 0 else "bne", R[rs1], R[rs2], iB)
    if op == 0x6F: return "jal %s,%+d" % (R[rd], iJ)
    if op == 0x67: return "jalr %s,%d(%s)" % (R[rd], iI, R[rs1])
    return "?%08x" % w

def run(prog, ext=False, max_instr=5000):
    M32 = 0xFFFFFFFF
    x = [0] * 32
    mem = {}
    pc = 0
    events, trace = [], []
    wcycle = 4                          # Writeback cycle of the previous instruction
    prev_load_rd = None                 # rd of the previous instruction if it was a load
    prev_taken = False
    n = stalls = flushes = 0
    while n < max_instr:
        w = prog.get(pc >> 2, 0x13)
        op, rd, f3, rs1, rs2, f7, iI, iS, iB, iJ = decode(w)
        # ---------------- timing ----------------
        stall = 1 if (prev_load_rd is not None and (rs1 == prev_load_rd or rs2 == prev_load_rd)) else 0
        wcycle += 1 + stall + (2 if prev_taken else 0)
        stalls += stall; flushes += 2 if prev_taken else 0
        # ---------------- execution ----------------
        a, b = x[rs1], x[rs2]
        npc = (pc + 4) & M32
        wr = None; st = None; taken = False
        if op == 0x33:                                          # R-type
            if   (f3, f7) == (0, 0):  r = a + b
            elif (f3, f7) == (0, 32): r = a - b
            elif f3 == 7: r = a & b
            elif f3 == 6: r = a | b
            elif f3 == 2: r = 1 if sx(a, 32) < sx(b, 32) else 0
            else: raise ValueError("unsupported R-type %08x" % w)
            wr = (rd, r & M32)
        elif op == 0x13:                                        # I-type ALU
            imm = iI & M32
            if   f3 == 0: r = a + imm
            elif f3 == 7: r = a & imm
            elif f3 == 6: r = a | imm
            elif f3 == 2: r = 1 if sx(a, 32) < iI else 0
            else: raise ValueError("unsupported I-type %08x" % w)
            wr = (rd, r & M32)
        elif op == 0x03:                                        # lw
            adr = (a + iI) & M32
            wr = (rd, mem.get(adr & ~3, 0))
        elif op == 0x23:                                        # sw
            adr = (a + iS) & M32
            mem[adr & ~3] = b
            st = (adr, b)
        elif op == 0x63:                                        # beq (bne with --ext)
            if f3 == 0: taken = (a == b)
            elif f3 == 1 and ext: taken = (a != b)
            else: raise ValueError("unsupported branch %08x" % w)
            if taken: npc = (pc + iB) & M32
        elif op == 0x6F:                                        # jal
            wr = (rd, (pc + 4) & M32); taken = True; npc = (pc + iJ) & M32
        elif op == 0x67 and ext:                                # jalr
            wr = (rd, (pc + 4) & M32); taken = True; npc = (a + iI) & M32 & ~1
        else:
            raise ValueError("unsupported instruction %08x at %08x" % (w, pc))
        if wr and wr[0] != 0:
            x[wr[0]] = wr[1]
            events.append((1, wcycle, wr[0], wr[1]))
        if st:
            events.append((2, wcycle - 1, st[0], st[1]))
        eff = ("x%d=%d" % (wr[0], sx(wr[1], 32)) if wr and wr[0] else
               "M[%d]=%d" % (st[0], sx(st[1], 32)) if st else "")
        if taken: eff += ("  " if eff else "") + "taken -> %04X" % npc
        trace.append("%04X %-22s W@%-4d %s%s" % (pc, disasm(w), wcycle, eff, "  (after 1 stall)" if stall else ""))
        n += 1
        prev_load_rd = rd if op == 0x03 else None
        prev_taken = taken
        if taken and npc == pc:                                 # self-loop: end of program
            break
        pc = npc
    return dict(events=events, trace=trace, regs=x, mem=mem, n=n, cycles=wcycle,
                stalls=stalls, flushes=flushes)

def load_hex(fn):
    prog = {}
    for i, line in enumerate(l for l in open(fn).read().split() if l.strip()):
        prog[i] = int(line, 16)
    return prog

if __name__ == "__main__":
    hexf, outd = sys.argv[1], sys.argv[2]
    ext = "--ext" in sys.argv
    r = run(load_hex(hexf), ext)
    os.makedirs(outd, exist_ok=True)
    with open(os.path.join(outd, "expected.tv"), "w") as f:
        for t, c, a, b in r["events"]:
            f.write("%d_%08X_%08X_%08X\n" % (t, c, a, b))
    with open(os.path.join(outd, "trace.txt"), "w") as f:
        f.write("\n".join(r["trace"]) + "\n")
        f.write("\n%d instructions, last one in Writeback in cycle %d, %d stall cycles, %d flushed slots, CPI = %.3f\n"
                % (r["n"], r["cycles"], r["stalls"], r["flushes"], (r["cycles"] - 4) / r["n"]))
    with open(os.path.join(outd, "final.txt"), "w") as f:
        for i in range(1, 32):
            if r["regs"][i]: f.write("x%-2d = %08X (%d)\n" % (i, r["regs"][i], sx(r["regs"][i], 32)))
        for a in sorted(r["mem"]): f.write("M[%d] = %08X (%d)\n" % (a, r["mem"][a], sx(r["mem"][a], 32)))
    print("%s: %d instructions, %d cycles, %d stalls, %d flushed, %d events"
          % (outd, r["n"], r["cycles"], r["stalls"], r["flushes"], len(r["events"])))
