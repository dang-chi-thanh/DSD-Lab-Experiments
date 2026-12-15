import sys
from PIL import Image
# usage: decode_px.py img.png out.bin B Wc regionW
im = Image.open(sys.argv[1]).convert('RGB')
B = int(sys.argv[3]); Wc = int(sys.argv[4]); RW = float(sys.argv[5])
s = im.size[0] / RW
cells = []
rows = int(im.size[1] / (B * s))
for cy in range(rows):
    for cx in range(Wc):
        cells.extend(im.getpixel((int((cx + 0.5) * B * s), int((cy + 0.5) * B * s))))
n = cells[0] << 16 | cells[1] << 8 | cells[2]
data = bytes(cells[3:3 + n])
open(sys.argv[2], 'wb').write(data)
print("scale", s, "bytes", n, "got", len(data))
