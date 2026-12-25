"""The Warsh 6236 Mushaf inside the app (assets/mushafs/warsh6236): the pages of github.com/QuranHub/quran-pages-images
(ayat/warsh: 604 pages, 620 x 1005, Mashriqi, Kufan count, publisher unknown), from a folder made from them with the
frame taken off and every word boxed (not in this repo):

  <folder>/cropped/pages/NNN.png  pages 3-604: the text alone, 552 x 934 (inside the frame's lines, pixels unchanged)
  <folder>/cropped/frame.png      the frame of pages 3-604, 620 x 1005, its opening (34, 36, 552 x 934) transparent
  <folder>/cropped/wordinfo.db    the words' boxes on the cropped pages (pages 3-604 used)
  <folder>/original/pages/NNN.png the scans (pages 1 and 2 used: the block inside their ornament)
  <folder>/original/wordinfo.db   the words' boxes on the scans (pages 1 and 2 used)

It writes pages/pageNNN.webp (lossless): pages 3-604 as they are; pages 1 and 2 their surah's title and text, inside
their red lines (the ornament round them left out), made 552 wide, white above and below to the same 552 x 934. And
lib/data/warsh6236_ink.dart: what of each page the app shows without the frame (its ink and 2 px round it; pages 1 and
2: their title and text). Then frame.webp (lossless, its colours kept: the app draws it round pages
3-604 and writes the hizb, the juz and the page in its cartouches), and boxes.bin and ayat.json by
tool/make_kufan_boxes.py from the boxes of both, pages 1 and 2 moved as their pictures were.

  python tool/make_warsh6236_mushaf.py <folder> <kufi_to_madani.json>
"""
import math
import sqlite3
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
src, kufi = Path(sys.argv[1]), sys.argv[2]
out = ROOT / "assets/mushafs/warsh6236"
(out / "pages").mkdir(parents=True, exist_ok=True)
W, H, PAGES = 552, 934, 604
BLOCK = {1: (146, 278, 467, 649), 2: (134, 274, 482, 649)}  # pages 1 and 2: their title and text, on the scan


def opening(page):
    """Page 1 or 2's block: where it is on the scan, its scale, and its top on the app's page."""
    x0, y0, x1, y1 = BLOCK[page]
    scale = W / (x1 - x0)
    return x0, y0, x1, y1, scale, (H - round((y1 - y0) * scale)) // 2


shown = []
for page in range(1, PAGES + 1):
    dest = out / f"pages/page{page:03d}.webp"
    if page <= 2:
        scan = Image.open(src / f"original/pages/{page:03d}.png").convert("RGB")
        assert scan.size == (620, 1005), scan.size
        x0, y0, x1, y1, scale, top = opening(page)
        img = Image.new("RGB", (W, H), (255, 255, 255))
        img.paste(scan.crop((x0, y0, x1, y1)).resize((W, round((y1 - y0) * scale)), Image.LANCZOS), (0, top))
    else:
        img = Image.open(src / f"cropped/pages/{page:03d}.png").convert("RGB")
        assert img.size == (W, H), (page, img.size)
    img.save(dest, "WEBP", lossless=True, method=6, quality=75)
    if page > 2:  # lossless: every pixel as it was
        assert Image.open(dest).convert("RGB").tobytes() == img.tobytes(), page
    if page <= 2:
        _, y0, _, y1, scale, top = opening(page)
        shown.append((0, top, W, top + round((y1 - y0) * scale)))
    else:
        ink = img.convert("L").point(lambda v: 255 if v < 200 else 0).getbbox()
        shown.append((max(ink[0] - 2, 0), max(ink[1] - 2, 0), min(ink[2] + 2, W), min(ink[3] + 2, H)))
frame = Image.open(src / "cropped/frame.png").convert("RGBA")
assert frame.size == (620, 1005)
frame.save(out / "frame.webp", "WEBP", lossless=True, method=6, quality=75)

rows = ",\n".join(f"  ({l}, {t}, {r}, {b})" for l, t, r, b in shown)
(ROOT / "lib/data/warsh6236_ink.dart").write_text(
    "// What of each page of the Warsh 6236 Mushaf is shown without its frame (left, top, right, bottom, in its pixels):\n"
    "// its ink and 2 px round it; pages 1 and 2, their surah's title and text. Made by tool/make_warsh6236_mushaf.py.\n"
    f"const warsh6236Ink = [\n{rows},\n];\n")

cols = ("page_number, line_number, sura_number, ayah_number, word_number, text, min_x, max_x, min_y, max_y, "
        "ink_min_x, ink_max_x, ink_min_y, ink_max_y")
rows = sqlite3.connect(f"file:{src / 'cropped/wordinfo.db'}?mode=ro", uri=True).execute(
    f"select {cols} from words where page_number > 2").fetchall()
for r in sqlite3.connect(f"file:{src / 'original/wordinfo.db'}?mode=ro", uri=True).execute(
        f"select {cols} from words where page_number <= 2"):
    x0, y0, _, _, scale, top = opening(r[0])
    xs = lambda v, f: min(max(f((v - x0) * scale), 0), W)
    ys = lambda v, f: min(max(f((v - y0) * scale) + top, 0), H)
    rows.append((*r[:6], xs(r[6], math.floor), xs(r[7], math.ceil), ys(r[8], math.floor), ys(r[9], math.ceil),
                 xs(r[10], math.floor), xs(r[11], math.ceil), ys(r[12], math.floor), ys(r[13], math.ceil)))
with tempfile.TemporaryDirectory() as tmp:
    db = Path(tmp) / "wordinfo.db"
    con = sqlite3.connect(db)
    con.execute(f"create table words ({cols})")
    con.executemany(f"insert into words values ({','.join('?' * 14)})", rows)
    con.commit()
    con.close()
    subprocess.run([sys.executable, str(ROOT / "tool/make_kufan_boxes.py"), str(db), kufi, str(out / "boxes.bin"),
                    "--size", f"{W}x{H}", "--pages", str(PAGES)], check=True)
