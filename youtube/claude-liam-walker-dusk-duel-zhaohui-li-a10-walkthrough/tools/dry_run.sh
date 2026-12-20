#!/usr/bin/env bash
# Headless dry run of run A then run B on one fresh scratch user:// (no movie, nothing drawn).
#   bash tools/dry_run.sh <name>      -> capture/dry/<name>_{a,b}.log, run-{a,b}-log.jsonl copies
set -uo pipefail
REEL="$(cd "$(dirname "$0")/.." && pwd)"
N="$1"
G=~/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
cp "$REEL/tools/capture_a10.gd" "$REEL/capture/game/capture_a10.gd"
S="D:/tmp/a10-film1-appdata/$N"
bash "$REEL/tools/seed_scratch.sh" "$S"
D="$REEL/capture/dry/$N"; mkdir -p "$D"; OUT=$(cygpath -m "$D")
for r in A B; do
  APPDATA="$S" "$G" --headless --path "$REEL/capture/game" --fixed-fps 60 --quit-after 14000 -- --run=$r --out=$OUT > "$D/${r,,}.log" 2>&1
  echo "run $r exit=$? checks=$(grep -c '"event":"check"' "$D/${r,,}.log") failed=$(grep -c '"pass":false' "$D/${r,,}.log") script_errors=$(grep -c 'SCRIPT ERROR' "$D/${r,,}.log")"
  grep '"pass":false' "$D/${r,,}.log" | cut -c1-220
  grep -E '"event":"round_over"' "$D/${r,,}.log" | cut -c1-200
  echo "  attacks: $(grep "\"event\":\"attack\"" "$D/${r,,}.log" | python -c "import sys,json,collections;print(dict(collections.Counter((d[\"by\"],d[\"kind\"],d[\"result\"]) for d in map(json.loads,sys.stdin))))")"
done
