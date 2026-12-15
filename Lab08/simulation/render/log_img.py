"""Render a simulation log as an image (EDA Playground style log panel)."""
import os
from PIL import Image, ImageDraw, ImageFont

FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FONTB = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"
LOGS = "/home/claude/lab8/res/B/out/"
OUT = "/home/claude/lab8/fig/log/"

def render(lines, out, title, size=22, maxw=118):
    f = ImageFont.truetype(FONT, size)
    fb = ImageFont.truetype(FONTB, size)
    lines = [l.rstrip("\n")[:maxw] for l in lines]
    cw = f.getbbox("M")[2]
    lh = int(size * 1.32)
    W = max(60, max([len(l) for l in lines] + [len(title)])) * cw + 64
    H = lh * (len(lines) + 1) + 46
    im = Image.new("RGB", (W, H), "#ffffff")
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, W - 1, lh + 16], fill="#e8eef7")
    d.text((20, 8), title, font=fb, fill="#1a3d6d")
    y = lh + 28
    for l in lines:
        col = "#111111"
        if l.lstrip().startswith("PASS") or " PASS" in l[:12]:
            col = "#1b7a2e"
        if l.lstrip().startswith(("FAIL", "ERROR", "TIMEOUT")) or "FAIL tb_" in l:
            col = "#c62828"
        d.text((20, y), l, font=f, fill=col)
        y += lh
    d.rectangle([0, 0, W - 1, H - 1], outline="#9aa9bd", width=2)
    im.save(out)

def log(name, title=None, keep=None, head=None, tail=None, drop_warn=True):
    path = name if os.path.isabs(name) else LOGS + name
    L = open(path).read().splitlines()
    if drop_warn:
        L = [l for l in L if not l.startswith("WARNING:")]
    if keep:
        L = [l for l in L if keep(l)]
    if head:
        L = L[:head] + (["..."] if len(L) > head else [])
    if tail:
        L = L[-tail:]
    os.makedirs(OUT, exist_ok=True)
    out = OUT + os.path.basename(name).rsplit(".", 1)[0] + ".png"
    render(L, out, title or ("EDA Playground (Icarus Verilog 12.0): " + os.path.basename(name)))
    return out
