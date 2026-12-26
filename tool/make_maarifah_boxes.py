"""The Dar Al-Maarifah Warsh Mushaf's word boxes, for its page images (lib/data/mushafs.dart): one small file inside
the app, assets/mushafs/maarifah/boxes.bin, made from the word table that came with the images (wordinfo.db, not
shipped) and the app's own text (assets/riwayat/warsh/quran.json).

  python tool/make_maarifah_boxes.py <wordinfo.db> [quran.json] [boxes.bin] [--size WxH --pages N --joined s:a:k,...]

The options are for another Mushaf counting its ayat as the app does (the King Fahd Complex's Warsh pages:
tool/make_kfqc_mushaf.py): its pages' size, their number, and each ayah where one app word is two of the table's
rows (from row k).

Each of the table's words is mapped to the app's word of the same ayah, in order (the basmala words, ayah 0, have no
row: the basmala is drawn in the image). 72:16 is one word in the app («وَأَن لَّوِ», as the phonemizer reads it) and
two in this Mushaf: both rows go to that word, their boxes joined. Texts are compared without ۞ and spaces (in 12
ayat ۞ is with the word before in the app and the word after in the table). It stops at the first difference: every
app ayah word must have a box, and every row a word with the same text.

boxes.bin, little-endian: "TQBX", version u16, image width u16, image height u16, pages u16, the app's word count
u32, records u32; then per record, in the app's word order: word u32, page u16, line u8, 0 u8, the tap box x0 x1 y0
y1 (u16 each: meeting edge to edge on a line, the line's full height) and the ink box x0 x1 y0 y1, in image pixels.
"""
import json
import argparse
import sqlite3
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
args = argparse.ArgumentParser()
args.add_argument("db")
args.add_argument("quran", nargs="?", default=ROOT / "assets/riwayat/warsh/quran.json")
args.add_argument("out", nargs="?", default=ROOT / "assets/mushafs/maarifah/boxes.bin")
args.add_argument("--size", default="1260x1929")
args.add_argument("--pages", type=int, default=604)
args.add_argument("--joined", default="72:16:1")  # one app word, two rows: «وَأَن» «لَّوِ»
opt = args.parse_args()
db, quran_path, out = opt.db, opt.quran, Path(opt.out)
WIDTH, HEIGHT = (int(v) for v in opt.size.split("x"))
PAGES = opt.pages
JOINED = {(int(s), int(a)): int(k) for s, a, k in (j.split(":") for j in opt.joined.split(","))}


def plain(text):
    return "".join(c for c in text if c not in "۞  ")


words = json.load(open(quran_path, encoding="utf-8"))["words"]  # [text, sura, ayah]
by_ayah = {}
for w, (text, sura, ayah) in enumerate(words):
    if ayah:
        by_ayah.setdefault((sura, ayah), []).append(w)

rows = sqlite3.connect(f"file:{db}?mode=ro", uri=True).execute(
    "select page_number, line_number, sura_number, ayah_number, word_number, text, min_x, max_x, min_y, max_y, "
    "ink_min_x, ink_max_x, ink_min_y, ink_max_y from words order by sura_number, ayah_number, word_number").fetchall()
table = {}
for r in rows:
    table.setdefault((r[2], r[3]), []).append(r)

assert set(table) == set(by_ayah), f"ayat only in one of them: {sorted(set(table) ^ set(by_ayah))[:5]}"
records = []
for key, app_words in sorted(by_ayah.items()):
    got = table[key]
    assert [r[4] for r in got] == list(range(1, len(got) + 1)), f"{key}: the table's word numbers are not 1..n"
    if key in JOINED:  # rows k and k+1 -> one app word
        k = JOINED[key] - 1
        a, b = got[k], got[k + 1]
        assert a[0] == b[0] and a[1] == b[1], f"{key}: its two joined words are not on the same line"
        joined = (a[0], a[1], *a[2:5], a[5] + b[5], min(a[6], b[6]), max(a[7], b[7]), min(a[8], b[8]), max(a[9], b[9]),
                  min(a[10], b[10]), max(a[11], b[11]), min(a[12], b[12]), max(a[13], b[13]))
        got = got[:k] + [joined] + got[k + 2:]
    assert len(got) == len(app_words), f"{key}: {len(got)} boxes for {len(app_words)} words"
    for w, r in zip(app_words, got):
        assert plain(r[5]) == plain(words[w][0]), f"{key} word {r[4]}: table {r[5]!r}, app {words[w][0]!r}"
        page, line = r[0], r[1]
        box = r[6:14]
        assert 1 <= page <= PAGES and 0 < line < 256, f"{key}: page {page} line {line}"
        assert all(0 <= v < 65536 for v in box) and box[0] < box[1] and box[2] < box[3], f"{key}: box {box}"
        assert box[1] <= WIDTH and box[3] <= HEIGHT, f"{key}: box {box} outside the image"
        records.append((w, page, line, *box))

ayah_words = sum(1 for _, _, a in words if a)
assert len(records) == ayah_words, f"{len(records)} boxes for {ayah_words} ayah words"
assert len(rows) == ayah_words + len(JOINED), f"{len(rows)} rows: the app's ayah words and the joined ones' second"
out.parent.mkdir(parents=True, exist_ok=True)
with open(out, "wb") as f:
    f.write(b"TQBX" + struct.pack("<HHHHII", 1, WIDTH, HEIGHT, PAGES, len(words), len(records)))
    for rec in records:
        f.write(struct.pack("<IHBB8H", rec[0], rec[1], rec[2], 0, *rec[3:]))
print(f"{out}: {len(records)} words on {len({r[1] for r in records})} pages, {out.stat().st_size} bytes")
