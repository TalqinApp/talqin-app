#!/bin/bash
# The web build for web.talqin.app (build/web), with Talqin's file hosts when storage.json is there
# (tool/hide_storage.py) and Firebase's web settings when web/firebase.env has them
# (TALQIN_FIREBASE_API_KEY=..., TALQIN_FIREBASE_APP_ID=..., TALQIN_FIREBASE_SENDER_ID=...: public values).
# Then: bash tool/deploy_web.sh
set -euo pipefail
cd "$(dirname "$0")/.."
defines=()
[ -f storage.json ] && defines+=(--dart-define-from-file=storage.json)
if [ -f web/firebase.env ]; then
  while IFS='=' read -r k v; do
    [[ "$k" =~ ^TALQIN_FIREBASE_ ]] && defines+=("--dart-define=$k=$v")
  done < web/firebase.env
fi
nice -n 19 flutter build web --release --no-wasm-dry-run "${defines[@]}"
du -sh build/web
