"""The data that comes inside the app, so it works with no server: assets/riwayat/<id>/
  info.json, quran.json, sounds.json   what the API answers (GET /v1/riwayat/<id>, .../quran, .../sounds), built by
                                       talqin-api's own code, byte for byte
  quran.etag, sounds.etag              the API's tags for them: a server with the same texts sends nothing again
  model.json                           where the streaming model is downloaded from (storage:model/<version>/...:
                                       Talqin's R2 bucket, its host scrambled in the app, lib/data/storage.dart), with
                                       each file's size and SHA-256, checked by the app: the copy optimized ahead
                                       (tool/optimize_model.py: loads in half the time, hears the same)

Run with talqin-api's Python environment, after a new Mushaf index or a new streaming model:
  STREAM_MODEL_DIR=<streaming model folder> APP_MODEL_DIR=<its optimized copy> python tool/bundle_data.py \
      <talqin-api folder> <vocab.json> [model/v1.1-opt]
"""
import hashlib
import json
import os
import sys
import urllib.request
from pathlib import Path

api = Path(sys.argv[1]).resolve()
vocab = json.load(open(sys.argv[2], encoding="utf-8"))
# the model's folder in Talqin's files (R2): checked there with the key Cloudflare asks (the file
# TALQIN_STORAGE_KEY names, tool/hide_storage.py); written in model.json as storage:<folder>/<file>, the host not in clear
folder = (sys.argv[3] if len(sys.argv) > 3 else "model/v1.1-opt").strip("/")
STORAGE = os.environ["TALQIN_STORAGE_IMAGES"]  # https://..., no slash at the end
storage_key = Path(os.environ["TALQIN_STORAGE_KEY"]).read_text().strip()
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
# the copy the phones download: optimized ahead (else the server's own)
app_dir = Path(os.environ.get("APP_MODEL_DIR", stream.dir))
files = {f: (app_dir / f).read_bytes() for f in ("model.int8.onnx", "tokens.txt")}
sha = {}
for f, body in files.items():  # the files in R2 are this very model
    local = hashlib.sha256(body).hexdigest()
    req = urllib.request.Request(f"{STORAGE}/{folder}/{f}", headers={"X-Talqin-Key": storage_key})
    there = hashlib.sha256(urllib.request.urlopen(req).read()).hexdigest()
    assert there == local, f"{f} in R2 ({folder}) differs from {app_dir / f}"
    sha[f] = local
# the server's copy as the API itself answers it (GET /v1/riwayat/<id>): the app's second source
info = {"id": r.id, "name": r.name, "short": r.short, "model": {"name": r.model, "device": "", "int8": False},
        "stream": {"name": stream.name, "version": stream.version, "size": stream.size,
                   "model": f"/v1/files/stream/{stream.version}/model.int8.onnx",
                   "tokens": f"/v1/files/stream/{stream.version}/tokens.txt"}}
(out / "info.json").write_text(json.dumps(info, ensure_ascii=False))
version = hashlib.sha1(files["model.int8.onnx"] + files["tokens.txt"]).hexdigest()[:16]  # as stream.py names one
model = {"name": stream.name, "version": version, "size": len(files["model.int8.onnx"]),
         "model": f"storage:{folder}/model.int8.onnx", "tokens": f"storage:{folder}/tokens.txt", "sha256": sha}
(out / "model.json").write_text(json.dumps(model, indent=2))
print(f"{out}: " + ", ".join(f"{p.name} {p.stat().st_size // 1024} KB" for p in sorted(out.iterdir())))
