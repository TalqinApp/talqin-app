#!/usr/bin/env bash
# The app icon in every size Android, iOS and Windows want, from assets/brand (made by: flutter test tool/icons_test.dart).
# Needs ImageMagick (magick).
set -e
cd "$(dirname "$0")/.."
res=android/app/src/main/res
declare -A dpi=([mdpi]=1 [hdpi]=1.5 [xhdpi]=2 [xxhdpi]=3 [xxxhdpi]=4)
for d in "${!dpi[@]}"; do
  s=${dpi[$d]}
  legacy=$(awk "BEGIN{print int(48*$s)}"); layer=$(awk "BEGIN{print int(108*$s)}")
  mkdir -p $res/mipmap-$d
  magick assets/brand/icon_round_1024.png -resize ${legacy}x${legacy} $res/mipmap-$d/ic_launcher.png
  magick assets/brand/icon_mark_432.png -resize ${layer}x${layer} $res/mipmap-$d/ic_launcher_foreground.png
  magick assets/brand/icon_mark_432.png -resize ${layer}x${layer} $res/mipmap-$d/ic_launcher_monochrome.png
done
ios=ios/Runner/Assets.xcassets/AppIcon.appiconset
for f in $ios/Icon-App-*.png; do
  n=$(basename "$f" .png); spec=${n#Icon-App-}; base=${spec%%x*}; scale=${spec##*@}; scale=${scale%x}
  px=$(awk "BEGIN{print int($base*$scale + 0.5)}")
  magick assets/brand/icon_1024.png -resize ${px}x${px} -alpha off "$f"
done
magick assets/brand/icon_round_1024.png -define icon:auto-resize=256,128,64,48,40,32,24,20,16 windows/runner/resources/app_icon.ico
magick assets/brand/icon_round_1024.png -resize 128x128 windows/runner/resources/talqin.png  # on its notifications
echo "icons written"
