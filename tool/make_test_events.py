"""Real messages of the API for the screen tests (test/screens_test.dart): a recording sent to a running API as a
file, once with mistake detection (verdicts) and once following, saved as memorize_events.json and follow_events.json
([{from: "server", msg: ...}]).

Run with talqin-api's Python environment, the API running (./run.sh ...):
  python tool/make_test_events.py <recording.flac or .wav> <seconds> <surah> <out folder> [http://localhost:8000]
"""
import asyncio
import json
import subprocess
import sys

import numpy as np
import websockets

audio_file, seconds, sura, out = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
api = (sys.argv[5] if len(sys.argv) > 5 else "http://localhost:8000").replace("http", "ws", 1)
pcm = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-t", seconds, "-i", audio_file, "-ac", "1", "-ar", "16000",
                                    "-f", "f32le", "-"], capture_output=True, check=True).stdout, np.float32)
words = json.load(open(f"{out}/quran.json", encoding="utf-8"))["words"]
first = next(w for w, x in enumerate(words) if x[1] == sura)


async def recite(check):
    msgs = []
    async with websockets.connect(f"{api}/v1/riwayat/warsh/recite", max_size=None) as ws:
        await ws.send(json.dumps({"type": "start", "source": "file", "word": first, "check": check}))
        for k in range(0, len(pcm), 16000):
            await ws.send(pcm[k:k + 16000].tobytes())
        await ws.send(json.dumps({"type": "stop"}))
        async for m in ws:
            msg = json.loads(m)
            msgs.append({"from": "server", "msg": msg})
            if msg["type"] == "done":
                break
    return msgs


for check, name in ((True, "memorize_events.json"), (False, "follow_events.json")):
    msgs = asyncio.run(recite(check))
    json.dump(msgs, open(f"{out}/{name}", "w", encoding="utf-8"), ensure_ascii=False)
    pieces = [m["msg"] for m in msgs if m["msg"]["type"] == "piece"]
    flagged = sum(1 for p in pieces for w in p.get("words", []) if w["v"] != "ok")
    print(f"{name}: {len(pieces)} phrases, {flagged} words flagged")
