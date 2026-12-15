#!/usr/bin/env python3
"""rand_test.py - constrained-random testing of the pipelined processor (Lab Exercise 16)

usage:  python3 tools/rand_test.py [N] [DUT]       default N = 200, DUT = top

Each program uses only six registers (x1..x6), so that read-after-write hazards are frequent,
and mixes (up to the 64-word instruction memory) ALU instructions, loads and stores to eight data words, and forward branches and
jumps (no loops, so every program terminates).  Every program is run on the golden model
(rvgold.py) and on the RTL (tb_top), which compares every register write and every store
together with its clock cycle.
"""
import random, subprocess, sys, os
sys.path.insert(0, os.path.dirname(__file__))
import rvgold

def gen(seed, size=52):
    rnd = random.Random(seed)
    regs = ["x%d" % i for i in range(1, 7)]
    p = ["addi %s, x0, %d" % (r, rnd.randint(-50, 50)) for r in regs]
    for a in range(0, 32, 4):                                  # initialise data words 0..28
        p.append("sw %s, %d(x0)" % (rnd.choice(regs), a))
    lab = 0
    while sum(1 for l in p if not l.endswith(':')) < size:
        k = rnd.random()
        rd, rs1, rs2 = rnd.choice(regs), rnd.choice(regs), rnd.choice(regs)
        if k < 0.40:
            p.append("%s %s, %s, %s" % (rnd.choice(["add", "sub", "and", "or", "slt"]), rd, rs1, rs2))
        elif k < 0.60:
            p.append("%s %s, %s, %d" % (rnd.choice(["addi", "andi", "ori", "slti"]), rd, rs1, rnd.randint(-64, 63)))
        elif k < 0.75:
            p.append("lw %s, %d(x0)" % (rd, 4 * rnd.randint(0, 7)))
        elif k < 0.85:
            p.append("sw %s, %d(x0)" % (rs2, 4 * rnd.randint(0, 7)))
        elif k < 0.95:                                         # forward branch over 0..2 instructions
            p.append("beq %s, %s, L%d" % (rs1, rs2, lab))
            for _ in range(rnd.randint(0, 2)):
                p.append("addi %s, %s, %d" % (rnd.choice(regs), rnd.choice(regs), rnd.randint(-9, 9)))
            p.append("L%d:" % lab); lab += 1
        else:                                                  # forward jump
            p.append("jal %s, L%d" % (rnd.choice(regs + ["x0"]), lab))
            p.append("addi %s, x0, 111" % rnd.choice(regs))
            p.append("L%d:" % lab); lab += 1
    for a in range(0, 24, 4):                                  # make the final state visible
        p.append("sw x%d, %d(x0)" % (a // 4 + 1, 32 + a))
    p.append("done: beq x0, x0, done")
    return "\n".join(p) + "\n"

if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 200
    dut = sys.argv[2] if len(sys.argv) > 2 else "top"
    tb = "sim/tb_top" if dut == "top" else "sim/tb_" + dut.replace("_top", "")
    npass = nfail = ninstr = ncyc = nst = nfl = 0
    for seed in range(N):
        d = "sim/rand/r%03d" % seed
        os.makedirs(d, exist_ok=True)
        open(d + "/prog.s", "w").write(gen(seed))
        subprocess.run(["sh", "tools/asm.sh", d + "/prog.s", d + "/prog.hex"], check=True,
                       stderr=subprocess.DEVNULL)
        if len(open(d + "/prog.hex").read().split()) > 64:
            raise SystemExit("program too long for the 64-word instruction memory")
        r = rvgold.run(rvgold.load_hex(d + "/prog.hex"))
        with open(d + "/expected.tv", "w") as f:
            for t, c, a, b in r["events"]: f.write("%d_%08X_%08X_%08X\n" % (t, c, a, b))
        ninstr += r["n"]; ncyc += r["cycles"]; nst += r["stalls"]; nfl += r["flushes"]
        out = subprocess.run(["vvp", "-n", tb, "+dir=" + d], stdout=subprocess.PIPE, stderr=subprocess.PIPE, universal_newlines=True).stdout
        if "PASS" in out: npass += 1
        else:
            nfail += 1
            print("FAIL seed %d" % seed); print(out)
    print("random: %d PASS, %d FAIL  | %d instructions, %d cycles, %d stalls, %d flush bubbles, avg CPI %.3f"
          % (npass, nfail, ninstr, ncyc, nst, nfl, (ncyc - 4 * N) / ninstr))
