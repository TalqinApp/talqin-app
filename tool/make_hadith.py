"""The hadiths of the Learn part: assets/learn/hadith.json, from the Encyclopedia of Translated Prophetic Hadiths
(hadeethenc.com), word for word: the hadith, who narrated it, its grade, its explanation, what it teaches, and the same
in English where the encyclopedia has it. Its terms: the text is not changed and the source is named.

Run:  python3 -I tool/make_hadith.py <folder>
<folder>/h/<id>.json and <folder>/en/<id>.json: https://hadeethenc.com/api/v1/hadeeths/one/?language=ar (or en)&id=<id>
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = Path(sys.argv[1])

CHAPTERS = [
    ("virtue", "فضل القرآن وأهله", "The Quran and its people",
     [5913, 10113, 6258, 6275, 65054, 10851, 6828, 10119, 3772, 6274, 5775, 65262]),
    ("suras", "فضائل السور والآيات", "Surahs and ayahs",
     [10112, 65099, 5907, 6208, 65059, 65285, 6265, 6178, 6260, 65787, 65261, 65263, 5213, 10114, 65060]),
    ("manners", "آداب التلاوة والتعلم", "Reciting and learning",
     [5658, 10850, 6276, 6212, 3571, 65058, 65218, 65257, 65253, 10852, 10853, 65240]),
    ("nawawi", "الأربعون النووية", "Al-Nawawi's forty",
     [66511, 4563, 66512, 66513, 66514, 66515, 66516, 4211, 66517, 66518, 66519, 65255, 66520, 4714, 5437, 4709, 66521, 4302, 66522,
      66523, 66524, 66525, 66526, 4810, 4558, 66527, 66540, 66529, 66530, 66510, 4307, 66531, 66532, 65001, 4706, 4801, 66533,
      66534, 4216, 4704, 66535, 5456]),
]
CHAPTERS[0][3].insert(5, CHAPTERS[1][3].pop(CHAPTERS[1][3].index(5907)))
CHAPTERS[1][3].append(CHAPTERS[0][3].pop(CHAPTERS[0][3].index(6274)))
CHAPTERS[1][3].append(CHAPTERS[0][3].pop(CHAPTERS[0][3].index(5775)))


def one(lang, i):
    p = SRC / lang / f"{i}.json"
    d = json.loads(p.read_text(encoding="utf8")) if p.exists() else {}
    if not d.get("hadeeth"):
        return None
    t = lambda k: (d.get(k) or "").replace("\r", "").strip()
    return dict(title=t("title"), text=t("hadeeth"), by=t("attribution"), grade=t("grade"), explain=t("explanation"),
                hints=[h.replace("\r", "").strip() for h in d.get("hints") or [] if h.strip()])


out = []
for id_, ar, en, ids in CHAPTERS:
    items = []
    for i in ids:
        a = one("h", i)
        assert a and a["text"] and a["explain"] and a["grade"], i
        e = one("en", i)
        items.append({"id": i, "ar": a, **({"en": e} if e else {})})
    out.append(dict(id=id_, title=ar, en=en, items=items))
assert len(CHAPTERS[3][3]) == 42
p = ROOT / "assets/learn/hadith.json"
p.write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")), encoding="utf8")
print(p, p.stat().st_size, [(c["id"], len(c["items"]), sum("en" in i for i in c["items"])) for c in out])
for c in out:
    for i in c["items"]:
        print(c["id"], i["id"], i["ar"]["grade"], i["ar"]["by"].replace("\n", " ")[:60], "|", i["ar"]["title"][:70])
