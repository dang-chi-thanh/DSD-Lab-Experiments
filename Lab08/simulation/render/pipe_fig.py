"""Draw the pipeline diagram (instructions x cycles) from a tb_top +trace log."""
import re, sys
sys.path.insert(0, '/home/claude/lab8/eda/pk/tools')
import rvgold
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle

def parse(path):
    rows = []
    for l in open(path):
        m = re.match(r"\s*(\d+) \| (\S+) \| (\S+) (\S+) \| (\S+) \| (\S+) \| (\S+) \|\s+(\d\d)\s+(\d\d)\s+(\d)\s+(\d)\s+(\d)\s+(\d)", l)
        if m:
            g = m.groups()
            rows.append(dict(c=int(g[0]), F=g[1], D=g[2], instr=g[3], E=g[4], M=g[5], W=g[6], FA=g[7], FB=g[8],
                             StF=g[9], StD=g[10], FlD=g[11], FlE=g[12]))
    return rows

def build(rows, prog):
    # instances: one per fetch (a stalled fetch is the same instance); flushed ones never reach Execute
    inst = []          # dict(pc, cells{cycle: text}, flushed)
    cur_f = None
    for i, r in enumerate(rows):
        c = r['c']
        stalled = i > 0 and rows[i - 1]['StF'] == '1'
        if not stalled:
            cur_f = dict(pc=int(r['F'], 16), cells={}, flushed=False)
            inst.append(cur_f)
        cur_f['cells'][c] = 'F' if not stalled else 'F*'
    # assign D/E/M/W by walking: each stage entry = the oldest not-yet-placed instance with that pc
    for st in ['D', 'E', 'M', 'W']:
        prev = {'D': 'F', 'E': 'D', 'M': 'E', 'W': 'M'}[st]
        for r in rows:
            c = r['c']
            if r[st].startswith('-'):
                continue
            pc = int(r[st], 16)
            # instance that was in the previous stage in cycle c-1 with this pc (or same stage if stalled in D)
            cand = [ins for ins in inst if ins['pc'] == pc and (c - 1) in ins['cells'] and
                    (ins['cells'][c - 1].startswith(prev) or (st == 'D' and ins['cells'][c - 1] == 'D'))]
            if cand:
                ins = cand[-1]
                txt = st
                if st == 'D' and ins['cells'][c - 1] == 'D':
                    txt = 'D*'
                if st == 'E':
                    fa, fb = r['FA'], r['FB']
                    add = []
                    if fa != '00': add.append('FA' + ('M' if fa == '10' else 'W'))
                    if fb != '00': add.append('FB' + ('M' if fb == '10' else 'W'))
                    if add: txt = 'E\n' + ' '.join(add)
                ins['cells'][c] = txt
    for ins in inst:
        ins['flushed'] = not any(v.startswith('E') for v in ins['cells'].values())
    return inst

def draw(path, hexfile, out, cmax=29, title=None):
    rows = [r for r in parse(path) if r['c'] <= cmax]
    prog = {i: int(l, 16) for i, l in enumerate(open(hexfile))}
    inst = build(rows, prog)
    n = len(inst)
    fig_w = 1.9 + cmax * 0.42
    fig, ax = plt.subplots(figsize=(fig_w, 0.27 * n + 0.8), dpi=200)
    ax.set_xlim(0, cmax)
    ax.set_ylim(n, -1)
    ax.axis('off')
    col = {'F': '#bbdefb', 'D': '#c8e6c9', 'E': '#fff59d', 'M': '#ffccbc', 'W': '#d1c4e9'}
    for c in range(1, cmax + 1):
        ax.text(c - 0.5, -0.5, str(c), ha='center', va='center', fontsize=6.5, color='#444')
    for k, ins in enumerate(inst):
        lab = '%02X %s' % (ins['pc'], rvgold.disasm(prog.get(ins['pc'] // 4, 0x13)))
        ax.text(-0.15, k + 0.5, lab, ha='right', va='center', fontsize=6.5, family='DejaVu Sans Mono',
                color='#999' if ins['flushed'] else '#111')
        for c, t in ins['cells'].items():
            if c > cmax: continue
            st = t[0]
            fc = '#e0e0e0' if ins['flushed'] else col[st]
            ax.add_patch(Rectangle((c - 1 + 0.03, k + 0.06), 0.94, 0.88, fc=fc, ec='#888', lw=0.4))
            tt = t.replace('F*', 'F*').replace('D*', 'S')
            ax.text(c - 0.5, k + 0.5, tt, ha='center', va='center', fontsize=5.2 if '\n' in tt else 6.5,
                    color='#777' if ins['flushed'] else '#111', linespacing=0.9)
        if ins['flushed']:
            cs = sorted(ins['cells'])
            ax.text(cs[-1] + 0.1, k + 0.5, 'flushed', ha='left', va='center', fontsize=6, color='#999', style='italic')
    if title:
        ax.set_title(title, fontsize=8, loc='left')
    fig.savefig(out, dpi=200, bbox_inches='tight', pad_inches=0.05)
    plt.close(fig)

if __name__ == '__main__':
    draw('/home/claude/lab8/res/B/out/trace_top_riscvtest.log', '/home/claude/lab8/eda/pk/tests/riscvtest.txt',
         '/home/claude/lab8/fig/ex15_pipeline.png', cmax=29)
    print('ok')
