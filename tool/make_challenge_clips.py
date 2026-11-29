"""Readers' own recordings for the challenges' test on real recitations (test/challenge_clips_test.dart): a bundle as
talqin-api's packages/tracker wants it (test:hearing), from the dashboard's database copy and its audio.

A shared recording is kept as its phrases (<recording>/<n>.flac, the server cut them at the pauses). For each one,
its first phrases (60 seconds at most) when they are all in one surah and cover two ayahs or more in order, joined
with 0.4 s of silence between them: as the reader recited them, the long pauses left out. Written: the 16 kHz audio
(<name>.f32), its first word (recordings.json), and what the app heard in it then (meta.json: the surah, the first and
last ayah, the words). The labels are the app's own, not reviewed: the test leaves out a clip whose ayahs it does not
hear again.

Run:  python3 -I tool/make_challenge_clips.py <database.sqlite3> <new_recordings folder> <bundle dir> [how many]
then, in talqin-api/packages/tracker:
      npm run test:hearing -- <talqin-mobile>/web/ear/sherpa-onnx <model folder> <bundle dir>
and   TALQIN_CLIPS=<bundle dir> flutter test test/challenge_clips_test.dart
"""
import json
import shutil
import sqlite3
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SR = 16000
GAP = b"\x00\x00\x00\x00" * int(0.4 * SR)  # 0.4 s of silence, as float32
db, audio, out = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
want = int(sys.argv[4]) if len(sys.argv) > 4 else 60
out.mkdir(parents=True, exist_ok=True)

words = json.loads((ROOT / "assets/riwayat/warsh/quran.json").read_text(encoding="utf-8"))["words"]
json.dump({"sura": [w[1] for w in words], "ayah": [w[2] for w in words]}, open(out / "words.json", "w"))
shutil.copy(ROOT / "assets/riwayat/warsh/sounds.json", out / "sounds.json")

c = sqlite3.connect(db)
phrases = defaultdict(list)  # a recording's phrases, in order: (n, sura, first ayah, last ayah, first word, last word)
who = {}  # its reader (or the guest's install)
for rec, n, sura, a0, a1, w0, w1, reader, device in c.execute(
        "select recording, n, sura_no, ayah_from, ayah_to, word_from, word_to, reader_id, device "
        "from newrecordings_newrecording where word_from is not null and word_to is not null order by recording, n"):
    phrases[rec].append((n, sura, a0, a1, w0, w1))
    who[rec] = reader or device or rec


def pcm(flac):
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", str(flac), "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"],
                       capture_output=True)
    return r.stdout if r.returncode == 0 else None


picked, recordings, meta, readers = 0, [], {}, defaultdict(int)
for rec, ph in sorted(phrases.items()):
    if picked >= want:
        break
    if readers[who[rec]] >= 4:  # many readers, not a few of them many times
        continue
    take, chunks, seconds = [], [], 0.0
    for p in ph:
        f = audio / rec / f"{p[0]}.flac"
        if not f.exists() or (take and (p[1] != take[0][1] or p[2] < take[-1][2])):
            break  # a phrase missing, another surah, or going back: the clip ends before it
        a = pcm(f)
        if not a or seconds + len(a) / 4 / SR > 60:
            break
        take.append(p)
        chunks.append(a)
        seconds += len(a) / 4 / SR + 0.4
    if len(take) < 2 or max(p[3] for p in take) - min(p[2] for p in take) < 1:
        continue
    name = rec
    (out / f"{name}.f32").write_bytes(GAP.join(chunks) + GAP)
    readers[who[rec]] += 1
    picked += 1
    recordings.append({"name": name, "first": min(p[4] for p in take)})
    meta[name] = {"sura": take[0][1], "first": min(p[2] for p in take), "last": max(p[3] for p in take),
                  "w0": min(p[4] for p in take), "w1": max(p[5] for p in take), "seconds": round(seconds, 1)}
json.dump(recordings, open(out / "recordings.json", "w"))
json.dump(meta, open(out / "meta.json", "w"), indent=1)
print(f"{picked} clips from {len([r for r in readers if readers[r]])} readers, "
      f"{sum(m['seconds'] for m in meta.values()):.0f} s -> {out}")
