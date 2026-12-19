#!/usr/bin/env bash
# Puts Talqin's files on Hugging Face (the dataset TalqinApp/talqin-files): the app downloads them from there when
# Talqin's own storage does not answer (lib/data/storage.dart). <folder> has the storage's paths: reciters/warsh/...,
# al-shazly/v1, books/v1, tafsir/v1, with README.md and LICENSE.md at its top. A file already there is not sent again.
# Needs the hf command (pip install huggingface_hub) and HF_TOKEN, a token that can write to TalqinApp.
#   tool/mirror_files.sh <folder>
set -euo pipefail
folder=${1:?usage: tool/mirror_files.sh <folder>}
hf repo create TalqinApp/talqin-files --repo-type dataset --exist-ok
hf upload-large-folder TalqinApp/talqin-files "$folder" --repo-type dataset
