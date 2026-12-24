"""The Shathili Mushaf's word boxes (assets/mushafs/shathili/boxes.bin, made by tool/make_shathili_boxes.py in the
scans' pixels, 1488 x 2207) moved to the pages inside the app (tool/make_shathili_pages.sh): pages 3-606 cut to the
text (x 48-1441, y 49-2161) then 1000 wide; pages 1 and 2 whole, 1000 wide, 16 px of white above. The same file, its
size 1000 x 1516. Run once after make_shathili_boxes.py (boxes already moved are refused).

  python tool/shathili_boxes_1000.py [boxes.bin]
"""
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
path = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "assets/mushafs/shathili/boxes.bin"
b = bytearray(path.read_bytes())
assert b[:4] == b"TQBX"
w, h = struct.unpack_from("<HH", b, 6)
if (w, h) != (1488, 2207):
    sys.exit(f"{path}: {w} x {h}, not the scans' pixels (moved already?)")
W, H = 1000, 1516
count = struct.unpack_from("<I", b, 16)[0]


def x_of(page, x):
    return round((x - 48) * 1000 / 1393) if page > 2 else round(x * 1000 / 1488)


def y_of(page, y):
    return round((y - 49) * 1000 / 1393) if page > 2 else round(y * 1000 / 1488) + 16


for i in range(count):
    o = 20 + i * 24
    page = struct.unpack_from("<H", b, o + 4)[0]
    v = struct.unpack_from("<8H", b, o + 8)  # tap x0 x1 y0 y1, ink x0 x1 y0 y1
    n = [x_of(page, v[0]), x_of(page, v[1]), y_of(page, v[2]), y_of(page, v[3]),
         x_of(page, v[4]), x_of(page, v[5]), y_of(page, v[6]), y_of(page, v[7])]
    # the first line's tap boxes reach into the frame (cut off): stopped at the page's edge; no ink is there
    n = [min(max(x, 0), W if k in (0, 1, 4, 5) else H) for k, x in enumerate(n)]
    struct.pack_into("<8H", b, o + 8, *n)
struct.pack_into("<HH", b, 6, W, H)
path.write_bytes(b)
print(f"{count} words moved to {W} x {H}")
