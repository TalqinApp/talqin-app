"""The meanings of the Quran's words, and the reasons of revelation in Warsh numbering, from Tafsir Center's database
(CC BY 4.0, tafsir.net): https://huggingface.co/datasets/tafsircenter/tafsir-mcp-data (quran.db).

The meanings are of the reading of Hafs, and are shown as that: the Hafs ayahs with their own words, in the Hafs count,
and the page says so. They are not put on the Warsh words: the readings differ, some words in their vowels alone.
The ayahs' text: Tanzil's simple text (CC BY 3.0, tanzil.net), as in fawazahmed0/quran-api (ara-quransimple.json).

Writes:
  assets/learn/words.json   {"w": the distinct words, "t": the distinct meanings, "s": per surah, per ayah [its text,
                            [word, meaning * 2 + (1: a known word, grammar or much repeated), word, ...]]}
  assets/learn/asbab.json   per surah, [first ayah, last ayah, [narrations]], Warsh ayahs; the texts as in the tafsirs
                            (quotes in {...}, the sources between ¬ and ¥)
                            Kept only if its own sources' note grades it sahih or hasan, or it is in al-Bukhari or Muslim
                            (graded())

Run:  python3 -I tool/make_learn.py <quran.db> <hafs_simple.json>
"""
import collections
import difflib
import importlib.util
import json
import re
import sqlite3
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location("make_tafsir", ROOT / "tool/make_tafsir.py")
tafsir = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tafsir)

# a meaning that says only what the word is in grammar
GRAMMAR = re.compile(r"^(?:[^\s:]{1,12}\s*:\s*)?(?:و?ال)?(?:حرف|أداة|ضمير|ضميرُ|اسم موصول|اسمُ? موصول|موصول|اسم إشارة|اسم شرط|اسم استفهام|"
                     r"نافية|ناهية|ناسخة|مصدرية|زائدة|شرطية|استفهامية|استفهام|ظرف|ظرفية|لام|فاء|واو|باء|كاف|همزة|للاستفهام|عاطفة|"
                     r"مخففة|مركبة|كلمة مركبة|تفسيرية|موصولة|للنداء|نداء|من أدوات|من حروف|من أخوات|فعل ماض ناقص|فعل ناقص|للتوكيد|توكيد)")


GRAMMAR2 = re.compile(r"^(?:فعل (?:ماض|أمر|مضارع)\S* (?:ناسخ|ناقص)|\S*:? ?يحتمل أن|كان: تأتي|من التوكيدية|لفظ يدل على الشمول|كل: لفظ|اسم يشار|"
                      r"أي مثل ذلك|بعد: نقيض|قبل: نقيض|بعض الشيء: طائفة|الضمير|للتعليل|للنفي|للجمع|جواب|صلة|اسم للاستفهام|يؤتى بها|أي \"عن ما|غير: وردت|من دونه: غيره)")
OFTEN = 60  # a word as often as this in the Quran (Allah, said, the people...) is known: its meaning only when tapped
MARKS = re.compile("[\u064b-\u0652\u0670]")


def letters(t):
    """The bare letters, a final open ta as a closed one: the database writes today's spelling, the text the Mushaf's."""
    return re.sub("[^\u0621-\u064a]", "", re.sub("[\u064b-\u0652\u0670\u0640]", "", t)).replace("ة", "ت")


def strip(t):
    t = t.replace("‌", "").replace("‍", "").replace("﻿", "").replace("‏", "").replace("\r", "")
    t = re.sub("[\uFB50-\uFDCF\uFE70-\uFEFC]+", lambda m: unicodedata.normalize("NFKC", m[0]), t)  # letters typed as their shapes
    return re.sub(r"[ \t]+", " ", re.sub(r"\s*\n\s*", " ", t)).strip()


def words(db, text):
    """Hafs, as the database has it: each ayah, its words and their meanings. Nothing is moved to the Warsh text."""
    meaning = {(s, a, w): strip(m or "") for s, a, w, m in db.execute("select surahNo, ayahNo, wordNo, meaning from word_content_meaning")}
    ayahs = {(v["chapter"], v["verse"]): v["text"] for v in text}
    basmala = ayahs[1, 1]
    of = collections.defaultdict(list)
    last = ""
    for s, a, n, w in db.execute("select surahNo, ayahNo, wordNo, word from word_content_rasm order by id"):
        m = meaning.get((s, a, n), "")
        if re.match("^(ا|أ)نظر ما قبلها", MARKS.sub("", m)):
            m = last  # "see the one before it"
        last = "" if m in ("-", ".") else m
        of[s, a].append((w.strip(), last))
    often = collections.Counter(w for x in of.values() for w, _ in x)
    many = collections.Counter(m for x in of.values() for _, m in x)
    place = ({}, {})  # the distinct words, the distinct meanings
    out = [[] for _ in range(114)]
    spelled = []
    for (s, a), ws in sorted(of.items()):
        t = ayahs[s, a]
        if a == 1 and s not in (1, 9):  # this text has the basmala before the first ayah
            first = " ".join(t.split()[:4])
            assert letters(first) == letters(basmala), (s, first)
            t = " ".join(t.split()[4:])
        # the same ayah in both: its letters, but for a word or two spelled in two ways
        x, y = letters("".join(w for w, _ in ws)), letters(t)
        if x != y:
            spelled.append((s, a))
            assert difflib.SequenceMatcher(None, x, y, autojunk=False).ratio() > 0.9, (s, a, x, y)
        row = []
        for w, m in ws:
            assert m, (s, a, w)
            plain = MARKS.sub("", m)
            known = bool(GRAMMAR.match(plain) or GRAMMAR2.match(plain) or often[w] >= OFTEN or many[m] >= OFTEN)
            row += [place[0].setdefault(w, len(place[0])), place[1].setdefault(m, len(place[1])) * 2 + known]
        out[s - 1].append([t, row])
    print("ayahs", len(of), "spelled in two ways", spelled)
    return {"w": list(place[0]), "t": list(place[1]), "s": out}


# slips in the database's text: a brace not closed or not opened; a piece of 2:135's entry at the end of 2:125's
FIXES = {(3, 128): [('مِنَ الْأَمْرِ شَيْءٌ". واللفظ لمسلم', 'مِنَ الْأَمْرِ شَيْءٌ}". واللفظ لمسلم')],
         (5, 59): [("إِلَّا أَنْ آمَنَّا بِاللَّهِ", None)],
         (24, 3): [("عَلَى الْمُؤْمِنِينَ (3) فَقَالَ رَسُولُ", "عَلَى الْمُؤْمِنِينَ (3)} فَقَالَ رَسُولُ")]}


def graded(t):
    """Its own takhrij (between the marks the app reads as notes) grades it sahih or hasan, or it is in al-Bukhari or
    Muslim, or it says where in the book that was said."""
    notes = re.sub("[\u064b-\u0652\u0670]", "", " ".join(re.findall("¬(.*?)¥", t, re.S)))
    notes = re.sub("الحسن|غير صحيح|رجال الصحيح|الأدب المفرد", "", notes)
    return bool(re.search("البخاري|للبخاري|مسلم|صحيح|صححه|حسن|جيد|سبق تخريجه|وتخريجه هناك", notes)) and "يحتمل التحسين" not in notes


def asbab(db, quran):
    m, _ = tafsir.build_map(quran, db)
    out = [[] for _ in range(114)]
    for s, a, t in db.execute("select surahNo, ayahNo, nozoolInfo from ayah_content_nozool order by surahNo, ayahNo"):
        t = tafsir.clean(t)
        for old, new in FIXES.get((s, a), []):
            if new:
                assert t.count(old) >= 1, (s, a)
                t = t.replace(old, new)
        if (s, a) == (2, 125):
            t = t[:t.index("\nقال تعالى: {وَقَالُوا كُونُوا هُودًا")]
        lines = [x for x in t.split("\n") if not re.match(r"^سورة \S+( \S+)?$", x.strip())]
        last = a
        # its first line is the ayahs themselves ("قوله تعالى: {...}"): the app shows them in Warsh
        if re.match(r"^(قوله|قال|وقال|وقوله)? ?(تعالى)? ?:? ?\{[^}]*\}[^ء-ي]*(\[[^\]]*\])?[^ء-ي]*$", lines[0]) or re.match(r"^(قوله|قال) (تعالى|سبحانه)", lines[0]):
            nums = [int(x) for x in re.findall(r"\(\s*(\d+)\s*\)", lines[0].split("[")[0])]
            if nums and all(a <= n < a + 60 for n in nums):
                last = max(nums)
            lines = lines[1:]
        else:
            print("no ayah line:", s, a, lines[0][:110])
        body = "\n".join(lines).strip()
        parts = [p.strip() for p in re.split(r"(?:^|\n)\s*\*?\s*\d+\s*-\s*", body) if p.strip()]
        mine = [w for w, hs in m[s].items() if any(a <= h <= last for h in hs)]
        assert mine, (s, a)
        for p in parts:
            if not graded(p):
                print("left out (not graded in the book):", s, a, p[:60].replace("\n", " "), "...", p[-60:].replace("\n", " "))
        parts = [p for p in parts if graded(p)]
        if parts:
            out[s - 1].append([min(mine), max(mine), [re.sub(r"\n{2,}", "\n", p) for p in parts]])
    return out


def main():
    db = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
    quran = json.load(open(ROOT / "assets/riwayat/warsh/quran.json", encoding="utf-8"))
    w = words(db, json.load(open(sys.argv[2], encoding="utf-8"))["quran"])
    a = asbab(db, quran)
    for name, j in (("words", w), ("asbab", a)):
        p = ROOT / f"assets/learn/{name}.json"
        p.write_text(json.dumps(j, ensure_ascii=False, separators=(",", ":")), encoding="utf8")
        print(p, p.stat().st_size)
    print("words", sum(len(x[1]) // 2 for y in w["s"] for x in y), "texts", len(w["t"]))
    print("asbab", sum(len(x) for x in a), "narrations", sum(len(e[2]) for x in a for e in x))


if __name__ == "__main__":
    main()
