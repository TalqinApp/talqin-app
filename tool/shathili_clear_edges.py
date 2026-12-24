"""The Shathili Mushaf's pages inside the app (tool/make_shathili_pages.sh): the bits of the scans' frame left at their
edges, taken away. A page is cut to the text inside the frame's lines, and on some pages a piece of the inner line
stays at the very edge (2 or 3 pixels wide). Only marks that lie wholly in the outer 12 pixels of a side, touch its
outermost 3, and touch no word's ink (assets/mushafs/shathili/boxes.bin) are made white: a letter, an ayah's sign or a
surah's title that only reaches into that band is kept whole. Then each page is compared with what it was: nothing
else may differ. Pages 1 and 2 (whole, in their own frame) are left as they are. Needs numpy and Pillow.

  python tool/shathili_clear_edges.py [pages folder] [boxes.bin]
"""
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
pages = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "assets/mushafs/shathili/pages"
boxes = Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT / "assets/mushafs/shathili/boxes.bin"
BAND, EDGE = 12, 3

b = boxes.read_bytes()
assert b[:4] == b"TQBX" and struct.unpack_from("<HH", b, 6) == (1000, 1516), "boxes not at the app's pages' size"
inks = {}
for i in range(struct.unpack_from("<I", b, 16)[0]):
    o = 20 + i * 24
    page = struct.unpack_from("<H", b, o + 4)[0]
    x0, x1, y0, y1 = struct.unpack_from("<8H", b, o + 8)[4:]
    inks.setdefault(page, []).append((x0 - 1, x1 + 1, y0 - 1, y1 + 1))


def marks(ink, words):
    """The marks to take away from [ink] (True: not white), a band of the page turned so its outer side is column 0."""
    h, w = ink.shape
    seen = np.zeros_like(ink)
    out = np.zeros_like(ink)
    for y0 in range(h):
        for x0 in range(EDGE):
            if not ink[y0, x0] or seen[y0, x0]:
                continue
            todo, part = [(y0, x0)], []
            seen[y0, x0] = True
            while todo:
                y, x = todo.pop()
                part.append((y, x))
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        yy, xx = y + dy, x + dx
                        if 0 <= yy < h and 0 <= xx < w and ink[yy, xx] and not seen[yy, xx]:
                            seen[yy, xx] = True
                            todo.append((yy, xx))
            if any(x == w - 1 for _, x in part):
                continue  # it goes on past the band: part of something inside
            if any(words[y, x] for y, x in part):
                continue  # a word's
            for y, x in part:
                out[y, x] = True
    return out


changed = 0
for n in range(3, 607):
    path = pages / f"page{n:03d}.webp"
    img = np.array(Image.open(path).convert("L"))
    h, w = img.shape
    words = np.zeros((h, w), bool)
    for x0, x1, y0, y1 in inks.get(n, []):
        words[max(y0, 0):y1 + 1, max(x0, 0):x1 + 1] = True
    ink = img < 250
    gone = np.zeros((h, w), bool)
    # each side, turned so its outer edge is the band's first column
    gone[:, :BAND] |= marks(ink[:, :BAND], words[:, :BAND])
    gone[:, w - BAND:] |= marks(ink[:, w - BAND:][:, ::-1], words[:, w - BAND:][:, ::-1])[:, ::-1]
    gone[:BAND, :] |= marks(ink[:BAND, :].T, words[:BAND, :].T).T
    gone[h - BAND:, :] |= marks(ink[h - BAND:, :][::-1, :].T, words[h - BAND:, :][::-1, :].T).T[::-1, :]
    if not gone.any():
        continue
    new = img.copy()
    new[gone] = 255
    with tempfile.TemporaryDirectory() as tmp:
        png = Path(tmp) / "p.png"
        Image.fromarray(new).save(png)
        out = Path(tmp) / "p.webp"
        subprocess.run(["magick", png, "-colorspace", "Gray", "-define", "webp:lossless=true", "-define",
                        "webp:method=6", out], check=True)
        back = np.array(Image.open(out).convert("L"))
        diff = back != img
        assert (diff & ~gone).sum() == 0, f"page {n}: more changed than the frame's bits"
        assert (back[gone] == 255).all(), f"page {n}: not white"
        path.write_bytes(out.read_bytes())
    changed += 1
    print(f"page {n}: {int(gone.sum())} pixels of the frame taken away")
print(f"{changed} pages changed")
