"""Checks lib/data/hizbs.dart against the app's text: run from the repo, `python3 tool/check_hizbs.py`.

Every hizb start must be a whole ayah that starts at a ۞ sign (the text marks each eighth of a hizb) or at a surah, the
odd hizbs must start where the text's juz do, and each start must begin a Kufan ayah too (the scanned Mushaf's count).
"""
import json
import re
import sys

starts = [tuple(map(int, m)) for m in re.findall(r"\((\d+), (\d+)\)", open("lib/data/hizbs.dart").read())]
q = json.load(open("assets/riwayat/warsh/quran.json"))
words, pages = q["words"], q["pages"]
kufan = set(json.load(open("assets/mushafs/warsh6236/ayat.json"))["starts"])

first, signs, juz = {}, set(), {}
for i, (text, sura, ayah) in enumerate(words):
    first.setdefault((sura, ayah), i)
    if "۞" in text:
        signs.add((sura, ayah))
for key, (_, j) in pages.items():
    juz.setdefault(j, tuple(map(int, key.split(":"))))

bad = []
if len(starts) != 60 or starts != sorted(starts):
    bad.append(f"{len(starts)} starts, or out of order")
for h, (s, a) in enumerate(starts, 1):
    if (s, a) not in first:
        bad.append(f"hizb {h}: no ayah {s}:{a}")
        continue
    if not (a == 1 or (s, a) in signs):
        bad.append(f"hizb {h}: {s}:{a} has no ۞")
    if h % 2 and juz.get((h + 1) // 2) != (s, a):
        bad.append(f"hizb {h}: juz {(h + 1) // 2} starts at {juz.get((h + 1) // 2)}, not {s}:{a}")
    if first[(s, a)] not in kufan and (s, a) != (1, 1):  # the Fatiha: its basmala begins the Kufan count
        bad.append(f"hizb {h}: {s}:{a} is inside a Kufan ayah")
print("\n".join(bad) or "all 60 hizb starts check out")
sys.exit(1 if bad else 0)
