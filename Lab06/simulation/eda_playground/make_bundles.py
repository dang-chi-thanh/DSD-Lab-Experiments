#!/usr/bin/env python3
"""make_bundles.py - pack the Lab 6 code pack (+ ext_jal + edap.sh) into two shell archives for EDA Playground
   (every uploaded file must be < 100 000 characters).  usage: python3 make_bundles.py <tree with lab/>
   the tree: lab/{src,tb,fpga,bug,prog,run_lab.sh} of the code pack + lab/ext_jal/{src,fpga,tb,bug,prog} + lab/edap.sh"""
import os, sys
root = sys.argv[1]
items = []
for d, _, fs in sorted(os.walk(root)):
    rel = os.path.relpath(d, root)
    for f in sorted(fs):
        t = open(os.path.join(d, f)).read()
        items.append((rel, f, t if t.endswith("\n") else t + "\n"))
parts = {"a": [], "b": []}
for it in items:
    parts["b" if it[0].startswith(("lab/prog", "lab/ext_jal")) else "a"].append(it)
for n, part in parts.items():
    out = ["#!/bin/bash", f"# bundle_{n}.txt - Lab 6 code pack + Lab Exercise 12 (jal), part {'ab'.index(n)+1}/2 (shell archive)"]
    dirs = set()
    for rel, f, t in part:
        if rel not in dirs: out.append(f"mkdir -p '{rel}'"); dirs.add(rel)
        out.append(f"cat > '{os.path.join(rel, f)}' <<'__EOF_LAB6__'\n{t}__EOF_LAB6__")
    if n == "a": out.append("mkdir -p lab/sim; chmod +x lab/run_lab.sh lab/edap.sh")
    open(f"bundle_{n}.txt", "w").write("\n".join(out) + "\n")
    print(f"bundle_{n}.txt", len("\n".join(out)) + 1, "characters")
