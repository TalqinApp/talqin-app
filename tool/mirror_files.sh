#!/usr/bin/env bash
# Puts Talqin's files on Hugging Face (the dataset TalqinApp/talqin-files): the app downloads them from there when
# Talqin's own storage does not answer (lib/data/storage.dart). <folder> has the storage's paths: reciters/warsh/...,
# al-shazly/v1, books/v1, tafsir/v1, with README.md and LICENSE.md at its top. One commit a folder (a reciter each);
# a file already there is not sent again. Needs the hf command (pip install huggingface_hub) and HF_TOKEN, a token that
# can write to TalqinApp.
#   tool/mirror_files.sh <folder>
set -euo pipefail
folder=${1:?usage: tool/mirror_files.sh <folder>}
repo=TalqinApp/talqin-files
hf repos create "$repo" --repo-type dataset --public --exist-ok
cd "$folder"
for d in reciters/*/*/ al-shazly/ books/ tafsir/; do
  d=${d%/}
  hf upload "$repo" "$d" "$d" --repo-type dataset --commit-message "$d"
done
hf upload "$repo" . . --repo-type dataset --include README.md --include LICENSE.md --commit-message "README and LICENSE"
