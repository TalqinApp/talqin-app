"""The King Fahd Complex's Warsh Mushaf as page images for the app, downloaded on request (lib/data/mushafs.dart):
its pages drawn from the SVGs of github.com/quran-ws/quran-svg (mushafs/warsh/kfqc, traced from the Complex's own
1442 H Illustrator files), and the app's word boxes.

  python tool/make_kfqc_mushaf.py <svg dir> <wordinfo.db> <pages.json> <out dir> [pages, e.g. 1,2: only those drawn]

<svg dir>: the release's warsh-kfqc folder (001.svg ... 604.svg, from cdn.quran.ws/svg/pages/v1.1.1, checked against
its manifest's SHA-256). wordinfo.db and pages.json: each word's boxes and each page's geometry, in the pixels of
the pages written here (made apart, from the SVGs and quran-text's Warsh words with their lines).

It writes <out dir>/pages/pageNNN.webp, 1000 x 1594: the ink alone, in the alpha (one colour: the app draws it in the
reader's ink colour, light on a dark page too), 16 levels, lossless; pages 3-604 the whole page, pages 1 and 2 their
surah's title and text, made larger, the empty band between them left out, in the middle. And lib/data/kfqc_ink.dart (what of each page is shown),
assets/mushafs/kfqc/page604.webp (the sample, inside the app) and assets/mushafs/kfqc/boxes.bin
(tool/make_maarifah_boxes.py).
Needs ImageMagick (magick) and Pillow.
"""
import json
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
svgs, db, geometry, out = Path(sys.argv[1]), sys.argv[2], json.load(open(sys.argv[3])), Path(sys.argv[4])
only = {int(p) for p in sys.argv[5].split(",")} if len(sys.argv) > 5 else None
W, H, PAGES = 1000, 1594, 604
LEVELS = 16
(out / "pages").mkdir(parents=True, exist_ok=True)


def view_box(svg):
    head = svg.read_text()[:600]
    return [float(v) for v in head.split('viewBox="')[1].split('"')[0].split()]


with tempfile.TemporaryDirectory() as tmp:
    for page in range(1, PAGES + 1):
        if only and page not in only:
            continue
        svg = svgs / f"{page:03d}.svg"
        g = geometry[str(page)]
        vx, vy, vw, vh = view_box(svg)
        png = Path(tmp) / "p.png"
        # ImageMagick draws the viewBox at 96 dpi: this density gives g["scale"] pixels a unit
        subprocess.run(["magick", "-density", str(g["scale"] * 96), "-background", "none", str(svg), str(png)], check=True)
        ink = Image.open(png).getchannel("A")
        k, left = g["scale"], round((g["x0"] - vx) * g["scale"])
        if "cut" in g:
            # pages 1 and 2: their part from its top to its bottom, the band between the title and the text left out
            top, a, b = (round((y - vy) * k) for y in (g["top"], *g["cut"]))
            bottom = round((g["bottom"] - vy) * k)
            title, text = ink.crop((left, top, left + W, a)), ink.crop((left, b, left + W, bottom))
            ink = Image.new("L", (W, title.height + text.height), 0)
            ink.paste(title, (0, 0))
            ink.paste(text, (0, title.height))
        else:
            top = round((g["y0"] - vy) * k)
            ink = ink.crop((left, top, left + W, top + H))
        alpha = Image.new("L", (W, H), 0)
        alpha.paste(ink, (round(g["dx"]), round(g["dy"])))
        alpha = alpha.point(lambda v: round(v * (LEVELS - 1) / 255) * 255 // (LEVELS - 1))
        black = Image.new("L", (W, H), 0)
        Image.merge("RGBA", (black, black, black, alpha)).save(
            out / "pages" / f"page{page:03d}.webp", lossless=True, quality=100, method=6)

# what of each page is shown: its ink and 4 px round it (pages 1 and 2: their title and text)
shown = []
for page in range(1, PAGES + 1):
    l, t, r, b = Image.open(out / "pages" / f"page{page:03d}.webp").getchannel("A").getbbox()
    shown.append((max(0, l - 4), max(0, t - 4), min(W, r + 4), min(H, b + 4)))
(ROOT / "lib/data/kfqc_ink.dart").write_text(
    "// What of each page of the King Fahd Complex's Warsh Mushaf is shown (left, top, right, bottom, in its pixels):\n"
    "// its ink and 4 px round it; pages 1 and 2, their surah's title and text. Made by tool/make_kfqc_mushaf.py.\n"
    "const kfqcInk = [\n" + "".join(f"  {s},\n" for s in shown) + "];\n")
(ROOT / "assets/mushafs/kfqc").mkdir(parents=True, exist_ok=True)
(ROOT / "assets/mushafs/kfqc/page604.webp").write_bytes((out / "pages/page604.webp").read_bytes())

subprocess.run([sys.executable, str(ROOT / "tool/make_maarifah_boxes.py"), db, str(ROOT / "assets/riwayat/warsh/quran.json"),
                str(ROOT / "assets/mushafs/kfqc/boxes.bin"), "--size", f"{W}x{H}", "--pages", str(PAGES),
                "--joined", "72:16:1,27:20:4,36:21:1"], check=True)
