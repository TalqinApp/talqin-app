"""The streaming model as the phones download it: optimized ahead by onnxruntime, so a phone loads it in half the time
(4 s instead of 9 on a slow one: its own onnxruntime no longer folds and fuses some 8,000 small steps each time the
app opens). The same model: it hears exactly the same, sound by sound with their times, checked here on recorded
clips (and on a phone: 602 of 602 steps the same). Optimized at the "extended" level, which suits any CPU (the "all"
level adds steps for the CPU it runs on).

Writes <out>/model.int8.onnx and tokens.txt, and prints what model.json says of them (tool/bundle_data.py writes it
from STREAM_MODEL_DIR=<out>; or by hand: version, size, sha256). Then upload both to the model's repository on Hugging Face, under a new tag.

Run with a Python that has onnxruntime and sherpa_onnx (~/.venvs/talqin-stream):
  python -I tool/optimize_model.py <model folder> <out folder> <folder of 16 kHz float32 clips (.f32)>
"""
import hashlib
import json
import shutil
import sys
from pathlib import Path

import numpy as np
import onnxruntime as ort
import sherpa_onnx

src, out, clips = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
out.mkdir(parents=True, exist_ok=True)
o = ort.SessionOptions()
o.graph_optimization_level = ort.GraphOptimizationLevel.ORT_ENABLE_EXTENDED
o.optimized_model_filepath = str(out / "model.int8.onnx")
ort.InferenceSession(str(src / "model.int8.onnx"), o, providers=["CPUExecutionProvider"])
shutil.copyfile(src / "tokens.txt", out / "tokens.txt")


def recognizer(folder):
    return sherpa_onnx.OnlineRecognizer.from_zipformer2_ctc(
        tokens=str(folder / "tokens.txt"), model=str(folder / "model.int8.onnx"), num_threads=2, sample_rate=16000,
        feature_dim=80, enable_endpoint_detection=False)


def heard(r, pcm):
    """What it has heard after each 0.1 s, as the app feeds it."""
    s = r.create_stream()
    steps = []
    for k in range(0, len(pcm), 1600):
        s.accept_waveform(16000, pcm[k:k + 1600])
        while r.is_ready(s):
            r.decode_stream(s)
        steps.append(r.get_result_as_json_string(s))
    return steps


before, after = recognizer(src), recognizer(out)
files = sorted(clips.glob("*.f32"))
assert files, f"no clips in {clips}"
for f in files:
    pcm = np.fromfile(f, dtype=np.float32)
    a, b = heard(before, pcm), heard(after, pcm)
    same = sum(x == y for x, y in zip(a, b))
    assert same == len(a), f"{f.name}: {len(a) - same} of {len(a)} steps heard differently"
print(f"{len(files)} clips heard the same, step by step")

model, tokens = (out / "model.int8.onnx").read_bytes(), (out / "tokens.txt").read_bytes()
print(json.dumps({
    "version": hashlib.sha1(model + tokens).hexdigest()[:16],  # as talqin-api names a streaming model (stream.py)
    "size": len(model),
    "sha256": {"model.int8.onnx": hashlib.sha256(model).hexdigest(), "tokens.txt": hashlib.sha256(tokens).hexdigest()},
}, indent=2))
