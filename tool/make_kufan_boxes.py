"""A page Mushaf's word boxes, for one that counts its ayat the Kufan way (lib/data/mushafs.dart): boxes.bin, in the
same format as Dar Al-Maarifah's (tool/make_maarifah_boxes.py), made from the word table of its pages (wordinfo.db,
not shipped, in the pixels of the pages the app shows), the Kufan-to-Madani map of the Shathili scans
(kufi_to_madani.json: the same words in every Kufan Warsh Mushaf) and the app's own text (assets/riwayat/warsh/quran.json).

  python tool/make_kufan_boxes.py <wordinfo.db> <kufi_to_madani.json> <boxes.bin> --size WxH --pages N [--ink-taps]

It also writes the text's Kufan count beside the boxes (ayat.json: the first word of each of the 6,236 ayat, and the
text's number of words), which the app counts the ayat by while such a Mushaf is read (lib/data/library.dart: kufan).

Such a Mushaf counts its ayat the Kufan way (6,236, its numbers printed so on the pages); the app counts them the Madani
way (6,214), as the Warsh texts, reciters' timings and tafsir do. Each of its words is mapped through the table to the
app's word of the same Madani ayah, word for word, so everything the app keys by its words (following, the
reciters, the tafsir, bookmarks, plans) is the same in this Mushaf: only the numbers printed on its pages are Kufan.
The Fatiha's basmala is an ayah here (Kufan 1:1; the app's Madani text has it as the surah's basmala, ayah 0): its
words get boxes too, the only basmala that has them. Each word that begins one of this Mushaf's own (Kufan) ayat is
marked (bit 0 of the record's flag byte): the app boxes an ayah as printed on its pages. 72:16 is one word in the
app («وَأَن لَّوِ») and two here: both rows go to that word, their boxes joined. --ink-taps (the Shathili scans: on
pages 1 and 2, seven lines spaced their own way, the table's tap boxes sit low against the words): there each line's
tap boxes are made again from the words' ink, a line reaching halfway to the next. Texts are compared without ۞ and
spaces. It stops at the first difference: every app ayah word must have a box, and every row a word with the same
text.

The Shathili Mushaf's boxes were made in its scans' pixels (1488 x 2207, 606 pages, --ink-taps), then moved to its
pages cut for the app by tool/shathili_boxes_1000.py. The Warsh 6236 Mushaf's: tool/make_warsh6236_mushaf.py.
"""
import argparse
import json
import re
import sqlite3
import struct
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
args = argparse.ArgumentParser()
args.add_argument("wordinfo")
args.add_argument("map")
args.add_argument("out")
args.add_argument("--size", required=True)
args.add_argument("--pages", type=int, required=True)
args.add_argument("--ink-taps", action="store_true")
args.add_argument("--quran", default=str(ROOT / "assets/riwayat/warsh/quran.json"))
opt = args.parse_args()
quran_path, out = opt.quran, Path(opt.out)
WIDTH, HEIGHT = (int(v) for v in opt.size.split("x"))
PAGES = opt.pages
JOINED = (72, 16)  # one app word, two rows: «وَأَن» «لَّوِ»


def plain(text):
    return re.sub(r"[۞\s ]", "", text)


def letters(text):
    return "".join(c for c in plain(text) if unicodedata.category(c) != "Mn")


words = json.load(open(quran_path, encoding="utf-8"))["words"]  # [text, sura, ayah]
by_ayah = {}
for w, (text, sura, ayah) in enumerate(words):
    if ayah or sura == 1:  # the Fatiha's basmala too (ayah 0 in the app)
        by_ayah.setdefault((sura, ayah), []).append(w)

madani = {(s, a, w): (ma, mw) for s, a, w, ma, mw in json.load(open(opt.map, encoding="utf-8"))}
rows = sqlite3.connect(f"file:{opt.wordinfo}?mode=ro", uri=True).execute(
    "select page_number, line_number, sura_number, ayah_number, word_number, text, min_x, max_x, min_y, max_y, "
    "ink_min_x, ink_max_x, ink_min_y, ink_max_y from words order by sura_number, ayah_number, word_number").fetchall()

# pages 1 and 2: each line's tap boxes from its words' ink, from halfway to the line before to halfway to the next
ink = {}
for r in rows:
    if r[0] <= 2:
        top, bottom = ink.get((r[0], r[1]), (1 << 20, 0))
        ink[(r[0], r[1])] = (min(top, r[12]), max(bottom, r[13]))
band = {}
for page in (1, 2):
    lines = sorted(l for p, l in ink if p == page)
    for i, l in enumerate(lines):
        top, bottom = ink[(page, l)]
        above = ink[(page, lines[i - 1])][1] if i > 0 else None
        below = ink[(page, lines[i + 1])][0] if i + 1 < len(lines) else None
        band[(page, l)] = ((above + top) // 2 if above is not None else top - 20,
                           (bottom + below) // 2 if below is not None else bottom + 20)
if opt.ink_taps:
    rows = [(*r[:8], *band[(r[0], r[1])], *r[10:]) if r[0] <= 2 else r for r in rows]

# each row to its app word (Madani ayah, word), the joined pair's two rows to one
got = {}
kufan = {}  # each app word's Kufan ayah (its first row's)
for r in rows:
    sura, ma, mw = r[2], *madani[(r[2], r[3], r[4])]
    if (sura, ma) == JOINED:
        mw = 1 if mw <= 2 else mw - 1
    app = by_ayah.get((sura, ma))
    assert app and 1 <= mw <= len(app), f"{sura}:{r[3]} word {r[4]} -> Madani {ma}:{mw}: no such app word"
    got.setdefault(app[mw - 1], []).append(r)
    kufan.setdefault(app[mw - 1], (r[2], r[3]))

records = []
for w in sorted(got):
    rs = got[w]
    text = "".join(r[5] for r in rs)
    # the Fatiha's basmala: the same letters (its marks are written in another order there)
    same = letters(text) == letters(words[w][0]) if words[w][2] == 0 else plain(text) == plain(words[w][0])
    assert same, f"word {w}: table {text!r}, app {words[w][0]!r}"
    if len(rs) > 1:
        assert len({(r[0], r[1]) for r in rs}) == 1, f"word {w}: its parts are not on one line"
    page, line = rs[0][0], rs[0][1]
    box = (min(r[6] for r in rs), max(r[7] for r in rs), min(r[8] for r in rs), max(r[9] for r in rs),
           min(r[10] for r in rs), max(r[11] for r in rs), min(r[12] for r in rs), max(r[13] for r in rs))
    assert 1 <= page <= PAGES and 0 < line < 256, f"word {w}: page {page} line {line}"
    assert all(0 <= v < 65536 for v in box) and box[0] < box[1] and box[2] < box[3], f"word {w}: box {box}"
    assert box[1] <= WIDTH and box[3] <= HEIGHT, f"word {w}: box {box} outside the image"
    starts = kufan[w] != kufan.get(w - 1)  # the first word of one of this Mushaf's (Kufan) ayat
    records.append((w, page, line, 1 if starts else 0, *box))

basmala = sum(1 for _, s, a in words if s == 1 and a == 0)
ayah_words = sum(1 for _, _, a in words if a) + basmala
assert len(records) == ayah_words, f"{len(records)} boxes for {ayah_words} ayah words (and the Fatiha's basmala)"
kufan_ayat = sum(r[3] for r in records)
assert kufan_ayat == 6236, f"{kufan_ayat} Kufan ayat begin"
pages = [r[1] for r in records]
assert pages == sorted(pages), "the pages do not follow the app's word order"
out.parent.mkdir(parents=True, exist_ok=True)
with open(out, "wb") as f:
    f.write(b"TQBX" + struct.pack("<HHHHII", 1, WIDTH, HEIGHT, PAGES, len(words), len(records)))
    for rec in records:
        f.write(struct.pack("<IHBB8H", *rec))
starts = [r[0] for r in records if r[3]]
(out.parent / "ayat.json").write_text(json.dumps({"words": len(words), "starts": starts}, separators=(",", ":")))
print(f"{out}: {len(records)} words on {len(set(pages))} pages, {kufan_ayat} Kufan ayat, {out.stat().st_size} bytes")
