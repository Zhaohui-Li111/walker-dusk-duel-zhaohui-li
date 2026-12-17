# HANDOFF — A10 runs

Each A10 run starts by reading this file and rerunning every test listed under "Tests", and ends
by rewriting the "Last run" section. Brief: `CHANGE-BRIEF.md` ("Build order").

## Last run — run 4, persistence (Claude Code, 2026-12-17)

- **Revision:** `4bcd225` plus this run's uncommitted changes. Godot 4.7.2.stable.official.ed1daf0bf,
  Compatibility, headless, Windows 11, Git Bash.
- **Files changed:** new `godot/game/settings_store.gd` (`SettingsStore`: the brief's save rules);
  `godot/game/main.gd` (`settings`, `use_settings(path)`, `_save_settings()` on M / N; the real
  path `user://settings.json` only when main is the running main scene); `godot/game/hud.gd`
  (`notice` line for settings warnings); new `godot/tests/test_settings_store.gd`; `.uid` files
  the import generated for the new scripts and for run 2-3's tests; `HANDOFF.md`.
- **`--import` now runs in agent sessions** (`logs/a10r4_import.log`, 0 errors). It was needed:
  a new `class_name` is unknown to `--script` runs until the import refreshes
  `.godot/global_script_class_cache.cfg` (first run: `SCRIPT ERROR: Identifier "SettingsStore" not
  declared`). After any new `class_name`, run `--import` before the tests.
- **Result:** `test_settings_store.gd` 40 / 0 at 30, 60, 144 and realtime, under the scratch
  `APPDATA`, and 40 / 0 at 60 without it (`logs/a10r4_settings_no_override.log`).
- **The real main scene reads the file:** a corrupt `settings.json` placed in the scratch user
  folder, then `godot --headless --path godot --quit-after 120` with that `APPDATA`: it printed
  `WARNING: SettingsStore: settings field music_muted is missing or not true/false; using defaults`
  and left the file's bytes as they were (`logs/a10r4_main_scene_probe.log`); file removed after.
- **Mutant:** saving over a newer file allowed -> T4 fails twice
  (`logs/godot_mutation_a10_newer_overwrite_60fps.log`); `settings_store.gd` restored from a copy.
- **The `APPDATA` backstop, verified on this machine:** `OS.get_user_data_dir()` is
  `C:/Users/rockefeller/AppData/Roaming/Godot/app_userdata/walker-dusk-duel` normally and
  `D:/courses/7270/scratch-home/Godot/app_userdata/walker-dusk-duel` with
  `APPDATA=D:/courses/7270/scratch-home` (`logs/a10r4_probe_appdata.log`). The full suite below ran
  under that `APPDATA`; every file in the real folder (path, size, time) is the same before and after
  (`logs/a10r4_realdir_full_{before,after}.txt`). **Without** the override, the real folder's
  `logs/` changes on a run (Godot's own log files; `settings.json` stays absent):
  `logs/a10r4_realdir_{before,after}.txt`. So the code rule (no path, no file) protects the save;
  the backstop also keeps Godot's logs out of the real folder.
- **Prediction 10 checked:** tests save nowhere (no path is set in test mode); nothing is written
  to `user://test_runs/`. Under the backstop, `user://` is the scratch folder above.
- Every other test: same counts as run 3. Summary: `logs/a10_run4_summary.txt`.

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

- `main.use_settings(path)` is the injection point; `main.settings.status` / `warning`;
  `main._save_settings()` saves music, effects and `difficulty`; `hud.notice` shows warnings.
- Run 5's Difficulty button must call `_save_settings()` after changing `main.difficulty`.
- `main.difficulty` is read when a round starts; `CpuFsm.LEVELS` holds the table.
- Run 5 (pause menu) changes what Esc does: rerun `audit_pause_fsm.gd`, which pauses with Esc.
- New `class_name` -> run `--import` before the tests.
- `teach/tools/make_starter.sh`'s same-file guard fails by design (brief F2, **[OPEN]**).

## Unverified

- No `--import` was run in this session (agent sessions may only call the wrapper); the project's
  `.godot/` cache was already present.
- Nothing was seen on screen; the cost numbers are one process, not three.
- The audit covers pausing from the fight phase only (the game refuses pause outside intro and
  fight, `main.gd:106`); one scripted P1 and one seed.
