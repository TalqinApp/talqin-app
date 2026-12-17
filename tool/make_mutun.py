"""The poems (mutun) of the Learn part: assets/learn/mutun.json. Old works, in the public domain.

Copied by this program, never typed nor corrected by hand: a verse that is not in its source letter for letter and
mark for mark stops it. Only the spaces at the ends of a half verse are taken off.

  Tuhfat al-Atfal, al-Jamzuri: ketabonline.com book 55040, edited by Wa'il al-Disuqi from several copies.
  Al-Muqaddimah al-Jazariyyah, Ibn al-Jazari (d. 833 AH): ketabonline.com book 12734 (I'anat al-Mustafid).

The poems on Warsh are on the web only as typed copies with mistakes: the app opens their printed books instead
(lib/ui/links.dart).

Run:  python3 -I tool/make_mutun.py <folder>      (<folder> has ket55040.txt and ket12734.txt, the books' text)
It also prints where the letters differ from another copy of each poem, to be looked at: nothing is changed by it.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = Path(sys.argv[1])
NUM = re.compile(r"^\s*\(?([٠-٩]+)\)\s+(.*)$")


def number(s):
    return int(s.translate(str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789")))


def cut(book, start, end):
    """The poem's lines, from after the line [start] to the line [end], without the pages' footnotes."""
    lines = (SRC / f"ket{book}.txt").read_text(encoding="utf8").split("\n")
    a = next(i for i, s in enumerate(lines) if s.strip() == start) + 1 if start else 0
    b = next(i for i in range(a, len(lines)) if lines[i].strip().startswith(end))
    return lines[a:b]


def poem(lines, count, notes):
    """Chapters [{t: title, n: first verse's number, v: [[half, half], ...]}]; [notes]: pages end with footnotes."""
    kept, skip = [], False
    for s in map(str.strip, lines):
        if s.startswith("@@"):  # a new page
            skip = False
            continue
        skip = skip or notes and bool(re.match(r"\([٠-٩]+\)", s))
        if not skip and s not in ("", "..."):
            kept.append(s)
    chapters, title, n, rows = [], None, 0, iter(kept)
    while n < count:
        s = next(rows)
        m = NUM.match(s)
        if not m:
            title = s
            continue
        n += 1
        second = next(rows)
        assert number(m[1]) == n and not NUM.match(second), (n, s, second)
        if title or not chapters:
            chapters.append({"t": title or "", "n": n, "v": []})
            title = None
        chapters[-1]["v"].append([m[2].strip(), second])
    return chapters


def letters(t):
    t = re.sub("[^ء-ي]", "", t.replace("ـ", ""))
    return t.translate(str.maketrans("أإآىئؤ", "اااييو")).replace("ء", "")


BOOKS = [
    dict(id="jazariyyah", title="المقدمة الجزرية", by="محمد بن محمد ابن الجزري (ت 833هـ)",
         chapters=poem(cut(12734, "أولا : متن الجزرية", "ثانيا : ضبط متن الجزرية"), 109, True)),
    dict(id="tuhfah", title="تحفة الأطفال", by="سليمان الجمزوري",
         chapters=poem(cut(55040, "@@2", "@@6")[1:], 61, False)),
]
OTHER = {"jazariyyah": None, "tuhfah": poem(cut(12734, "للشيخ سليمان الجمزوري", "ثانيا"), 61, True)}
for b, book in zip(BOOKS, (12734, 55040)):
    source = (SRC / f"ket{book}.txt").read_text(encoding="utf8")
    halves = [h for c in b["chapters"] for v in c["v"] for h in v]
    assert all(h in source for h in halves) and all(c["t"] in source for c in b["chapters"])
    b["count"] = len(halves) // 2
    print(b["id"], b["count"], *[f"{c['n']}:{c['t']}" for c in b["chapters"]], sep=" | ")
    if OTHER[b["id"]]:
        for k, (x, y) in enumerate(zip(halves, [h for c in OTHER[b["id"]] for v in c["v"] for h in v])):
            if letters(x) != letters(y):
                print("  another copy,", k // 2 + 1, x, "//", y)
out = ROOT / "assets/learn/mutun.json"
out.write_text(json.dumps(BOOKS, ensure_ascii=False, separators=(",", ":")), encoding="utf8")
print(out, out.stat().st_size)
