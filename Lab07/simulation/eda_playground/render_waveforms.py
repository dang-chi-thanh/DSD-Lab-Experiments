#!/usr/bin/env python3
"""Draw digital waveforms from the VCD tables printed by ext/vcdsel.py (EDA Playground logs).

The values are exactly the ones in the log; only the drawing is done here.
Usage: python3 render_waveforms.py  (reads ../logs/exNN.log, writes wave_*.png next to this script)
"""
import os, re
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon

HERE = os.path.dirname(os.path.abspath(__file__))
LOGS = os.path.join(HERE, "..", "logs")


def read_table(log, which=0):
    """Return (names, rows) of the which-th '# time | ...' table in a log file."""
    lines = open(os.path.join(LOGS, log)).read().splitlines()
    tables, cur = [], None
    for ln in lines:
        if ln.startswith("# time |"):
            cur = ([c.strip() for c in ln[1:].split("|")], [])
            tables.append(cur)
            continue
        if cur is not None:
            m = re.match(r"^\s*(\d+)\s*\|(.*)$", ln)
            if m:
                vals = [v.strip() for v in m.group(2).split("|")]
                if all(v == "x" for v in vals) and m.group(1) == "0":
                    continue
                cur[1].append([int(m.group(1))] + vals)
            elif ln.strip() == "" or not ln.startswith(" "):
                cur = None
    names, rows = tables[which]
    return names, rows


def series(names, rows, sig):
    i = names.index(sig)
    out = []
    for r in rows:
        v = r[i]
        if not out or out[-1][1] != v:
            out.append((r[0], v))
    return out


def clock(t0, t1, period=10000, first_rise=0):
    out, t = [], first_rise - period
    while t < t1 + period:
        out.append((t, "1"))
        out.append((t + period // 2, "0"))
        t += period
    return [(max(a, t0), v) for a, v in out if a + period // 2 > t0 and a <= t1]


def esc(s):
    return s.replace("$", r"\$")


def short(v, width):
    if v in ("x", "X"):
        return "x"
    return v


def draw(fname, title, sigs, t0, t1, note, marks=(), period=10000, bus_labels=None, edge_lines=True):
    """sigs: list of (label, kind, data) with kind 'bit' or 'bus'; data = [(t, v), ...]."""
    n = len(sigs)
    fig_w = 15.0
    fig_h = 1.1 + 0.42 * n + 0.55
    fig, ax = plt.subplots(figsize=(fig_w, fig_h), dpi=130)
    ax.set_xlim(t0, t1)
    ax.set_ylim(-0.6, n * 1.0 + 0.65)
    ax.axis("off")
    lab_x = t0 - (t1 - t0) * 0.005
    if edge_lines:
        t = (t0 // period) * period
        while t <= t1:
            if t >= t0:
                ax.axvline(t, color="#c9d3e0", lw=0.6, zorder=0)
            t += period
    for k, (label, kind, data) in enumerate(sigs):
        y = (n - 1 - k) * 1.0 + 0.15
        ax.text(lab_x, y + 0.3, esc(label), ha="right", va="center", fontsize=8.5, family="DejaVu Sans Mono")
        pts = [(max(t, t0), v) for t, v in data if t <= t1]
        # keep the last value before t0
        before = [p for p in data if p[0] <= t0]
        if before:
            pts = [(t0, before[-1][1])] + [p for p in pts if p[0] > t0]
        pts = sorted(pts, key=lambda p: p[0])
        for j, (t, v) in enumerate(pts):
            te = pts[j + 1][0] if j + 1 < len(pts) else t1
            if te <= t:
                continue
            if kind == "bit":
                if v in ("x", "X", "z"):
                    ax.add_patch(Polygon([[t, y], [te, y], [te, y + 0.6], [t, y + 0.6]], closed=True,
                                         facecolor="#f6c9c9", edgecolor="#c0392b", lw=0.8, hatch="////"))
                    continue
                lvl = y + (0.6 if v == "1" else 0.0)
                ax.plot([t, te], [lvl, lvl], color="#1b5e20", lw=1.4)
                if j > 0 and pts[j - 1][1] in ("0", "1") and pts[j - 1][1] != v:
                    ax.plot([t, t], [y, y + 0.6], color="#1b5e20", lw=1.4)
            else:
                d = (t1 - t0) * 0.0025
                isx = v in ("x", "X") or ("x" in v.lower() and not re.fullmatch(r"[0-9a-fA-F]+", v))
                fc = "#f6c9c9" if isx else "#e8f1fb"
                ec = "#c0392b" if isx else "#1f4e79"
                poly = [[t + d, y], [te - d, y], [te, y + 0.3], [te - d, y + 0.6], [t + d, y + 0.6], [t, y + 0.3]]
                ax.add_patch(Polygon(poly, closed=True, facecolor=fc, edgecolor=ec, lw=0.9))
                txt = v
                if label == "cycle" and not isx:
                    txt = str(int(v, 16))
                width_px = (te - t) / (t1 - t0) * fig_w * 130 * 0.86
                if len(txt) * 7.6 > width_px:
                    txt = txt[-max(1, int(width_px // 7.6)):] if width_px > 14 else ""
                ax.text((t + te) / 2, y + 0.3, txt, ha="center", va="center", fontsize=7.2,
                        family="DejaVu Sans Mono", color="#7b1d1d" if isx else "#0d2b4a")
    last_end, lift = None, 0.0
    px = (t1 - t0) / (fig_w * 130 * 0.86)          # time units per pixel
    for (t, txt, color) in marks:
        ax.axvline(t, color=color, lw=1.1, ls="--", alpha=0.55, zorder=1)
        half = (len(txt) * 7.0 + 12) / 2 * px
        lift = 0.42 if (last_end is not None and t - half < last_end and lift == 0.0) else 0.0
        last_end = t + half
        ax.text(t, n * 1.0 + 0.05 + lift, esc(txt), ha="center", va="bottom", fontsize=8, color=color,
                bbox=dict(boxstyle="round,pad=0.2", fc="white", ec=color, lw=0.8))
    # time axis
    t = (t0 // period) * period
    while t <= t1:
        if t0 <= t < t1:
            ax.text(t, -0.45, f"{t/1000:g}", ha="center", va="center", fontsize=7, color="#555")
        t += period
    ax.text(t1, -0.45, " ns", ha="left", va="center", fontsize=7, color="#555")
    fig.suptitle(esc(title), x=0.01, ha="left", fontsize=11, fontweight="bold", y=0.995)
    fig.text(0.01, 0.005, note, fontsize=7.5, color="#444", ha="left", va="bottom")
    plt.subplots_adjust(left=0.13, right=0.985, top=1 - 0.45 / fig_h, bottom=0.30 / fig_h)
    out = os.path.join(HERE, fname)
    fig.savefig(out)
    plt.close(fig)
    print("wrote", out)


NOTE = ("Drawn from the VCD values that ext/vcdsel.py printed in the EDA Playground log "
        "(Icarus Verilog 12.0, playground edaplayground.com/x/9cVP); values are copied, not edited.")


def bits(names, rows, sigs, kinds=None):
    out = []
    for s in sigs:
        lab = s.split(".")[-1]
        data = series(names, rows, s)
        kind = "bit" if all(v in ("0", "1", "x") for _, v in data) else "bus"
        if kinds and lab in kinds:
            kind = kinds[lab]
        out.append((lab, kind, data))
    return out


def main():
    # Ex 1 - tb_flops
    nm, rw = read_table("ex01.log")
    s = bits(nm, rw, ["clk", "reset", "en", "clear", "d", "q_r", "q_en", "q_rc", "q_enc"])
    marks = [(5000, "reset", "#7f8c8d"), (15000, "load", "#2e86c1"), (25000, "stall", "#2e86c1"),
             (35000, "flush", "#2e86c1"), (45000, "load", "#2e86c1"), (55000, "stall+clr", "#c0392b"),
             (61000, "async rst", "#7f8c8d")]
    draw("wave_ex1_flops.png", "Ex 1 - logs/tb_flops.vcd: flopr (q_r), flopenr (q_en), floprc (q_rc), flopenrc (q_enc)",
         s, 0, 66000, NOTE, marks)

    # Ex 3 - regfile, write in the first half of the cycle
    nm, rw = read_table("ex03.log")
    s = bits(nm, rw, ["clk", "we3", "a1", "a3", "wd3", "rd1"])
    draw("wave_ex3_regfile.png", "Ex 3 - logs/tb_regfile.vcd: write $9 on the falling edge, rd1 changes in the same cycle",
         s, 350000, 372000, NOTE, [(365000, "falling edge 365 ns: rd1 = cafef00d at once (0 ps)", "#c0392b")],
         period=5000)

    # Ex 4 - controller
    nm, rw = read_table("ex04.log")
    s = bits(nm, rw, ["clk", "opD", "FlushE", "RegWriteE", "RegWriteM", "RegWriteW", "MemtoRegE", "MemtoRegW", "ALUControlE"],
             kinds={"ALUControlE": "bus", "opD": "bus"})
    marks = [(16000, "lw in D (op 23)", "#2e86c1"), (25000, "lw in E", "#2e86c1"), (35000, "lw in M", "#2e86c1"),
             (45000, "lw in W", "#2e86c1"), (66000, "FlushE", "#c0392b")]
    draw("wave_ex4_controller.png", "Ex 4 - sim/tb_controller.vcd: RegWrite and MemtoReg of lw move E -> M -> W",
         s, 0, 110000, NOTE, marks)

    # Ex 5 - fetch
    nm, rw = read_table("ex05.log")
    s = bits(nm, rw, ["clk", "reset", "PCF", "InstrF", "PCPlus4F"])
    draw("wave_ex5_fetch.png", "Ex 5 - sim/lab05/wave.vcd: InstrF changes together with PCF (combinational imem read)",
         s, 0, 80000, NOTE, [(30000, "first rising edge after reset", "#2e86c1")])

    # Ex 6 - decode (rows at the rising edges; clk is the 10 ns testbench clock)
    nm, rw = read_table("ex06.log")
    s = [("clk", "bit", clock(0, 150000))] + bits(nm, rw, ["InstrF", "InstrD", "rsD", "rtD", "rdD", "RD1D", "RD2D", "SignImmD"],
                                                 kinds={"rsD": "bus", "rtD": "bus", "rdD": "bus"})
    draw("wave_ex6_decode.png", "Ex 6 - sim/lab06/wave.vcd: fields of InstrD and register-file outputs",
         s, 20000, 140000, NOTE, [(30000, "add $8,$1,$2", "#2e86c1"), (80000, "addi $13,$2,-20", "#2e86c1"),
                                  (90000, "lw $14,8($7)", "#2e86c1")])

    # Ex 7 - execute
    nm, rw = read_table("ex07.log")
    s = [("clk", "bit", clock(0, 160000))] + bits(nm, rw, ["InstrD", "ALUSrcE", "RegDstE", "SignImmE", "SrcBE", "ALUOutE", "WriteRegE"],
                                                 kinds={"WriteRegE": "bus"})
    draw("wave_ex7_execute.png", "Ex 7 - sim/lab07/wave.vcd: addi $13,$2,-20 in Execute: ALUSrcE = 1, SrcBE = SignImmE = ffffffec",
         s, 30000, 140000, NOTE, [(90000, "addi $13 in E", "#c0392b")])

    # Ex 8 - Lab 8 processor on forward.asm (no forwarding yet)
    nm, rw = read_table("ex08.log")
    s = [("clk", "bit", clock(20000, 125000))] + bits(nm, rw, ["tb_lab.cycle", "dp.InstrD", "dp.rsE", "dp.RD1E", "dp.ALUOutM", "dp.ResultW", "WriteRegW"],
                                                     kinds={"cycle": "bus", "rsE": "bus", "WriteRegW": "bus"})
    draw("wave_ex8_forward_fail.png", "Ex 8 - sim/forward/wave.vcd: without forwarding, add $3,$1,$2 reads $1 before it is written (RD1E = x)",
         s, 20000, 125000, NOTE, [(50000, "cycle 4: $1 = 5 only in M", "#c0392b")])

    # Ex 9 - forwarding
    nm, rw = read_table("ex09.log")
    s = [("clk", "bit", clock(30000, 125000))] + bits(nm, rw, ["tb_lab.cycle", "dp.InstrD", "h.ForwardAE", "h.ForwardBE", "dp.SrcAE", "dp.ALUOutM", "dp.ResultW"],
                                                     kinds={"cycle": "bus", "ForwardAE": "bus", "ForwardBE": "bus"})
    draw("wave_ex9_forward.png", "Ex 9 - sim/forward/wave.vcd: ForwardAE = 2 -> SrcAE = ALUOutM, ForwardAE = 1 -> SrcAE = ResultW",
         s, 30000, 125000, NOTE, [(50000, "cycle 4: FAE=2, SrcAE=ALUOutM=5", "#c0392b"),
                                  (60000, "cycle 5: FAE=1, SrcAE=ResultW=5", "#8e44ad")])

    # Ex 10 - load-use stall
    nm, rw = read_table("ex10.log")
    s = [("clk", "bit", clock(70000, 135000))] + bits(nm, rw, ["tb_lab.cycle", "PCF", "dp.InstrD", "h.StallF", "h.StallD", "h.FlushE", "c.MemtoRegE", "h.ForwardAE", "h.ForwardBE"],
                                                     kinds={"cycle": "bus", "ForwardAE": "bus", "ForwardBE": "bus"})
    draw("wave_ex10_stall.png", "Ex 10 - sim/loaduse/wave.vcd: lw $4,0($1) then add $5,$4,$4: one stall, PCF and InstrD held, bubble in E",
         s, 70000, 135000, NOTE, [(90000, "cycle 8: lwstall", "#c0392b"), (100000, "cycle 9: bubble in E", "#8e44ad")])

    # Ex 11 - branch (Figures 11.5 and 11.6)
    nm, rw = read_table("ex11.log")
    s = [("clk", "bit", clock(70000, 235000))] + bits(nm, rw, ["tb_lab.cycle", "PCF", "dp.InstrD", "h.StallD", "h.FlushD", "h.FlushE", "h.ForwardAD", "h.ForwardBD", "EqualD", "PCSrcD", "dp.SrcAD", "dp.SrcBD"],
                                                     kinds={"cycle": "bus"})
    draw("wave_ex11_branch.png", "Ex 11 - sim/mipstest/wave.vcd: branch stalls (cycles 8, 11), taken beq (cycle 12), j (cycles 19, 22)",
         s, 70000, 235000, NOTE, [(90000, "beq $5,$7: stall", "#c0392b"), (120000, "beq $4,$0: stall", "#c0392b"),
                                  (130000, "taken: FlushD", "#8e44ad"), (200000, "j: FlushD", "#8e44ad")])


if __name__ == "__main__":
    main()
