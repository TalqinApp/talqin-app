"""The meanings of the Quran's words and the reasons of revelation, in Warsh numbering, from Tafsir Center's database
(CC BY 4.0, tafsir.net): https://huggingface.co/datasets/tafsircenter/tafsir-mcp-data (quran.db).

Both are made there on the Hafs text. Each Warsh word gets the meaning of the Hafs word at its place: the two texts
aligned on their letters, as for the ayah map (make_tafsir.py). Where the Hafs word has other letters, it is
kept, and the app says that the meaning is that word's.

Writes:
  assets/learn/words.json   {"t": the distinct meanings, "s": per surah {"w": per Warsh word (no basmala) its meaning's
                            place in t (-1: none), "g": the places of the words shown only when tapped (prepositions,
                            pronouns, the most repeated words), "d": place: the Hafs word, where its letters differ}}
  assets/learn/asbab.json   per surah, [first ayah, last ayah, [narrations]], Warsh ayahs; the texts as in the tafsirs
                            (quotes in {...}, the sources between ¬ and ¥)
                            Kept only if its own sources' note grades it sahih or hasan, or it is in al-Bukhari or Muslim
                            (graded())

Run:  python3 -I tool/make_learn.py <quran.db>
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
# Hafs words written otherwise in the Warsh text, the same words (read in the list of all that differ)
SPELLING = set("""كلام والدة والدتك بالليل وبالليل أفإن كلالة واللاتي اللاتي واللذان اللذين فما لهؤلاء ما لهذا أفئدتهم أفئدة ومحياي ووري
بالغوه بالغيه بالغة ولايتهم بلاغ بلاغا كلاهما ونأى فأووا ورأى لاهية كالحون فلانا اللائي واللائي ولات وراء أإذا وطئا لنسفعن ننجي""".split()) | {"فإن لم"}
MARKS = re.compile("[\u064b-\u0652\u0670]")


def letters(w):
    """The word's letters (tafsir.letters), the Maghribi final ya and the stray spaces of the Warsh font's text too."""
    return re.sub("[^\u0621-\u064a]", "", tafsir.letters(w.replace("\u06d2", "\u064a")))


def sound(w):
    """The letters that make it another word, not another spelling: long vowels, doubled letters and the final ta left
    out (the first letter kept: ya'malun and ta'malun are two words)."""
    w = w.replace("ص", "س")
    if len(w) > 2 and w[0] in "وف" and w[1] != w[0]:
        w = w[1:]
    return w[:1] + re.sub(r"(.)\1", r"\1", re.sub("[وي]", "", w[1:])).rstrip("هت")


def alifs_warsh(w):
    """How many long a's a Warsh word has inside (the small alif or the letter; not the article's nor the last one)."""
    b = re.sub("[^\u0621-\u064a\u0670]", "", re.sub("[\u064b-\u0652]", "", w))
    b = re.sub("[يى]\u0670$", "", b)
    b = re.sub("ا$", "", re.sub("وا$", "و", b))
    return len(re.findall("(?<=.)(?:ا\u0670|\u0670ا|ا|\u0670)", re.sub("^[وفبكل]?(?:ا?ل|لل)(?=..)", "", b)))


def alifs_hafs(w):
    w = re.sub("ا$", "", re.sub("وا$", "و", w))
    return len(re.findall("(?<=.)ا", re.sub("^[وفبكل]?(?:ال|لل)(?=..)", "", w)))


# words whose long a the two texts only write differently
NO_ALIF = re.compile("[أآإءئؤ/]|ذلك|هذ|هكذا|لكن|إله|الرحمن|للرحمن|بالرحمن|الذي|التي|والدي|زكريا|^لا[^ه]|^إ?ل?ه[اؤ]|^ها")


def strip(t):
    t = t.replace("‌", "").replace("‍", "").replace("﻿", "").replace("‏", "").replace("\r", "")
    t = re.sub("[\uFB50-\uFDCF\uFE70-\uFEFC]+", lambda m: unicodedata.normalize("NFKC", m[0]), t)  # letters typed as their shapes
    return re.sub(r"[ \t]+", " ", re.sub(r"\s*\n\s*", " ", t)).strip()


def words(db, quran):
    meaning = {(s, a, w): strip(m or "") for s, a, w, m in db.execute("select surahNo, ayahNo, wordNo, meaning from word_content_meaning")}
    hafs = {s: [] for s in range(1, 115)}
    for s, a, n, w in db.execute("select surahNo, ayahNo, wordNo, word from word_content_rasm order by id"):
        if not (s == 1 and a == 1):
            m = meaning.get((s, a, n), "")
            if re.match("^(ا|أ)نظر ما قبلها", MARKS.sub("", m)) and hafs[s]:
                m = hafs[s][-1][1]  # "see the one before it"
            hafs[s].append((letters(w), m, w))
    mine, raw = {s: [] for s in range(1, 115)}, {s: [] for s in range(1, 115)}
    for w, s, a in quran["words"]:
        if a > 0:
            mine[s].append((a, letters(w)))
            raw[s].append(w)
    often = collections.Counter(w for s in mine.values() for _, w in s)
    texts, place = [], {}
    out, seen = [], collections.Counter()
    for s in range(1, 115):
        w, h = [x[1] for x in mine[s]], [x[0] for x in hafs[s]]
        got, differ = [""] * len(w), {}
        for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, w, h, autojunk=False).get_opcodes():
            for k in range(i1, i2):
                if op == "equal":
                    got[k] = hafs[s][j1 + k - i1][1]
                    theirs = hafs[s][j1 + k - i1][2]
                    if not NO_ALIF.search(theirs) and alifs_warsh(raw[s][k]) != alifs_hafs(theirs):
                        differ[k] = theirs
                elif i2 - i1 == j2 - j1:
                    got[k] = hafs[s][j1 + k - i1][1]
                    if sound(w[k]) != sound(h[j1 + k - i1]):
                        differ[k] = hafs[s][j1 + k - i1][2]
                elif j2 > j1:  # words joined in one text and apart in the other: the stretch's meanings
                    part = range(j1 + (k - i1) * (j2 - j1) // (i2 - i1), max(j1 + (k - i1) * (j2 - j1) // (i2 - i1) + 1, j1 + (k + 1 - i1) * (j2 - j1) // (i2 - i1)))
                    got[k] = " ".join(dict.fromkeys(hafs[s][j][1] for j in part))
            if op != "equal":
                if len(sys.argv) > 2:
                    print(s, mine[s][i1][0] if i1 < len(w) else "", op, w[i1:i2], h[j1:j2])
        ids, grammar = [], []
        for k, m in enumerate(got):
            m = "" if m in ("-", ".") else m
            if m and m not in place:
                place[m] = len(texts)
                texts.append(m)
            ids.append(place[m] if m else -1)
            plain = MARKS.sub("", m)
            if m and (GRAMMAR.match(plain) or GRAMMAR2.match(plain) or often[w[k]] >= OFTEN):
                grammar.append(k)
            else:
                seen[m] += 1
        differ = {k: v for k, v in differ.items() if v.strip() not in SPELLING}
        out.append({"w": ids, "g": grammar, "d": differ})
    # a meaning given again and again is of a known word too
    many = {place[m] for m, n in collections.Counter(texts[i] for s in out for i in s["w"] if i >= 0).items() if n >= OFTEN}
    for s in out:
        s["g"] = sorted({*s["g"], *(k for k, i in enumerate(s["w"]) if i in many)})
    return {"t": texts, "s": out}, seen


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
    w, seen = words(db, quran)
    a = asbab(db, quran)
    for name, j in (("words", w), ("asbab", a)):
        p = ROOT / f"assets/learn/{name}.json"
        p.write_text(json.dumps(j, ensure_ascii=False, separators=(",", ":")), encoding="utf8")
        print(p, p.stat().st_size)
    n = [x for s in w["s"] for x in s["w"]]
    print("words", len(n), "none", n.count(-1), "grammar", sum(len(s["g"]) for s in w["s"]), "differ", sum(len(s["d"]) for s in w["s"]), "texts", len(w["t"]))
    print("asbab", sum(len(x) for x in a), "narrations", sum(len(e[2]) for x in a for e in x))
    return seen


if __name__ == "__main__":
    seen = main()
    if len(sys.argv) > 2:
        print(seen.most_common(260))
