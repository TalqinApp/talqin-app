#!/bin/bash
# The Shathili Mushaf's pages inside the app (assets/mushafs/shathili/pages), from its scans (1488 x 2207 webp,
# page001.webp ... page606.webp, grey in 4 shades): each page's text alone, inside the lines round it (x 48-1441,
# y 49-2161), 1000 px wide (1000 x 1516), lossless; pages 1 and 2 whole, 1000 wide, white above and below to the same
# size. The frame the app draws round the others is page 193's own, its bottom side left out (frame.webp: its ink in
# the alpha; the page and juz go there). Then every page is checked against its scan: no pixel that is ink there (darker than half) may be paper here
# (lighter than 80%).
# The word boxes are moved to these pages by tool/shathili_boxes_1000.py (after tool/make_kufan_boxes.py with
# --size 1488x2207 --pages 606 --ink-taps); then tool/shathili_clear_edges.py takes away the bits of the frame's lines
# left at the pages' edges. The app no longer has them inside (2026-12-25): they go to Talqin's files, al-shazly/v2.
#
#   tool/make_shathili_pages.sh <folder of the scans>
set -euo pipefail
HD=${1:?the folder of the scans}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=$ROOT/assets/mushafs/shathili/pages
mkdir -p "$OUT"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
lost=0
for i in $(seq 1 606); do
  p=$(printf "%03d" "$i")
  if [ "$i" -le 2 ]; then crop=(); pad=(-background white -gravity center -extent 1000x1516)
  else crop=(-crop 1393x2112+48+49 +repage); pad=(); fi
  magick "$HD/page$p.webp" "${crop[@]}" -resize 1000x "${pad[@]}" -colorspace Gray -colors 4 \
    -define webp:lossless=true -define webp:method=6 "$OUT/page$p.webp"
  magick "$HD/page$p.webp" "${crop[@]}" -resize 1000x "${pad[@]}" -colorspace Gray "$TMP/a.png"
  n=$(magick "$TMP/a.png" -threshold 50% -negate \( "$OUT/page$p.webp" -colorspace Gray -threshold 80% \) \
    -compose multiply -composite -format "%[fx:round(mean*w*h)]" info:)
  if [ "$n" != 0 ]; then echo "page $p: $n ink pixels lost"; lost=1; fi
done
magick "$HD/page193.webp" -crop 1488x2161+0+0 +repage -colorspace Gray -fill white -draw "rectangle 48,49 1441,2161" \
  -resize '1068x1551!' -negate -background black -alpha shape -define webp:lossless=true -define webp:method=6 \
  "$ROOT/assets/mushafs/shathili/frame.webp"
[ "$lost" = 0 ] && echo "606 pages, nothing lost" || { echo "some ink was lost"; exit 1; }
