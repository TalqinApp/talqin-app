"""Writes lib/data/storage_hidden.dart: Talqin's file hosts (the Mushaf pages and the model, the reciters' audio) and
the key Cloudflare asks of every request to them, scrambled (each byte XORed with a random mask), so a search of the
app's text finds none of them. A fence against copying links and casual scraping, not a secret against someone
determined: the app has to unscramble them to use them.

The key is read from /path/to/storage-key (made here the first time: 40 random
letters and digits; its README says what it is for). It goes into the Cloudflare rule as it is, and never into a repo
in clear. It is never printed.
  python tool/hide_storage.py
"""
import os
import secrets
import string
from pathlib import Path

KEY_FILE = Path("/path/to/storage-key")  # its README says what it is for
OUT = Path(__file__).resolve().parents[1] / "lib" / "data" / "storage_hidden.dart"
VALUES = {
    "hiddenImages": "https://quran-images.talqin.app",
    "hiddenAudio": "https://reciters.talqin.app",
    "hiddenHeader": "X-Talqin-Key",
}

if not KEY_FILE.exists():
    KEY_FILE.parent.mkdir(parents=True, exist_ok=True)
    alphabet = string.ascii_letters + string.digits
    key = "".join(secrets.choice(alphabet) for _ in range(40))
    fd = os.open(KEY_FILE, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(fd, "w") as f:
        f.write(key + "\n")
    print(f"a new key: {KEY_FILE} (put it in the Cloudflare rule)")
key = KEY_FILE.read_text().strip()
VALUES["hiddenKey"] = key

mask = list(secrets.token_bytes(61))


def scrambled(text: str) -> str:
    data = text.encode()
    return ", ".join(str(b ^ mask[i % len(mask)]) for i, b in enumerate(data))


lines = [
    "// Made by tool/hide_storage.py: Talqin's file hosts and the key Cloudflare asks of every request to them,",
    "// scrambled (storage.dart unscrambles them). Do not edit; run the tool again.",
    "",
    f"const storageMask = [{', '.join(map(str, mask))}];",
]
for name, text in VALUES.items():
    lines.append(f"const {name} = [{scrambled(text)}];")
OUT.write_text("\n".join(lines) + "\n")
print(f"written: {OUT.relative_to(Path(__file__).resolve().parents[1])}")
