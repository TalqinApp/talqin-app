"""The tafsirs and the Warsh to Hafs ayah map, from Tafsir Center's database (CC BY 4.0, tafsir.net):
https://huggingface.co/datasets/tafsircenter/tafsir-mcp-data (quran.db).

The tafsirs are numbered as Hafs counts the ayahs (the Kufan count, 6236); Warsh counts as Madinah does (6214). The map
comes from the two texts themselves: the app's Warsh text (assets/riwayat/warsh/quran.json, the King Fahd Complex's)
and the database's Hafs text, aligned word by word on their letters, each surah on its own; then each Warsh ayah is the
Hafs ayahs its words are in. It is checked against risan/quran-json's own map (number_in_hafs, from Quranpedia's King
Fahd Complex editions) when given.

Writes:
  assets/tafsir/warsh_hafs.json      the map: per surah, per Warsh ayah, its Hafs ayahs (only where they differ)
  assets/tafsir/muyassar.json        al-Muyassar in the app (per surah, per Hafs ayah)
  <server>/tafsir/v1/<id>/<sura>.json.gz   every tafsir, a surah a file, for core to send (data/tafsir on the server)
                                    (and the same files on Talqin's own, R2: tafsir/v1/, where the app reads them)

Run:  python3 tool/make_tafsir.py <quran.db> <server folder> [risan warsh.json]
"""
import difflib
import gzip
import json
import re
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
VERSION = "v1"

# id: (table, surah column, ayah column, text column)
TAFSIRS = {
    "muyassar": ("tafsir_moyassar", "sura", "aya", "tafsir"),
    "mukhtasar": ("QuranTafseer", "surahNo", "ayahNo", "Mukhtasarar"),
    "saadi": ("tafsir_saadi", "sura", "aya", "tafsir"),
    "baghawi": ("tafsir_baghawy", "sura", "aya", "tafsir"),
    "ibnkathir": ("tafsir_katheer", "sura", "aya", "tafsir"),
    "tabari": ("tafsir_tabary", "sura", "aya", "tafsir"),
    "mukhtasar_en": ("QuranTafseer", "surahNo", "ayahNo", "Mukhtasaren"),
}
BUNDLED = "muyassar"

MARKS = re.compile("[ؐ-ًؚ-ٰٟۖ-ۭـ]")
LETTERS = str.maketrans({"أ": "", "إ": "", "آ": "", "ٱ": "", "ا": "", "ء": "", "ؤ": "و", "ئ": "ي", "ى": "ي",
                         "ة": "ه", "ڢ": "ف", "ڧ": "ق", "ٯ": "ق", "ں": "ن", "ی": "ي"})


def letters(word):
    """A word's letters only, spelling aside (alif, hamza and their seats, marks): the two texts' common ground."""
    return MARKS.sub("", word).translate(LETTERS)


def clean(text):
    """The text as the app shows it: lines (not <br>), no stray tags; footnotes stay ¬ ... ¥, quotes { ... }."""
    t = text.replace("\r", "").replace("﻿", "")
    t = re.sub(r"<+br\s*/?>", "\n", t)
    t = re.sub(r"</?(p|div)>", "", t)
    t = re.sub(r"[ \t]+\n", "\n", t)
    t = re.sub(r"\n{3,}", "\n\n", t)
    return t.strip()


def hafs_words(db):
    """Per surah: (ayah, letters) of each word of the Hafs text, the basmala of al-Fatihah (its ayah 1) left out."""
    out = {s: [] for s in range(1, 115)}
    for s, a, w in db.execute("select surahNo, ayahNo, word from word_content_rasm order by id"):
        if s == 1 and a == 1:
            continue
        out[s].append((a, letters(w)))
    return out


def warsh_words(quran):
    """Per surah: (ayah, letters) of each word of the Warsh text, without the basmalas (ayah 0)."""
    out = {s: [] for s in range(1, 115)}
    for text, s, a in quran["words"]:
        if a > 0:
            out[s].append((a, letters(text)))
    return out


def align(warsh, hafs):
    """Each Warsh word's Hafs ayah: words matched by their letters; the rest, in a stretch that differs, spread over the
    other side's stretch in order."""
    w = [x[1] for x in warsh]
    h = [x[1] for x in hafs]
    to = [None] * len(w)
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, w, h, autojunk=False).get_opcodes():
        for k in range(i1, i2):
            if op == "equal":
                to[k] = hafs[j1 + k - i1][0]
            elif j2 > j1:
                to[k] = hafs[j1 + (k - i1) * (j2 - j1) // (i2 - i1)][0]
            else:  # a word the Hafs text does not have here: the ayah of the word before it
                to[k] = to[k - 1] if k > 0 else hafs[min(j1, len(hafs) - 1)][0]
    return to


def build_map(quran, db):
    """{surah: {warsh ayah: [hafs ayahs]}} for every ayah, and a report of what it checked."""
    hw, ww = hafs_words(db), warsh_words(quran)
    counts = {s: n for s, _, n in quran["surahs"]}
    hafs_counts = dict(db.execute("select sura, count(*) from tafsir_moyassar group by sura"))
    out, problems = {}, []
    for s in range(1, 115):
        to = align(ww[s], hw[s])
        m = {}
        for (a, _), h in zip(ww[s], to):
            if h not in m.setdefault(a, []):
                m[a].append(h)
        out[s] = m
        if sorted(m) != list(range(1, counts[s] + 1)):
            problems.append(f"{s}: Warsh ayahs {sorted(m)[:3]}... not 1..{counts[s]}")
        flat = [h for a in sorted(m) for h in m[a]]
        first = 2 if s == 1 else 1
        if sorted(set(flat)) != list(range(first, hafs_counts[s] + 1)):
            problems.append(f"{s}: Hafs ayahs covered {sorted(set(flat))[:3]}... not {first}..{hafs_counts[s]}")
        for a in sorted(m):
            hs = m[a]
            if hs != list(range(hs[0], hs[0] + len(hs))):
                problems.append(f"{s}:{a} -> {hs}: not one run")
        if flat != sorted(flat):
            problems.append(f"{s}: out of order")
    return out, problems


def check_risan(out, path):
    """Differences from risan/quran-json's number_in_hafs (its al-Fatihah's first ayah also has the basmala, Hafs 1)."""
    risan = json.load(open(path, encoding="utf-8"))
    diffs = []
    for s, verses in risan.items():
        for v in verses:
            theirs = [h for h in v["number_in_hafs"] if not (int(s) == 1 and h == 1)]
            ours = out[int(s)].get(v["verse"])
            if ours != theirs:
                diffs.append(f"{s}:{v['verse']} ours {ours} theirs {v['number_in_hafs']}")
    return diffs


def main():
    db = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
    server = Path(sys.argv[2])
    quran = json.load(open(ROOT / "assets/riwayat/warsh/quran.json", encoding="utf-8"))

    m, problems = build_map(quran, db)
    print(f"map: {sum(len(v) for v in m.values())} Warsh ayahs; problems: {len(problems)}")
    for p in problems[:40]:
        print("  ", p)
    if len(sys.argv) > 3:
        diffs = check_risan(m, sys.argv[3])
        print(f"risan/quran-json: {len(diffs)} ayahs differ")
        for d in diffs[:40]:
            print("  ", d)
    if problems:
        raise SystemExit("not written: the map has problems")
    # only the ayahs that are not the same number in both (most are): {surah: {ayah: [hafs...]}}
    differ = {str(s): {str(a): hs for a, hs in v.items() if hs != [a]} for s, v in m.items()}
    differ = {s: v for s, v in differ.items() if v}
    (ROOT / "assets/tafsir").mkdir(parents=True, exist_ok=True)
    json.dump(differ, open(ROOT / "assets/tafsir/warsh_hafs.json", "w", encoding="utf-8"), ensure_ascii=False,
              separators=(",", ":"))
    print(f"assets/tafsir/warsh_hafs.json: {sum(len(v) for v in differ.values())} ayahs numbered otherwise, "
          f"in {len(differ)} surahs")

    for tid, (table, sc, ac, col) in TAFSIRS.items():
        surahs = [[] for _ in range(114)]
        for s, a, text in db.execute(f'select {sc}, {ac}, {col} from "{table}" order by {sc}, {ac}'):
            assert len(surahs[s - 1]) == a - 1, (tid, s, a)
            surahs[s - 1].append(clean(text or ""))
        folder = server / "tafsir" / VERSION / tid
        folder.mkdir(parents=True, exist_ok=True)
        total = 0
        for s, texts in enumerate(surahs, 1):
            raw = json.dumps(texts, ensure_ascii=False, separators=(",", ":")).encode()
            packed = gzip.compress(raw, 9, mtime=0)
            (folder / f"{s}.json.gz").write_bytes(packed)
            total += len(packed)
        if tid == BUNDLED:
            json.dump(surahs, open(ROOT / f"assets/tafsir/{tid}.json", "w", encoding="utf-8"), ensure_ascii=False,
                      separators=(",", ":"))
        print(f"{tid}: {total / 1e6:.1f} MB packed{' (and in the app)' if tid == BUNDLED else ''}")


if __name__ == "__main__":
    main()
