"""The Dar Al-Maarifah Warsh Mushaf's word boxes, for its page images (lib/data/mushafs.dart): one small file inside
the app, assets/mushafs/maarifah/boxes.bin, made from the word table that came with the images (wordinfo.db, not
shipped) and the app's own text (assets/riwayat/warsh/quran.json).

  python tool/make_maarifah_boxes.py <wordinfo.db> [quran.json] [boxes.bin]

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
import sqlite3
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
db = sys.argv[1]
quran_path = sys.argv[2] if len(sys.argv) > 2 else ROOT / "assets/riwayat/warsh/quran.json"
out = Path(sys.argv[3]) if len(sys.argv) > 3 else ROOT / "assets/mushafs/maarifah/boxes.bin"
WIDTH, HEIGHT, PAGES = 1260, 1929, 604
JOINED = (72, 16)  # one app word, two rows: «وَأَن» «لَّوِ»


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
    if key == JOINED:  # rows 1 and 2 -> app word 1, rows 3.. -> app words 2..
        a, b = got[0], got[1]
        assert a[0] == b[0] and a[1] == b[1], f"{key}: its two first words are not on the same line"
        joined = (a[0], a[1], *a[2:5], a[5] + b[5], min(a[6], b[6]), max(a[7], b[7]), min(a[8], b[8]), max(a[9], b[9]),
                  min(a[10], b[10]), max(a[11], b[11]), min(a[12], b[12]), max(a[13], b[13]))
        got = [joined] + got[2:]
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
assert len(rows) == ayah_words + 1, f"{len(rows)} rows: the app's ayah words and 72:16's second one"
out.parent.mkdir(parents=True, exist_ok=True)
with open(out, "wb") as f:
    f.write(b"TQBX" + struct.pack("<HHHHII", 1, WIDTH, HEIGHT, PAGES, len(words), len(records)))
    for rec in records:
        f.write(struct.pack("<IHBB8H", rec[0], rec[1], rec[2], 0, *rec[3:]))
print(f"{out}: {len(records)} words on {len({r[1] for r in records})} pages, {out.stat().st_size} bytes")
