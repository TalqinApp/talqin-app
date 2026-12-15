"""Writes storage.json, for Talqin's own builds (--dart-define-from-file=storage.json; never in git): the file hosts (the
Mushaf pages and the model, the reciters' audio) and the key Cloudflare asks of every request to them, scrambled (each
byte XORed with a random mask), so a search of the app's text finds none of them. A fence against copying links and
casual scraping, not a secret against someone determined: the app has to unscramble them to use them.

The key is read from the file TALQIN_STORAGE_KEY names (it goes into the Cloudflare rule as it is). Never printed.
  TALQIN_STORAGE_KEY=/path/to/storage-key python tool/hide_storage.py <images host> <audio host>
(the hosts: https://..., no slash at the end)
"""
import base64
import json
import os
import secrets
import sys
from pathlib import Path

if len(sys.argv) != 3:
    sys.exit(__doc__)
OUT = Path(__file__).resolve().parents[1] / "storage.json"
data = json.dumps({"images": sys.argv[1], "audio": sys.argv[2], "header": "X-Talqin-Key",
                   "key": Path(os.environ["TALQIN_STORAGE_KEY"]).read_text().strip()}).encode()
mask = secrets.token_bytes(61)  # as long as storage.dart's revealStorage expects
packed = base64.b64encode(mask + bytes(b ^ mask[i % len(mask)] for i, b in enumerate(data))).decode()
OUT.write_text(json.dumps({"TALQIN_STORAGE": packed}) + "\n")
OUT.chmod(0o600)
print("written: storage.json")
