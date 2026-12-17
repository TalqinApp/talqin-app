#!/bin/sh
# Talqin on a system with no package of its own: this folder stays where it is, and Talqin is added to your menu.
# It needs GTK 3, GStreamer 1.0 with its "base" and "good" plugins, and parecord (pulseaudio-utils, or libpulse).
#   ./install.sh            add it          ./install.sh remove     take it away (the folder is yours to delete)
set -e
here=$(cd "$(dirname "$0")" && pwd)
data=${XDG_DATA_HOME:-$HOME/.local/share}
entry=$data/applications/app.talqin.Talqin.desktop
icon=$data/icons/hicolor/256x256/apps/app.talqin.Talqin.png
if [ "$1" = remove ]; then rm -f "$entry" "$icon"; echo "Talqin is no longer in your menu."; exit 0; fi
command -v parecord >/dev/null || echo "Note: parecord is missing, the microphone will not work until it is installed."
mkdir -p "$(dirname "$entry")" "$(dirname "$icon")"
cp "$here/app.talqin.Talqin.png" "$icon"
sed "s|^Exec=.*|Exec=\"$here/talqin\"|" "$here/app.talqin.Talqin.desktop" > "$entry"
echo "Talqin is in your menu."
