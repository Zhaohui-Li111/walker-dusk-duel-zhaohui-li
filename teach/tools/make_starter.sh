#!/usr/bin/env bash
# Builds a starter project from teach/solution: every file is copied, and in ai/cpu_fsm.gd each
# region between "# >>> EXERCISE <id>" and "# <<< EXERCISE <id>" is replaced by
# teach/tools/stubs/<id>.stub.
#
#   teach/tools/make_starter.sh                       # -> teach/starter, all exercises stubbed
#   teach/tools/make_starter.sh <dir> 2 3             # -> <dir>, only exercises 2 and 3 stubbed
#                                                     #    (a partial starter, to test one check)
# Run from the repository root. Afterwards: godot --headless --path <dir> --import
set -euo pipefail
src=teach/solution
dst=${1:-teach/starter}
shift || true
stub=("$@")
[ ${#stub[@]} -eq 0 ] && stub=(1 2 3)
here=$(cd "$(dirname "$0")" && pwd)

# The solution's FSM must be the game's FSM.
diff -q godot/fighter/cpu_fsm.gd "$src/ai/cpu_fsm.gd" >/dev/null \
	|| { echo "teach/solution/ai/cpu_fsm.gd differs from godot/fighter/cpu_fsm.gd" >&2; exit 1; }

rm -rf "$dst"
mkdir -p "$dst"
(cd "$src" && find . -path ./.godot -prune -o -type f -print) | while read -r f; do
	mkdir -p "$dst/$(dirname "$f")"
	cp "$src/$f" "$dst/$f"
done
sed -i 's/^config\/name="fsm-tutorial-solution"/config\/name="fsm-tutorial-starter"/' "$dst/project.godot"

ids=""
for n in "${stub[@]}"; do
	case $n in
		1) ids="$ids 1a 1b" ;;
		*) ids="$ids $n" ;;
	esac
done
awk -v ids="$ids" -v dir="$here/stubs" '
	BEGIN { n = split(ids, a, " "); for (i = 1; i <= n; i++) want[a[i]] = 1 }
	/^# >>> EXERCISE / {
		id = $4; sub(":", "", id)
		if (id in want) {
			f = dir "/" id ".stub"
			while ((getline line < f) > 0) print line
			close(f); skip = 1; next
		}
	}
	skip && /^# <<< EXERCISE / { skip = 0; next }
	!skip { print }
' "$src/ai/cpu_fsm.gd" > "$dst/ai/cpu_fsm.gd"
echo "$dst: stubbed exercise regions:$ids"
