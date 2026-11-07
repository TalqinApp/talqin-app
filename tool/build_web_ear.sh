#!/bin/bash
# The web build's ear (web_ear/worker.ts): bundled with @talqin/tracker (talqin-api/packages/tracker, next to this
# repo) into web/ear/worker.js, beside sherpa-onnx's WebAssembly runtime (web/ear/sherpa-onnx, from talqin-web).
# Run after changing the worker or the TypeScript tracker:  bash tool/build_web_ear.sh
set -euo pipefail
cd "$(dirname "$0")/.."
TRACKER=../talqin-api/packages/tracker
node "$TRACKER/node_modules/esbuild/bin/esbuild" web_ear/worker.ts --bundle --format=iife --target=es2020 --minify \
  --alias:@talqin/tracker="$TRACKER/src/index.ts" --log-level=warning --outfile=web/ear/worker.js
mkdir -p web/ear/sherpa-onnx
for f in LICENSE sherpa-onnx-asr.js sherpa-onnx-wasm-main-asr.js sherpa-onnx-wasm-main-asr.wasm sherpa-onnx-wasm-main-asr.data; do
  [ -f "web/ear/sherpa-onnx/$f" ] || cp "../talqin-web/public/sherpa-onnx/$f" web/ear/sherpa-onnx/
done
ls -la web/ear/worker.js
