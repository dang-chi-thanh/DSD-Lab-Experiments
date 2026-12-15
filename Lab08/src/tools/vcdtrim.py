#!/usr/bin/env python3
"""vcdtrim.py in.vcd out.vcd [depth] [keep1,keep2,...] [tmax_ns]
Keeps the variables declared at scope depth <= depth (1 = testbench), plus any variable whose
name is in the keep list, and the value changes up to tmax_ns (0 = all). Python 3.6."""
import sys, re

def main():
    src, dst = sys.argv[1], sys.argv[2]
    depth = int(sys.argv[3]) if len(sys.argv) > 3 else 99
    keep = set(sys.argv[4].split(",")) if len(sys.argv) > 4 and sys.argv[4] not in ("", "-") else set()
    tmax_ns = float(sys.argv[5]) if len(sys.argv) > 5 else 0.0
    text = open(src).read()
    hdr, body = text.split("$enddefinitions", 1)
    body = body.split("$end", 1)[1]
    toks = hdr.split()
    out, stack, ids, i = [], [], set(), 0
    unit = 1e-12
    while i < len(toks):
        t = toks[i]
        j = toks.index("$end", i)
        blk = toks[i:j + 1]
        if t == "$scope":
            stack.append(blk[2]); out.append(" ".join(blk))
        elif t == "$upscope":
            stack.pop(); out.append(" ".join(blk))
        elif t == "$var":
            name = blk[4]
            if len(stack) <= depth or name in keep:
                ids.add(blk[3]); out.append(" ".join(blk))
        elif t == "$timescale":
            out.append(" ".join(blk))
            m = re.match(r"(\d+)\s*(s|ms|us|ns|ps|fs)", " ".join(blk[1:-1]))
            if m:
                unit = int(m.group(1)) * {"s": 1, "ms": 1e-3, "us": 1e-6, "ns": 1e-9, "ps": 1e-12, "fs": 1e-15}[m.group(2)]
        elif t in ("$date", "$version", "$comment"):
            pass
        else:
            out.append(" ".join(blk))
        i = j + 1
    out.append("$enddefinitions $end")
    tlim = tmax_ns * 1e-9 / unit if tmax_ns > 0 else None
    pend_t = None
    for line in body.splitlines():
        s = line.strip()
        if not s:
            continue
        if s[0] == "#":
            tv = int(s[1:])
            if tlim is not None and tv > tlim:
                break
            pend_t = s
            continue
        if s[0] == "$":
            if s.startswith("$dumpvars") or s.startswith("$end"):
                continue
            continue
        if s[0] in "bBrR":
            parts = s.split()
            if len(parts) < 2 or parts[1] not in ids:
                continue
        else:
            if s[1:] not in ids:
                continue
        if pend_t is not None:
            out.append(pend_t); pend_t = None
        out.append(s)
    open(dst, "w").write("\n".join(out) + "\n")

if __name__ == "__main__":
    main()
