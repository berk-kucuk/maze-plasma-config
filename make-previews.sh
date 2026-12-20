#!/usr/bin/env bash
#
# make-previews.sh — draw the thumbnails that System Settings > Global Theme
# shows for Maze OLED (dark) and Maze Light.
#
# Plasma looks for these files in each look-and-feel package:
#   contents/previews/preview.png             600x337 thumbnail (the grid card)
#   contents/previews/fullscreenpreview.jpg   1920x1080 (the "preview" button)
# Without them the KCM draws an empty card.
#
#   ./make-previews.sh
#
# The previews are drawn, not screenshotted: the Maze mark from the
# maze-start-symbolic icon, centred on a plain background. OLED is a white
# mark on black, Light a black mark on white. A desktop screenshot shrinks to
# nothing at card size and would carry whatever was on that desktop.
# Needs rsvg-convert (librsvg) and python-pillow.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"
LNF=maze-plasma-config/usr/share/plasma/look-and-feel
ICON=maze-plasma-config/usr/share/icons/hicolor/scalable/apps/maze-start-symbolic.svg
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# the mark's path (data and transform), without the stylesheet that recolours
# it in Plasma
D=$(grep -o 'd="M[^"]*"' "$ICON")
TF=$(grep -o 'transform="[^"]*"' "$ICON" || true)
VB=$(grep -o 'viewBox="[^"]*"' "$ICON")

render() {
  local id=$1 bg=$2 fg=$3
  local out="$LNF/$id/contents/previews"
  mkdir -p "$out"
  printf '<svg xmlns="http://www.w3.org/2000/svg" %s><path fill="%s" %s %s/></svg>\n' \
    "$VB" "$fg" "$TF" "$D" > "$TMP/mark.svg"
  # the icon has ~6% padding, so the mark itself is about 1/3 of the height
  rsvg-convert -w 400 -h 400 "$TMP/mark.svg" -o "$TMP/mark.png"
  python3 -I - "$TMP/mark.png" "$bg" "$out" <<'PY'
import sys
from PIL import Image
mark, bg, out = sys.argv[1], sys.argv[2], sys.argv[3]
m = Image.open(mark).convert("RGBA")
canvas = Image.new("RGB", (1920, 1080), bg)
canvas.paste(m, ((1920 - m.width) // 2, (1080 - m.height) // 2), m)
canvas.save(f"{out}/fullscreenpreview.jpg", quality=92, optimize=True)
canvas.resize((600, 337), Image.LANCZOS).save(f"{out}/preview.png", optimize=True)
PY
  echo ">> wrote $out/{preview.png,fullscreenpreview.jpg}"
}

render com.mazelinux.oled       '#000000' '#f4f4f6'
render com.mazelinux.oled.light '#ffffff' '#111113'
echo ">> done — bump pkgrel and rebuild maze-plasma-config"
