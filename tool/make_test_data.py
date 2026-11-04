"""The API's answers as files, for the app's screen tests (test/screens_test.dart) without a running server:
info.json (GET /v1/riwayat/warsh), quran.json (.../quran) and sounds.json (.../sounds), built by talqin-api's own code.

Run with talqin-api's Python environment:
  STREAM_MODEL_DIR=<streaming model folder> python tool/make_test_data.py <talqin-api folder> <out folder> [vocab.json]
then:  TALQIN_TEST_DATA=<out folder> flutter test test/screens_test.dart
"""
import json
import sys
from pathlib import Path

api, out = Path(sys.argv[1]).resolve(), Path(sys.argv[2])
sys.path.insert(0, str(api))
from talqin.locate import Locator  # noqa: E402
from talqin.quran import Quran  # noqa: E402
from talqin.riwayat import served  # noqa: E402
from talqin.stream import load, sounds  # noqa: E402

out.mkdir(parents=True, exist_ok=True)
r = served()[0]
vocab_file = Path(sys.argv[3]) if len(sys.argv) > 3 else r.model_dir() / "vocab.json"
vocab = json.load(open(vocab_file, encoding="utf-8"))
quran = Quran(vocab, r)
loc = Locator(quran)
istiadha = quran.encode(" ".join(t for _, t in quran.istiadha).split())
stream = load(r, vocab)
info = {"id": r.id, "name": r.name, "short": r.short, "model": {"name": r.model, "device": "cpu", "int8": True},
        "stream": stream.info() if stream else None}
json.dump(info, open(out / "info.json", "w", encoding="utf-8"), ensure_ascii=False)
json.dump(quran.display(), open(out / "quran.json", "w", encoding="utf-8"), ensure_ascii=False)
if stream:
    json.dump(sounds(quran, loc, istiadha), open(out / "sounds.json", "w", encoding="utf-8"), ensure_ascii=False)
print(f"{out}: info.json, quran.json{', sounds.json' if stream else ''}")
