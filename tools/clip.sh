#!/usr/bin/env bash
# Records the gameplay clip (tools/clip) with Godot's Movie Maker and converts it for the stores:
# build/store/clip-es-419.mp4 and clip-en-US.mp4, 1080x1920, 30 fps, H.264 + AAC.
# Opens a window, kept on top, for about 25 s per language. Needs ffmpeg (Homebrew).
#   tools/clip.sh [es|en]   (both without an argument)
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
raw="$root/build/clip"
out="$root/build/store"
# Godot must never import or export build outputs.
mkdir -p "$raw" "$out" && touch "$root/build/.gdignore"

# Movie Maker records at the project's viewport size and ignores --resolution, so for the run
# the viewport is 1080x1920 with the canvas scaled 1.5x: the same 720x1280 layout, sharper.
# Its AVI is MJPEG, so the quality goes to the top before the one lossy H.264 pass.
override="$root/override.cfg"
if [ -e "$override" ]; then
  echo "override.cfg already exists; not touching it" >&2
  exit 1
fi
trap 'rm -f "$override"' EXIT
cat > "$override" <<'CFG'
[display]

window/size/viewport_width=1080
window/size/viewport_height=1920
window/stretch/scale=1.5

[editor]

movie_writer/mjpeg_quality=1.0
CFG

for pair in es:es-419 en:en-US; do
  lang="${pair%%:*}"
  [ -z "${1:-}" ] || [ "$1" = "$lang" ] || continue
  store_lang="${pair#*:}"
  avi="$raw/$lang.avi"
  rm -f "$avi"
  # On top: macOS stops drawing a covered window, and the clip would freeze (clip.gd fails then).
  "$GODOT" --path "$root" --always-on-top --write-movie "$avi" --fixed-fps 30 res://tools/clip/clip.tscn -- "$lang"
  ffmpeg -v error -y -i "$avi" \
    -vf "scale=in_range=pc:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p" \
    -color_primaries bt709 -color_trc bt709 -colorspace bt709 -color_range tv \
    -c:v libx264 -preset slow -crf 18 -r 30 \
    -c:a aac -b:a 160k -movflags +faststart \
    "$out/clip-$store_lang.mp4"
  echo "wrote $out/clip-$store_lang.mp4"
done
