"""The Shathili Mushaf's word boxes (the Algerian Warsh Mushaf, King Fahd Complex print, as scanned pages), for its
page images (lib/data/mushafs.dart): assets/mushafs/shathili/boxes.bin, in the same format as Dar Al-Maarifah's
(tool/make_maarifah_boxes.py), made from the word table that came with the scans (wordinfo.db, not shipped), its
Kufan-to-Madani map (kufi_to_madani.json) and the app's own text (assets/riwayat/warsh/quran.json).

  python tool/make_shathili_boxes.py <folder with wordinfo.db and kufi_to_madani.json> [quran.json] [boxes.bin]

This Mushaf counts its ayat the Kufan way (6,236, its numbers printed so on the pages); the app counts them the Madani
way (6,214), as the Warsh texts, reciters' timings and tafsir do. Each of its words is mapped through the table to the
app's word of the same Madani ayah, word for word, so everything the app keys by its words (following, the
reciters, the tafsir, bookmarks, plans) is the same in this Mushaf: only the numbers printed on its pages are Kufan.
The Fatiha's basmala (Kufan 1:1, Madani 0) has no box, as in the other Mushaf (the basmala is drawn in the image).
72:16 is one word in the app («وَأَن لَّوِ») and two here: both rows go to that word, their boxes joined. Texts are
compared without ۞ and spaces. It stops at the first difference: every app ayah word must have a box, and every row a
word with the same text.
"""
import json
import re
import sqlite3
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
src = Path(sys.argv[1])
quran_path = sys.argv[2] if len(sys.argv) > 2 else ROOT / "assets/riwayat/warsh/quran.json"
out = Path(sys.argv[3]) if len(sys.argv) > 3 else ROOT / "assets/mushafs/shathili/boxes.bin"
WIDTH, HEIGHT, PAGES = 1488, 2207, 606
JOINED = (72, 16)  # one app word, two rows: «وَأَن» «لَّوِ»


def plain(text):
    return re.sub(r"[۞\s ]", "", text)


words = json.load(open(quran_path, encoding="utf-8"))["words"]  # [text, sura, ayah]
by_ayah = {}
for w, (text, sura, ayah) in enumerate(words):
    if ayah:
        by_ayah.setdefault((sura, ayah), []).append(w)

madani = {(s, a, w): (ma, mw) for s, a, w, ma, mw in json.load(open(src / "kufi_to_madani.json", encoding="utf-8"))}
rows = sqlite3.connect(f"file:{src / 'wordinfo.db'}?mode=ro", uri=True).execute(
    "select page_number, line_number, sura_number, ayah_number, word_number, text, min_x, max_x, min_y, max_y, "
    "ink_min_x, ink_max_x, ink_min_y, ink_max_y from words order by sura_number, ayah_number, word_number").fetchall()

# each row to its app word (Madani ayah, word), the joined pair's two rows to one
got = {}
for r in rows:
    sura, ma, mw = r[2], *madani[(r[2], r[3], r[4])]
    if ma == 0:
        continue  # the Fatiha's basmala: no box
    if (sura, ma) == JOINED:
        mw = 1 if mw <= 2 else mw - 1
    app = by_ayah.get((sura, ma))
    assert app and 1 <= mw <= len(app), f"{sura}:{r[3]} word {r[4]} -> Madani {ma}:{mw}: no such app word"
    got.setdefault(app[mw - 1], []).append(r)

records = []
for w in sorted(got):
    rs = got[w]
    text = "".join(r[5] for r in rs)
    assert plain(text) == plain(words[w][0]), f"word {w}: table {text!r}, app {words[w][0]!r}"
    if len(rs) > 1:
        assert len({(r[0], r[1]) for r in rs}) == 1, f"word {w}: its parts are not on one line"
    page, line = rs[0][0], rs[0][1]
    box = (min(r[6] for r in rs), max(r[7] for r in rs), min(r[8] for r in rs), max(r[9] for r in rs),
           min(r[10] for r in rs), max(r[11] for r in rs), min(r[12] for r in rs), max(r[13] for r in rs))
    assert 1 <= page <= PAGES and 0 < line < 256, f"word {w}: page {page} line {line}"
    assert all(0 <= v < 65536 for v in box) and box[0] < box[1] and box[2] < box[3], f"word {w}: box {box}"
    assert box[1] <= WIDTH and box[3] <= HEIGHT, f"word {w}: box {box} outside the image"
    records.append((w, page, line, *box))

ayah_words = sum(1 for _, _, a in words if a)
assert len(records) == ayah_words, f"{len(records)} boxes for {ayah_words} ayah words"
pages = [r[1] for r in records]
assert pages == sorted(pages), "the pages do not follow the app's word order"
out.parent.mkdir(parents=True, exist_ok=True)
with open(out, "wb") as f:
    f.write(b"TQBX" + struct.pack("<HHHHII", 1, WIDTH, HEIGHT, PAGES, len(words), len(records)))
    for rec in records:
        f.write(struct.pack("<IHBB8H", rec[0], rec[1], rec[2], 0, *rec[3:]))
print(f"{out}: {len(records)} words on {len(set(pages))} pages, {out.stat().st_size} bytes")
