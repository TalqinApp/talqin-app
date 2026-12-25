#!/usr/bin/env bash
# Builds the Linux app (64-bit Intel and AMD) and its packages, in build/linux/ : .deb (Debian, Ubuntu, Mint...), .rpm
# (Fedora, openSUSE...), .pkg.tar.zst (Arch, Manjaro...) and .tar.gz (any other). On Linux, with Flutter and Docker:
#   tool/linux/build.sh [storage.json desk.json]     files for --dart-define-from-file (Talqin's own builds)
# It works in a folder of its own (TALQIN_LINUX_DIR, else ~/.cache/talqin-linux): Flutter needs a disk with links, and
# the project's Linux part is only put in place there (tool/linux/project).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); app=$(cd "$here/../.." && pwd)
work=${TALQIN_LINUX_DIR:-$HOME/.cache/talqin-linux}
flutter=$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")
pub=${PUB_CACHE:-$HOME/.pub-cache}
version=$(sed -nE 's/^version: *([0-9.]+).*/\1/p' "$app/pubspec.yaml")

# PDFium (the books' pages) and nfpm (the packages), each a fixed version, checked
pdfium=chromium%2F8206 pdfium_sha=d9a0530e58ba813240eb699ad47c1c699e4dd6f967941b4a76ca1e9e61f38d89
nfpm=2.49.2 nfpm_sha=494554fc9105c0bcea5c5e8e6cb9b4ac155ff5b22f27501c9e9e8d8803ca1c15
mkdir -p "$work/dl" "$work/home" "$work/tools"
get() { # address, file, SHA-256
  [ -f "$work/dl/$2" ] || curl -fsSL -o "$work/dl/$2" "$1"
  echo "$3  $work/dl/$2" | sha256sum -c --quiet
}
get "https://github.com/bblanchon/pdfium-binaries/releases/download/$pdfium/pdfium-linux-x64.tgz" pdfium-8206.tgz $pdfium_sha
get "https://github.com/goreleaser/nfpm/releases/download/v$nfpm/nfpm_${nfpm}_Linux_x86_64.tar.gz" nfpm-$nfpm.tgz $nfpm_sha
rm -rf "$work/pdfium"; mkdir -p "$work/pdfium"
tar xzf "$work/dl/pdfium-8206.tgz" -C "$work/pdfium"
tar xzf "$work/dl/nfpm-$nfpm.tgz" -C "$work/tools" nfpm

# the app and the tracker beside it, as in their own folders
mkdir -p "$work/src/talqin-app" "$work/src/talqin-api/packages/tracker_dart"
rsync -a --delete --exclude=.git --exclude=/build --exclude=.dart_tool --exclude=/linux --exclude=/android --exclude=/ios \
  --exclude=/windows "$app/" "$work/src/talqin-app/"
rsync -a --delete --exclude=.dart_tool "$app/../talqin-api/packages/tracker_dart/" "$work/src/talqin-api/packages/tracker_dart/"
rsync -a --delete --exclude=/flutter/ephemeral --exclude='/flutter/generated_*' "$here/project/" "$work/src/talqin-app/linux/"
# assets dropped since the last build stay in Flutter's folders, and the packages take them: a fresh start
rm -rf "$work/src/talqin-app/build/flutter_assets" "$work/src/talqin-app/.dart_tool/flutter_build" \
  "$work/src/talqin-app/build/linux/x64/release/bundle"
mkdir -p "$work/src/talqin-app/linux/pdfium"
cp "$work/pdfium/lib/libpdfium.so" "$work/src/talqin-app/linux/pdfium/"

defines=(); for f in "$@"; do defines+=("--dart-define-from-file=$f"); done
docker build --network host -q -t talqin-linux-build "$here" >/dev/null
docker run --rm --network host --user "$(id -u):$(id -g)" -e HOME="$work/home" -e PUB_CACHE="$pub" \
  -e PATH="$flutter/bin:/usr/local/bin:/usr/bin:/bin" -v "$flutter:$flutter" -v "$pub:$pub" -v "$work:$work" \
  -w "$work/src/talqin-app" talqin-linux-build nice -n 19 bash -c \
  'flutter config --enable-linux-desktop >/dev/null && flutter pub get && flutter build linux --release "$@"' _ "${defines[@]}"

# what is installed: the app in /opt/talqin, its icon and its place in the menu
root=$work/root; rm -rf "$root"; mkdir -p "$root/talqin"
cp -r "$work/src/talqin-app/build/linux/x64/release/bundle/." "$root/talqin/"
mkdir -p "$root/talqin/licenses/pdfium"
cp "$work/pdfium/LICENSE" "$work/pdfium/licenses/"* "$root/talqin/licenses/pdfium/"
cp "$app/LICENSE" "$root/talqin/licenses/talqin.txt"
for s in 48 64 128 256 512; do
  mkdir -p "$root/icons/${s}x${s}/apps"
  magick "$app/assets/brand/icon_round_1024.png" -resize ${s}x${s} "$root/icons/${s}x${s}/apps/app.talqin.Talqin.png"
done
out=$app/build/linux; rm -rf "$out"; mkdir -p "$out"
cp "$here/app.talqin.Talqin.desktop" "$here/app.talqin.Talqin.metainfo.xml" "$root/"
mkdir -p "$work/tmp" # nfpm writes the whole payload there first: not a small /tmp
for kind in deb rpm archlinux; do
  (cd "$root" && TMPDIR="$work/tmp" VERSION=$version "$work/tools/nfpm" package -f "$here/nfpm.yaml" -p $kind -t "$work/")
done
mv "$work"/talqin_"$version"*.deb "$out/Talqin-$version-linux-x64.deb"
mv "$work"/talqin-"$version"*.rpm "$out/Talqin-$version-linux-x64.rpm"
mv "$work"/talqin-"$version"*.pkg.tar.zst "$out/Talqin-$version-linux-x64.pkg.tar.zst"
cp "$here/install.sh" "$root/talqin/install.sh"; cp "$root/app.talqin.Talqin.desktop" "$root/talqin/"
cp "$root/icons/256x256/apps/app.talqin.Talqin.png" "$root/talqin/"
tar -C "$root" --owner=0 --group=0 -czf "$out/Talqin-$version-linux-x64.tar.gz" talqin
(cd "$out" && sha256sum Talqin-*)
