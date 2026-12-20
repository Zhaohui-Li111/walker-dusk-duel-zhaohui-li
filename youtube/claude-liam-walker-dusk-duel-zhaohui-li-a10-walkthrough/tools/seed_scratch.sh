#!/usr/bin/env bash
# Make a fresh scratch APPDATA for one capture sequence (run A then run B) and put the corrupt
# settings.json in its user:// folder. Usage: bash tools/seed_scratch.sh D:/tmp/a10-film1-appdata/<name>
set -euo pipefail
D="$1"
rm -rf "$D"
U="$D/Godot/app_userdata/walker-dusk-duel"
mkdir -p "$U"
# A truncated write: not a JSON object, so the game must warn, use defaults and leave it alone.
printf '{"version": 1, "music_muted": tru' > "$U/settings.json"
echo "scratch ready: $U/settings.json ($(wc -c < "$U/settings.json") bytes)"
