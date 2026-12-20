#!/usr/bin/env bash
# Clean clone of tag a10 and every check (Claude Code, 2026-12-19).
set -u
SRC=/d/courses/7270/walker-dusk-duel-zhaohui-li
C=/d/tmp/a10-final-check
OUT=/d/tmp/a10-final-logs
export GODOT=~/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
rm -rf "$C"; mkdir -p "$OUT"
git clone -q --no-hardlinks --branch a10 "$SRC" "$C" || exit 2
cd "$C"
git rev-parse HEAD > "$OUT/a10_tag_clone_head.txt"; git describe --tags >> "$OUT/a10_tag_clone_head.txt"
mkdir -p ../a10-final-scratch-home; export APPDATA="$(cd ../a10-tag-scratch-home && pwd -W)"
for p in godot teach/solution teach/starter; do
  "$GODOT" --headless --path "$p" --import > "$OUT/import_$(basename $p).log" 2>&1; echo "import $p exit=$? errors=$(grep -c 'ERROR' "$OUT/import_$(basename $p).log")" >> "$OUT/summary.txt"
done
git status --short > "$OUT/status_after_import.txt"
echo "status after import: $(wc -l < "$OUT/status_after_import.txt") lines; non-.import: $(grep -v '\.import$' "$OUT/status_after_import.txt" | wc -l)" >> "$OUT/summary.txt"
run() { # project test mode timeout
  GODOT_PROJECT=$1 scripts/run-test.sh $2 $3 ${4:-120} > /dev/null 2>&1; e=$?
  tag=$3; [ "$3" = realtime ] || tag=${3}fps
  log=logs/$(basename $1)_$(basename $2 .gd)_${tag}.log
  r=$(grep -E '^[0-9]+ checks?, [0-9]+ failed' "$log" | tail -1)
  bad=$(grep -cE 'SHADER ERROR|SCRIPT ERROR|Failed loading resource' "$log")
  echo "exit=$e | $1 | $2 $3 | ${r:-NO RESULT LINE} | bad=$bad" >> "$OUT/summary.txt"; cp "$log" "$OUT/"
}
for t in test_runner check_props3d test_materials test_hit_spark_config test_hit_spark_state test_embers_config test_embers_state test_pins_a7 test_lantern_readback test_kick_readback test_anim_states test_kick_edges test_pins_a9 test_ai_fsm test_ai_debug test_ai_chatter test_fsm_current_state test_settings_store test_menu test_prop_room; do run godot $t.gd 60; done
for f in 30 60 144; do run godot test_hurt_flash.gd $f; done
run godot audit_pause_fsm.gd 60 400
run godot test_ai_difficulty.gd 60 600
run godot cost_ai.gd 60 300; run godot cost_ai_levels.gd 60 300; run godot cost_effects.gd 60 300
for t in ex1_state_structure ex2_transitions ex3_actions; do run teach/solution $t.gd 60; done
for t in ex1_state_structure ex2_transitions ex3_actions; do run teach/starter $t.gd 60; done
"$GODOT" --headless --path godot --quit-after 120 > "$OUT/main_scene.log" 2>&1; echo "main-scene exit=$? scripterrors=$(grep -c 'SCRIPT ERROR' "$OUT/main_scene.log")" >> "$OUT/summary.txt"
mkdir -p ../a10-final-build/pack
"$GODOT" --headless --path godot --export-pack "Web" "$(cd ../a10-final-build/pack && pwd -W)/game.zip" > "$OUT/export_pack.log" 2>&1; echo "export-pack exit=$?" >> "$OUT/summary.txt"
python -c "import zipfile,sys;print('pack files',len(zipfile.ZipFile(sys.argv[1]).namelist()))" "$(cd ../a10-final-build/pack && pwd -W)/game.zip" >> "$OUT/summary.txt" 2>&1
git status --short > "$OUT/status_end.txt"
echo "status end: tracked non-.import non-log changes: $(grep -v -E '\.import$|^ M logs/|^\?\? logs/' "$OUT/status_end.txt" | wc -l)" >> "$OUT/summary.txt"
"$GODOT" --version >> "$OUT/summary.txt"
echo DONE >> "$OUT/summary.txt"
