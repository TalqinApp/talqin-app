"""The data that comes inside the app, so it works with no server: assets/riwayat/<id>/
  info.json, quran.json, sounds.json   what the API answers (GET /v1/riwayat/<id>, .../quran, .../sounds), built by
                                       talqin-api's own code, byte for byte
  quran.etag, sounds.etag              the API's tags for them: a server with the same texts sends nothing again
  model.json                           where the streaming model is downloaded from (Talqin's R2 bucket behind
                                       quran-images.talqin.app, model/<version>/), with each file's size and SHA-256,
                                       checked by the app

Run with talqin-api's Python environment, after a new Mushaf index or a new streaming model:
  STREAM_MODEL_DIR=<streaming model folder> python tool/bundle_data.py <talqin-api folder> <vocab.json> \
      [https://quran-images.talqin.app/model/v1.1]
"""
import hashlib
import json
import sys
import urllib.request
from pathlib import Path

api = Path(sys.argv[1]).resolve()
vocab = json.load(open(sys.argv[2], encoding="utf-8"))
hub = (sys.argv[3] if len(sys.argv) > 3 else "https://quran-images.talqin.app/model/v1.1").rstrip("/")
sys.path.insert(0, str(api))
from talqin.locate import Locator  # noqa: E402
from talqin.quran import Quran  # noqa: E402
from talqin.riwayat import served  # noqa: E402
from talqin.stream import load, sounds  # noqa: E402

r = served()[0]
out = Path(__file__).resolve().parents[1] / "assets" / "riwayat" / r.id
out.mkdir(parents=True, exist_ok=True)


def packed(name, data):
    """As the API sends it (routes.py packed): the same bytes, and so the same ETag."""
    body = json.dumps(data, ensure_ascii=False).encode()
    (out / f"{name}.json").write_bytes(body)
    (out / f"{name}.etag").write_text(f'"{hashlib.sha1(body).hexdigest()[:16]}"')


quran = Quran(vocab, r)
loc = Locator(quran)
istiadha = quran.encode(" ".join(t for _, t in quran.istiadha).split())
stream = load(r, vocab)
assert stream, "the streaming model is needed (STREAM_MODEL_DIR)"
packed("quran", quran.display())
packed("sounds", sounds(quran, loc, istiadha))
manifest = json.load(urllib.request.urlopen(f"{hub}/manifest.json"))
for f in ("model.int8.onnx", "tokens.txt"):  # the files on the hub are this very model
    local = hashlib.sha256((stream.dir / f).read_bytes()).hexdigest()
    assert manifest["files"][f]["sha256"] == local, f"{f} on the hub differs from {stream.dir / f}"
info = {"id": r.id, "name": r.name, "short": r.short, "model": {"name": r.model, "device": "", "int8": False},
        "stream": {"name": stream.name, "version": stream.version, "size": stream.size,
                   "model": f"{hub}/model.int8.onnx", "tokens": f"{hub}/tokens.txt"}}
(out / "info.json").write_text(json.dumps(info, ensure_ascii=False))
model = {"name": stream.name, "version": stream.version, "size": stream.size, "model": f"{hub}/model.int8.onnx",
         "tokens": f"{hub}/tokens.txt", "sha256": {f: v["sha256"] for f, v in manifest["files"].items()}}
(out / "model.json").write_text(json.dumps(model, indent=2))
print(f"{out}: " + ", ".join(f"{p.name} {p.stat().st_size // 1024} KB" for p in sorted(out.iterdir())))
