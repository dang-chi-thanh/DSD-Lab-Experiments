#!/usr/bin/env python3
"""rvasm.py - small two-pass RV32I assembler for the instruction subset of the DSD Lab 8 processor.

Replaces tools/asm.sh (riscv64-unknown-elf binutils are not installed on this machine).
Supported: add sub and or slt | addi andi ori slti | lw sw | beq bne | jal jalr | nop
Registers x0..x31 and the ABI names; immediates in decimal or 0x hex; labels "name:"; comments '#'.

usage:  python3 rvasm.py prog.s prog.hex        (one 32-bit word per line, lower-case hex)
"""
import sys, re

ABI = ["zero", "ra", "sp", "gp", "tp", "t0", "t1", "t2", "s0", "s1", "a0", "a1", "a2", "a3", "a4", "a5",
       "a6", "a7", "s2", "s3", "s4", "s5", "s6", "s7", "s8", "s9", "s10", "s11", "t3", "t4", "t5", "t6"]

def reg(s):
    s = s.strip()
    if s == "fp": return 8
    if s in ABI: return ABI.index(s)
    m = re.fullmatch(r"x(\d+)", s)
    if not m or int(m.group(1)) > 31: raise ValueError("bad register " + s)
    return int(m.group(1))

def num(s):
    return int(s.strip(), 0)

R = {"add": (0, 0x00), "sub": (0, 0x20), "and": (7, 0x00), "or": (6, 0x00), "slt": (2, 0x00)}
I = {"addi": 0, "andi": 7, "ori": 6, "slti": 2}
B = {"beq": 0, "bne": 1}

def chk(v, bits, what):
    lo, hi = -(1 << (bits - 1)), (1 << (bits - 1)) - 1
    if not lo <= v <= hi: raise ValueError("%s %d out of range" % (what, v))
    return v & ((1 << bits) - 1)

def enc(mn, ops, pc, labels):
    def target(s):
        s = s.strip()
        return (labels[s] - pc) if s in labels else num(s)
    if mn == "nop": return 0x00000013
    if mn in R:
        f3, f7 = R[mn]; rd, rs1, rs2 = map(reg, ops)
        return (f7 << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | 0x33
    if mn in I:
        rd, rs1 = reg(ops[0]), reg(ops[1]); imm = chk(num(ops[2]), 12, "imm")
        return (imm << 20) | (rs1 << 15) | (I[mn] << 12) | (rd << 7) | 0x13
    if mn in ("lw", "sw", "jalr") and len(ops) == 2:
        m = re.fullmatch(r"\s*(-?\w+)\s*\(\s*(\w+)\s*\)\s*", ops[1])
        imm, base = num(m.group(1)), reg(m.group(2))
        if mn == "lw":
            return (chk(imm, 12, "imm") << 20) | (base << 15) | (2 << 12) | (reg(ops[0]) << 7) | 0x03
        if mn == "jalr":
            return (chk(imm, 12, "imm") << 20) | (base << 15) | (0 << 12) | (reg(ops[0]) << 7) | 0x67
        imm = chk(imm, 12, "imm"); rs2 = reg(ops[0])
        return ((imm >> 5) << 25) | (rs2 << 20) | (base << 15) | (2 << 12) | ((imm & 31) << 7) | 0x23
    if mn == "jalr":                                   # jalr rd, rs1, imm
        return (chk(num(ops[2]), 12, "imm") << 20) | (reg(ops[1]) << 15) | (reg(ops[0]) << 7) | 0x67
    if mn in B:
        rs1, rs2 = reg(ops[0]), reg(ops[1]); off = target(ops[2])
        if off & 1: raise ValueError("odd branch offset")
        o = chk(off, 13, "branch offset")
        return (((o >> 12) & 1) << 31) | (((o >> 5) & 63) << 25) | (rs2 << 20) | (rs1 << 15) | (B[mn] << 12) | \
               (((o >> 1) & 15) << 8) | (((o >> 11) & 1) << 7) | 0x63
    if mn == "jal":
        if len(ops) == 1: rd, t = 1, ops[0]
        else: rd, t = reg(ops[0]), ops[1]
        o = chk(target(t), 21, "jump offset")
        return (((o >> 20) & 1) << 31) | (((o >> 1) & 1023) << 21) | (((o >> 11) & 1) << 20) | \
               (((o >> 12) & 255) << 12) | (rd << 7) | 0x6F
    raise ValueError("unknown instruction " + mn)

def assemble(text):
    lines = []
    for raw in text.splitlines():
        s = raw.split("#")[0].strip()
        while True:
            m = re.match(r"^([A-Za-z_]\w*)\s*:\s*(.*)$", s)
            if not m: break
            lines.append(("label", m.group(1))); s = m.group(2).strip()
        if s: lines.append(("instr", s))
    labels, pc = {}, 0
    for k, v in lines:
        if k == "label": labels[v] = pc
        else: pc += 4
    words, pc = [], 0
    for k, v in lines:
        if k != "instr": continue
        parts = v.split(None, 1)
        mn = parts[0].lower()
        ops = [o.strip() for o in parts[1].split(",")] if len(parts) > 1 else []
        words.append(enc(mn, ops, pc, labels)); pc += 4
    return words

if __name__ == "__main__":
    w = assemble(open(sys.argv[1]).read())
    open(sys.argv[2], "w").write("".join("%08x\n" % x for x in w))
