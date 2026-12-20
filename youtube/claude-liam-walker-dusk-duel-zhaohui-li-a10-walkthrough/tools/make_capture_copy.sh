#!/usr/bin/env bash
# Rebuild capture/game: an isolated copy of godot/ (source f08a0bf, godot/ clean) with exactly these
# harness changes, adapted from the A9 reel's tool and the first film's autoload route:
#   1. tools/capture_a10.gd copied to the copy's root and registered as an autoload
#      (CaptureDriver), so the real main scene (res://game/main.tscn) stays the tree's current
#      scene and main.gd's _settings_for_game() loads and saves user://settings.json as in the game
#   2. the window override raised from 1280x720 to 3840x2160, so Movie Maker renders native 4K
# Nothing in godot/ is modified; godot/shaders/ is copied byte for byte, never edited.
set -euo pipefail
REEL="$(cd "$(dirname "$0")/.." && pwd)"
GAME="$REEL/../../godot"
rm -rf "${REEL:?}/capture/game"
mkdir -p "$REEL/capture"
cp -r "$GAME" "$REEL/capture/game"
rm -rf "${REEL:?}/capture/game/.godot"
cp "$REEL/tools/capture_a10.gd" "$REEL/capture/game/capture_a10.gd"
python - "$REEL/capture/game/project.godot" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8", newline="").read()
for old in ('Controls="*res://game/controls.gd"', "window_width_override=1280", "window_height_override=720"):
    assert s.count(old) == 1, old
s = s.replace('Controls="*res://game/controls.gd"',
              'Controls="*res://game/controls.gd"\r\nCaptureDriver="*res://capture_a10.gd"')
s = s.replace("window_width_override=1280", "window_width_override=3840")
s = s.replace("window_height_override=720", "window_height_override=2160")
open(p, "w", encoding="utf-8", newline="").write(s)
PY
echo "capture copy ready: $REEL/capture/game"
