#!/usr/bin/env python3
"""pad64.py in.hex out.hex : pad a program to 64 words with nops (0x00000013) for imem_rom"""
import sys
w = [l.strip() for l in open(sys.argv[1]) if l.strip()]
if len(w) > 64: raise SystemExit("program longer than 64 words")
open(sys.argv[2], "w").write("\n".join(w + ["00000013"] * (64 - len(w))) + "\n")
