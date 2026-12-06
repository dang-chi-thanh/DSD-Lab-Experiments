#!/usr/bin/env python3
"""mipsasm.py - tiny MIPS assembler + instruction-set simulator (golden model) for DSD Lab 8.
   python3 mipsasm.py prog.asm   ->  prog.dat (machine code for $readmemh)
                                     prog.lst (listing: address, machine code, source)
                                     prog_trace.tv (expected trace, one line per executed instruction)
                                     prog_final.txt (registers and memory at the end)
   Supported: add sub and or slt | addi lw sw beq j | bne ori (Experiment 6) | andi slti jal jr (bonus)
   Registers: $0..$31 or names ($zero $at $v0 $v1 $a0-$a3 $t0-$t9 $s0-$s8 $k0 $k1 $gp $sp $fp $ra)."""
import re, sys
NAMES = ["zero", "at", "v0", "v1", "a0", "a1", "a2", "a3", "t0", "t1", "t2", "t3", "t4", "t5", "t6", "t7",
         "s0", "s1", "s2", "s3", "s4", "s5", "s6", "s7", "t8", "t9", "k0", "k1", "gp", "sp", "fp", "ra"]
R = {"add": 0x20, "sub": 0x22, "and": 0x24, "or": 0x25, "slt": 0x2A}
I = {"addi": 0x08, "andi": 0x0C, "ori": 0x0D, "slti": 0x0A}
def reg(t):
    t = t.strip().lstrip("$")
    if t == "s8": return 30
    return int(t) if t.isdigit() else NAMES.index(t)
def num(t, labels=None):
    t = t.strip()
    if labels is not None and t in labels: return labels[t]
    return int(t, 0)
def assemble(src):
    lines, labels, pc = [], {}, 0
    for raw in src.split("\n"):
        line = raw.split("#")[0].split("//")[0].strip()
        while ":" in line:
            lab, line = line.split(":", 1); labels[lab.strip()] = pc; line = line.strip()
        if line:
            lines.append((pc, line, raw.strip())); pc += 4
    out = []
    for pc, line, raw in lines:
        m = re.match(r"(\w+)\s*(.*)", line); op, args = m.group(1).lower(), [a.strip() for a in m.group(2).split(",")] if m.group(2) else []
        if op in R:
            w = (reg(args[1]) << 21) | (reg(args[2]) << 16) | (reg(args[0]) << 11) | R[op]
        elif op in I:
            w = (I[op] << 26) | (reg(args[1]) << 21) | (reg(args[0]) << 16) | (num(args[2]) & 0xFFFF)
        elif op in ("lw", "sw"):
            mm = re.match(r"(.+)\((.+)\)", args[1])
            w = ((0x23 if op == "lw" else 0x2B) << 26) | (reg(mm.group(2)) << 21) | (reg(args[0]) << 16) | (num(mm.group(1)) & 0xFFFF)
        elif op in ("beq", "bne"):
            off = (num(args[2], labels) - (pc + 4)) // 4
            w = ((4 if op == "beq" else 5) << 26) | (reg(args[0]) << 21) | (reg(args[1]) << 16) | (off & 0xFFFF)
        elif op in ("j", "jal"):
            w = ((2 if op == "j" else 3) << 26) | ((num(args[0], labels) >> 2) & 0x3FFFFFF)
        elif op == "jr":
            w = (reg(args[0]) << 21) | 0x08
        elif op == "nop":
            w = 0
        else:
            raise SystemExit(f"unknown instruction: {line}")
        out.append((pc, w, raw))
    return out, labels
def s16(x): return x - 0x10000 if x & 0x8000 else x
def run(prog, max_cycles=200):
    mem = {}; rf = [0] * 32; pc = 0; trace = []; imem = {p: w for p, w, _ in prog}
    for cyc in range(max_cycles):
        if pc not in imem: break
        w = imem[pc]; op = w >> 26; rs = (w >> 21) & 31; rt = (w >> 16) & 31; rd = (w >> 11) & 31
        imm = w & 0xFFFF; fn = w & 63; npc = (pc + 4) & 0xFFFFFFFF
        we, wreg, wval, mw, maddr, mdata = 0, 0, 0, 0, 0, 0
        a, b = rf[rs], rf[rt]
        def alu_slt(x, y):
            sx = x - (1 << 32) if x >> 31 else x; sy = y - (1 << 32) if y >> 31 else y
            return 1 if sx < sy else 0
        if op == 0 and fn != 0x08:
            res = {0x20: (a + b), 0x22: (a - b), 0x24: a & b, 0x25: a | b, 0x2A: alu_slt(a, b)}[fn] & 0xFFFFFFFF
            we, wreg, wval = 1, rd, res
        elif op == 0 and fn == 0x08: npc = a
        elif op == 0x08: we, wreg, wval = 1, rt, (a + s16(imm)) & 0xFFFFFFFF
        elif op == 0x0C: we, wreg, wval = 1, rt, a & imm
        elif op == 0x0D: we, wreg, wval = 1, rt, a | imm
        elif op == 0x0A: we, wreg, wval = 1, rt, alu_slt(a, s16(imm) & 0xFFFFFFFF)
        elif op == 0x23:
            addr = (a + s16(imm)) & 0xFFFFFFFF; we, wreg, wval = 1, rt, mem.get((addr >> 2) & 63, 0)
        elif op == 0x2B:
            addr = (a + s16(imm)) & 0xFFFFFFFF; mw, maddr, mdata = 1, addr, b
        elif op in (4, 5):
            if (a == b) == (op == 4): npc = (pc + 4 + (s16(imm) << 2)) & 0xFFFFFFFF
        elif op in (2, 3):
            if op == 3: we, wreg, wval = 1, 31, (pc + 4)
            npc = ((pc + 4) & 0xF0000000) | ((w & 0x3FFFFFF) << 2)
        else: raise SystemExit(f"illegal opcode at {pc:08x}")
        if we and wreg == 0: we = 0                      # writes to $0 are ignored
        trace.append((pc, w, we, wreg if we else 0, wval if we else 0, mw, maddr, mdata))
        if we: rf[wreg] = wval
        if mw: mem[(maddr >> 2) & 63] = mdata
        if npc == pc: break                              # "end: j end" - the program stops here
        pc = npc
    return trace, rf, mem
if __name__ == "__main__":
    fn = sys.argv[1]; base = fn.rsplit(".", 1)[0]
    prog, labels = assemble(open(fn).read())
    words = [w for _, w, _ in prog] + [0] * (64 - len(prog))      # pad to the 64 words of imem
    open(base + ".dat", "w").write("\n".join(f"{w:08x}" for w in words) + "\n")
    with open(base + ".lst", "w") as f:
        f.write("addr      machine    assembly\n")
        for p, w, raw in prog: f.write(f"{p:08x}  {w:08x}   {raw}\n")
    trace, rf, mem = run(prog)
    with open(base + "_trace.tv", "w") as f:
        for t in trace: f.write("%08x_%08x_%x_%02x_%08x_%x_%08x_%08x\n" % t)
        for _ in range(512 - len(trace)):          # pad to 512 lines: x = "end of trace"
            f.write("xxxxxxxx_xxxxxxxx_x_xx_xxxxxxxx_x_xxxxxxxx_xxxxxxxx\n")
    with open(base + "_final.txt", "w") as f:
        f.write("registers after the program (non-zero):\n")
        for i in range(32):
            if rf[i]: f.write(f"  ${i:<2d} (${NAMES[i]:<4s}) = 0x{rf[i]:08x} = {rf[i] if rf[i] < 2**31 else rf[i]-2**32}\n")
        f.write("data memory (written words):\n")
        for k in sorted(mem): f.write(f"  mem[{k*4:3d}] (word {k:2d}) = 0x{mem[k]:08x} = {mem[k]}\n")
        f.write(f"instructions executed: {len(trace)}\n")
    print(f"{fn}: {len(prog)} instructions, {len(trace)} executed")
