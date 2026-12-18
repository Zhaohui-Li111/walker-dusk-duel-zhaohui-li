# HANDOFF — A10 runs

Each A10 run starts by reading this file and rerunning every test listed under "Tests", and ends
by rewriting the "Last run" section. Brief: `CHANGE-BRIEF.md` ("Build order").

## Last run — run 7, the Web export (Claude Code, 2026-12-17)

- **Revision:** `2d55115` plus this run's uncommitted changes. Godot 4.7.2.stable.official.ed1daf0bf,
  Compatibility, headless, Windows 11, Git Bash.
- **Files changed:** new `godot/export_presets.cfg` (one preset `Web`: platform Web,
  `all_resources` so the runtime-loaded `props3d/` ships, excluding `tests/*`, `previews/*`,
  `hint_experiment/*` and the three generator scripts outside it; single-threaded
  `variant/thread_support=false`, so no cross-origin isolation headers are needed; no credentials,
  no encryption); `.gitignore` (`build/`); `HANDOFF.md`.
- **`--export-pack "Web" ../build/pack/game.zip`: succeeded**, exit 0 (`logs/a10r7_export_pack.log`).
  `game.zip`, 5,258,201 bytes, SHA-256 `5340c6ce525f360ac31a792331c86629ce16fbe5080e48701c5bbf477bb842be`
  (local, not committed). 173 files, 5,767,093 bytes unpacked; full listing
  `logs/a10r7_pack_listing.txt`. Must ship, present: `game/main.tscn`, menu, settings store, FSM,
  `props3d/prop_room.tscn` and the three props' imported scenes, `data/poses.json`, shaders,
  particles, 5 audio files, the placeholder art (a runtime fallback, `fighter.gd:64-69`),
  `project.binary`. Must not ship, absent: anything from `tests/`, `previews/`,
  `hint_experiment/`, any `make_*.gd`; no `.md`, `.py`, `.blend`, `.csv`. Ships but the game does not
  use: `shaders/hint_experiment.gdshader`, `shaders/standard_generated.gdshader`,
  `shaders/particles_generated.gdshader` (A5 files no game resource references; `shaders/` is
  Zhaohui's, so the filter was not widened without asking). The pack is a ZIP because the path ends
  in `.zip`; a `.pck` path gives a PCK (prediction 2 said a PCK).
- **`--export-release "Web" ../build/web/index.html`: failed**, exit 1, as predicted (prediction 3):
  `ERROR: Cannot export project with preset "Web" due to configuration errors:` naming the missing
  `.../Godot/export_templates/4.7.2.stable/web_nothreads_debug.zip` and `web_nothreads_release.zip`,
  then `ERROR: Project export for preset "Web" failed.` Run under the scratch `APPDATA`
  (`logs/a10r7_export_release.log`) and with the real one
  (`logs/a10r7_export_release_real_appdata.log`, `C:/Users/rockefeller/AppData/Roaming/Godot/export_templates/`
  exists and is empty). `build/web/` stays empty. This is the evidence for **source-ready, not
  export-ready**.
- The exports changed nothing tracked (`git status`). Every test after them: same counts as run 6.
  Summary: `logs/a10_run7_summary.txt`.

## Tests (rerun all at the start of every run)

From the repository root, with `GODOT` set to the console build if `godot` is not on PATH, and
(from run 4) `APPDATA` pointed at a scratch folder so no run touches the real user folder:
`mkdir -p ../scratch-home; export APPDATA="$(cd ../scratch-home && pwd -W)"`.

| Command | Time mode | Run 1 result |
|---|---|---|
| `scripts/run-test.sh test_runner.gd 60` | 60 fps | 94 / 0, exit 0 |
| `scripts/run-test.sh check_props3d.gd 60` | 60 | 49 / 0 |
| `scripts/run-test.sh test_materials.gd 60` | 60 | 96 / 0 |
| `scripts/run-test.sh test_hit_spark_config.gd 60` | 60 | 69 / 0 |
| `scripts/run-test.sh test_hit_spark_state.gd 60` | 60 | 57 / 0 |
| `scripts/run-test.sh test_embers_config.gd 60` | 60 | 85 / 0 |
| `scripts/run-test.sh test_embers_state.gd 60` | 60 | 38 / 0 |
| `scripts/run-test.sh test_pins_a7.gd 60` | 60 | 19 / 0 |
| `scripts/run-test.sh test_lantern_readback.gd 60` | 60 | 47 / 0 |
| `scripts/run-test.sh test_kick_readback.gd 60` | 60 | 52 / 0 |
| `scripts/run-test.sh test_anim_states.gd 60` | 60 | 58 / 0 |
| `scripts/run-test.sh test_kick_edges.gd 60` | 60 | 38 / 0 |
| `scripts/run-test.sh test_hurt_flash.gd 30` (also 60, 144) | 30 / 60 / 144 | 69 / 0 each |
| `scripts/run-test.sh test_pins_a9.gd 60` | 60 | 21 / 0 after the run 3 re-pin (19 / 0 until run 3) |
| `scripts/run-test.sh test_ai_fsm.gd 60` | 60 | 32 / 0 |
| `scripts/run-test.sh test_ai_debug.gd 60` | 60 | 10 / 0 |
| `scripts/run-test.sh test_ai_chatter.gd 60` | 60 | 9 checks, 1 failed, exit 1: **known limitation** (C3, P1 still, 3 flips in 589 reads = 3.1 per 600; A9 brief N32, accepted) |
| `scripts/run-test.sh test_fsm_current_state.gd 60` (also 30, 144, `realtime 180`) | all four | 5 / 0 in each, twice (run 2) |
| `scripts/run-test.sh audit_pause_fsm.gd 60 400` (also 30, 144, `realtime 400`) | all four | 40 / 0 in each, twice (run 2); about 2 min per run |
| `scripts/run-test.sh test_ai_difficulty.gd 60 600` (also 30, 144, `realtime 900`) | all four | 25 / 0 in each, twice (run 3); realtime about 7 min |
| `scripts/run-test.sh test_settings_store.gd 60` (also 30, 144, `realtime 180`) | all four | 40 / 0 in each (run 4) |
| `scripts/run-test.sh test_menu.gd 60` (also 30, 144, `realtime 180`) | all four | 26 / 0 in each (run 5) |
| `scripts/run-test.sh test_prop_room.gd 60` (also 30, 144, `realtime 180`) | all four | 18 / 0 in each (run 6) |
| `scripts/run-test.sh cost_ai.gd 60 300` | 60 | 21 / 0; per agent median +16.5 µs; `read()` mean 12.85 µs, max 42 µs (budget 500 µs) |
| `GODOT_PROJECT=teach/solution scripts/run-test.sh ex1_state_structure.gd 60` (and `ex2_transitions`, `ex3_actions`) | 60 | 9 / 0, 10 / 0, 13 / 0 |
| `GODOT_PROJECT=teach/starter scripts/run-test.sh ex1_state_structure.gd 60` (and `ex2`, `ex3`) | 60 | exit 1 on assertions: 8 of 9, 1 of 1, 1 of 1 failed; no `SCRIPT ERROR` |

**Other `ERROR:` lines (none is `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource`):**
`ERROR: N resources still in use at exit` in `test_runner`, `test_hit_spark_state`,
`test_anim_states`, `test_kick_edges`, `test_ai_debug`, `test_hurt_flash` (144) and `cost_ai`:
Godot's exit-time leak report from scripts that quit with nodes still alive; present before A10,
no effect on results. `ERROR: CpuFsm: illegal state 99; back to IDLE` in `test_ai_fsm` and
`solution/ex1`: the illegal-state rule's own error log, provoked on purpose (A9 answer 10, N21).
`ERROR: CpuFsm.current_state is read-only; the assignment was ignored` in
`test_fsm_current_state`: the one write S2 makes on purpose.

## What the next run may rely on

- `godot/export_presets.cfg` is committed with this run; `build/` is ignored.
- Run 8 (clean clone): clone into an empty folder, `--import` the three projects, `git status
  --short`, every test above (game, teach/solution, teach/starter), the `--quit-after 120`
  main-scene run, the pack export from the clone; then TEST-REPORT.md, PERFORMANCE.md
  (`cost_effects.gd` and `cost_ai.gd`, three fresh processes, against the a6 and a9 numbers), GDD
  status labels, README.
- `teach/tools/make_starter.sh`'s same-file guard fails by design (brief F2, **[OPEN]**).

## Unverified

- No `--import` was run in this session (agent sessions may only call the wrapper); the project's
  `.godot/` cache was already present.
- Nothing was seen on screen; the cost numbers are one process, not three.
- No Web build was played: no templates (Zhaohui's decision 2, brief A1).
- The prop room's look in the game (lighting, granite, camera orbit) is not observed headless:
  HUMAN CHECK in play.
- The menus' look (position 245-395 x 212+, font 12) and any screen reader's announcement are
  not observed headless: HUMAN CHECK in play.
- The audit covers pausing from the fight phase only (the game refuses pause outside intro and
  fight, `main.gd:106`); one scripted P1 and one seed.
