#!/usr/bin/env python3
"""vcdsel.py - print selected signals of a VCD file as a compact table (one row per time with a change)
   usage: python3 ext/vcdsel.py file.vcd t0 t1 sig [sig ...]     (sig = name or scope.name, last match wins)"""
import sys
f, t0, t1, want = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4:]
ids, scope, ts = {}, [], ''
lines = open(f).read().split('\n'); i = 0
while i < len(lines):
    w = lines[i].split()
    if not w: i += 1; continue
    if w[0] == '$timescale':
        j = i; txt = ''
        while '$end' not in lines[j]: txt += lines[j]; j += 1
        txt += lines[j]; ts = txt.replace('$timescale', '').replace('$end', '').strip(); i = j + 1; continue
    if w[0] == '$scope': scope.append(w[2])
    elif w[0] == '$upscope': scope.pop()
    elif w[0] == '$var': ids.setdefault(w[3], []).append(('.'.join(scope + [w[4]]), int(w[2])))
    elif w[0] == '$enddefinitions': i += 1; break
    i += 1
sel = []
for s in want:
    m = [(c, full, wd) for c, v in ids.items() for full, wd in v if full == s or full.endswith('.' + s)]
    if not m: print(f'# {s}: not found'); continue
    m.sort(key=lambda x: len(x[1])); sel.append((s, m[0][0], m[0][2]))
print(f'# {f}  timescale {ts}  window {t0}..{t1}')
print('# time | ' + ' | '.join(s for s, _, _ in sel))
cur = {c: 'x' for _, c, _ in sel}; codes = {c for _, c, _ in sel}
def fmt(v, wd):
    if wd == 1 or any(ch in v for ch in 'xz'): return v
    return f'{int(v, 2):0{(wd + 3) // 4}x}'
t = 0; last = None
def dump():
    global last
    row = ' | '.join(fmt(cur[c], wd) for _, c, wd in sel)
    if t0 <= t <= t1 and row != last: print(f'{t:>8} | {row}'); last = row
for ln in lines[i:]:
    if not ln: continue
    if ln[0] == '#': dump(); t = int(ln[1:]); continue
    if ln[0] in 'bBrR':
        v, c = ln[1:].split()
        if c in codes: cur[c] = v
    elif ln[0] in '01xzXZ':
        if ln[1:] in codes: cur[ln[1:]] = ln[0].lower()
dump()
