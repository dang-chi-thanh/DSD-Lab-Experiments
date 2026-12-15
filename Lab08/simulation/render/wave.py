"""wave.py - draw labelled digital waveforms (GTKWave style, light) from a VCD file."""
import re
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def parse_vcd(path):
    toks = open(path).read()
    hdr, body = toks.split("$enddefinitions", 1)
    body = body.split("$end", 1)[1]
    t = hdr.split()
    stack, sigs, i = [], {}, 0
    unit = 1.0
    while i < len(t):
        j = t.index("$end", i)
        b = t[i:j + 1]
        if b[0] == "$scope":
            stack.append(b[2])
        elif b[0] == "$upscope":
            stack.pop()
        elif b[0] == "$var":
            full = ".".join(stack + [b[4]])
            sigs.setdefault(full, (b[3], int(b[2])))
        elif b[0] == "$timescale":
            m = re.match(r"(\d+)(\w+)", "".join(b[1:-1]))
            unit = int(m.group(1)) * {"s": 1e9, "ms": 1e6, "us": 1e3, "ns": 1, "ps": 1e-3, "fs": 1e-6}[m.group(2)]
        i = j + 1
    ch = {}
    now = 0.0
    for line in body.splitlines():
        s = line.strip()
        if not s or s.startswith("$"):
            continue
        if s[0] == "#":
            now = int(s[1:]) * unit
        elif s[0] in "bB":
            v, k = s[1:].split()
            ch.setdefault(k, []).append((now, v))
        elif s[0] in "rR":
            continue
        else:
            ch.setdefault(s[1:], []).append((now, s[0]))
    return sigs, ch

def find(sigs, name):
    if name in sigs:
        return name
    c = [k for k in sigs if k.endswith("." + name)]
    c.sort(key=lambda k: k.count("."))
    if not c:
        raise KeyError(name)
    return c[0]

def fmt_val(v, width, radix):
    if any(ch in v.lower() for ch in "xz"):
        return "x" if "x" in v.lower() else "z"
    n = int(v, 2)
    if callable(radix):
        return radix(n)
    if radix == "dec":
        return str(n)
    if radix == "sdec":
        return str(n - (1 << width) if n >> (width - 1) else n)
    if radix == "bin":
        return format(n, "0%db" % width)
    return format(n, "0%dX" % ((width + 3) // 4))

def draw(vcd, rows, t0, t1, out, title=None, cycles=None, marks=(), spans=(), width=11.0,
         rowh=0.36, namew=1.7, fontsize=7.5, clk_edges=True, cycle_name="cycle"):
    """rows: list of (label, signal, radix) ; radix: hex/dec/sdec/bin/callable ; 1-bit signals drawn as lines.
    cycles: (t_first_cycle_start, period, first_number) -> cycle numbers on top.
    marks: list of (time, text, color) vertical lines.  spans: list of (ta, tb, color) shaded areas."""
    sigs, ch = parse_vcd(vcd)
    n = len(rows)
    top = (0.45 if cycles else 0.15) + (0.3 if marks else 0)
    fig_h = rowh * n + top + 0.35 + (0.25 if title else 0)
    fig = plt.figure(figsize=(width, fig_h), dpi=200)
    ax = fig.add_axes([namew / width, 0.3 / fig_h, 1 - namew / width - 0.1 / width, (rowh * n) / fig_h])
    ax.set_xlim(t0, t1)
    ax.set_ylim(0, n)
    ax.invert_yaxis()
    ax.set_yticks([])
    for sp in ["top", "right", "left"]:
        ax.spines[sp].set_visible(False)
    ax.tick_params(axis="x", labelsize=fontsize - 0.5)
    ax.set_xlabel("time (ns)", fontsize=fontsize, labelpad=1)
    for (ta, tb, col) in spans:
        ax.axvspan(ta, tb, color=col, alpha=0.18, lw=0)
    if cycles:
        cs, per, c0 = cycles
        k = 0
        while cs + k * per < t1:
            a = cs + k * per
            if a + per > t0:
                ax.axvline(a, color="#c8c8c8", lw=0.5, zorder=0)
                xm = max(a, t0) + (min(a + per, t1) - max(a, t0)) / 2
                if min(a + per, t1) - max(a, t0) > per * 0.45:
                    ax.text(xm, -0.12, str(c0 + k), ha="center", va="bottom", fontsize=fontsize - 0.5, color="#555")
            k += 1
        ax.text(t0, -0.55, cycle_name, ha="left", va="bottom", fontsize=fontsize - 0.5, color="#555")
    for r, row in enumerate(rows):
        label, name = row[0], row[1]
        radix = row[2] if len(row) > 2 else "hex"
        full = find(sigs, name)
        sid, w = sigs[full]
        ev = ch.get(sid, [])
        y0, y1 = r + 0.18, r + 0.82
        ax.text(t0 - (t1 - t0) * 0.008, r + 0.5, label, ha="right", va="center", fontsize=fontsize,
                family="DejaVu Sans Mono", clip_on=False)
        ax.axhline(r + 1, color="#eeeeee", lw=0.4, zorder=0)
        segs = []
        cur = None
        for (tt, v) in ev:
            if tt <= t0:
                cur = v
                continue
            if tt >= t1:
                break
            segs.append((t0 if not segs else segs[-1][1], tt, cur))
            cur = v
        start = segs[-1][1] if segs else t0
        segs.append((start, t1, cur))
        # merge from the first point
        if w == 1 and not callable(radix) and radix != "bus":
            for (a, b, v) in segs:
                if v is None:
                    continue
                if v in "xXzZ":
                    ax.fill_between([a, b], y0, y1, color="#e05555", alpha=0.35, lw=0)
                    continue
                y = y0 if v == "1" else y1
                ax.plot([a, b], [y, y], color="#1f5fbf", lw=1.0)
            for (a, b, v), (a2, b2, v2) in zip(segs, segs[1:]):
                if v in ("0", "1") and v2 in ("0", "1") and v != v2:
                    ax.plot([a2, a2], [y0, y1], color="#1f5fbf", lw=1.0)
        else:
            d = (t1 - t0) * 0.0025
            for (a, b, v) in segs:
                if v is None:
                    continue
                s = fmt_val(v, w, radix)
                col = "#e05555" if s in ("x", "z") else "#1f7a3a"
                xs = [a, a + d, b - d, b, b - d, a + d, a]
                ys = [(y0 + y1) / 2, y0, y0, (y0 + y1) / 2, y1, y1, (y0 + y1) / 2]
                ax.plot(xs, ys, color=col, lw=0.8)
                if s in ("x", "z"):
                    ax.fill(xs, ys, color="#e05555", alpha=0.25, lw=0)
                # text if it fits
                span_pts = (b - a) / (t1 - t0) * (width - namew) * 72
                if len(s) * fontsize * 0.62 > span_pts - 3:
                    # try shortening
                    s2 = s.lstrip("0") or "0"
                    if len(s2) * fontsize * 0.62 <= span_pts - 3:
                        s = s2
                    else:
                        continue
                ax.text((a + b) / 2, (y0 + y1) / 2, s, ha="center", va="center", fontsize=fontsize - 0.5,
                        family="DejaVu Sans Mono", color="#111", zorder=3,
                        bbox=dict(boxstyle="square,pad=0.05", fc="white", ec="none", alpha=0.85))
    for (tm, txt, col) in marks:
        ax.axvline(tm, color=col, lw=0.9, ls="--", zorder=1, alpha=0.8)
        ax.text(tm, -(0.95 if cycles else 0.12), txt, color=col, fontsize=fontsize - 0.5, ha="center", va="bottom",
                clip_on=False, bbox=dict(boxstyle="round,pad=0.15", fc="white", ec=col, lw=0.5))
    if title:
        fig.text(0.01, 1 - 0.05 / fig_h, title, fontsize=fontsize + 1, va="top", ha="left", weight="bold")
    fig.savefig(out, dpi=200, bbox_inches="tight", pad_inches=0.08)
    plt.close(fig)
