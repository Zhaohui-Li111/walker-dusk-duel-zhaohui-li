#!/usr/bin/env bash
# The windowed Movie Maker takes: run A, then run B, a fresh process on the same scratch user://.
#   bash tools/take.sh take1     -> capture/run-a.avi, capture/run-b.avi, logs, settings snapshots
# Native 4K (3840x2160 window override in the copy + --resolution), --fixed-fps 60: offline
# rendering, not a real-time frame-rate measurement.
set -uo pipefail
REEL="$(cd "$(dirname "$0")/.." && pwd)"
N="$1"
G=~/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
cp "$REEL/tools/capture_a10.gd" "$REEL/capture/game/capture_a10.gd"
S="D:/tmp/a10-film1-appdata/$N"
U="$S/Godot/app_userdata/walker-dusk-duel"
bash "$REEL/tools/seed_scratch.sh" "$S"
C="$REEL/capture"; OUT=$(cygpath -m "$C")
cp "$U/settings.json" "$C/settings-0-before-run-a.json"
for r in a b; do
  R=${r^^}
  start=$(date +%s)
  APPDATA="$S" "$G" --path "$C/game" --resolution 3840x2160 --fixed-fps 60 --disable-vsync --always-on-top \
    --write-movie "$OUT/run-$r.avi" --quit-after 14000 -- --run=$R --out=$OUT > "$C/run-$r.log" 2>&1
  code=$?
  echo "run $R exit=$code $(( $(date +%s) - start ))s checks=$(grep -c '"event":"check"' "$C/run-$r.log") failed=$(grep -c '"pass":false' "$C/run-$r.log")"
  [ "$r" = a ] && cp "$U/settings.json" "$C/settings-1-after-run-a.json"
  [ "$r" = b ] && cp "$U/settings.json" "$C/settings-2-after-run-b.json"
  [ $code -ne 0 ] && { echo "stopping: run $R failed"; exit $code; }
done
sha256sum "$C"/settings-*.json
