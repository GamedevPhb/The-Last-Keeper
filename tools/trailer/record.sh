#!/usr/bin/env bash
# Records the teaser footage: ./record.sh h|v OUT_DIR [shot=N]
# Writes a temporary override.cfg (16:9 at 480x270 or 9:16 at 270x480), runs Movie Maker, removes it.
set -euo pipefail
cd "$(dirname "$0")/../.."
GODOT=${GODOT:-godot-4}
if [ "$1" = v ]; then W=270; H=480; ARGS=(vertical); else W=480; H=270; ARGS=(); fi
OUT=$2; shift 2
mkdir -p "$OUT"
cat > override.cfg <<CFG
[display]
window/size/viewport_width=$W
window/size/viewport_height=$H
window/size/window_width_override=$W
window/size/window_height_override=$H
CFG
trap 'rm -f override.cfg' EXIT
"$GODOT" --path . --fixed-fps 30 --write-movie "$OUT/f.png" res://tools/trailer/trailer.tscn -- "${ARGS[@]}" "$@"
