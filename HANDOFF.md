# HANDOFF — A10 runs

Each A10 run starts by reading this file and rerunning every test listed under "Tests", and ends
by rewriting the "Last run" section. Brief: `CHANGE-BRIEF.md` ("Build order").

## Last run — run 5, the front door (Claude Code, 2026-12-17)

- **Revision:** `7f32f57` plus this run's uncommitted changes. Godot 4.7.2.stable.official.ed1daf0bf,
  Compatibility, headless, Windows 11, Git Bash; all tests under the scratch `APPDATA`.
- **Files changed:** new `godot/game/menu.gd`; `godot/game/main.tscn` (`HUD/Menu` with `StartMenu`
  Start / Difficulty / Quit and `PauseMenu` Resume / Quit to Title / Quit, each `Button` with an
  `accessibility_name`); `godot/game/main.gd` (menu signals, `cycle_difficulty()` saves the level,
  `quit_to_title()`, `request_quit()` with a test `quit_hook`, `is_web` hides Quit, result-screen
  Esc goes to the title on Web, Start focused on the title, Resume focused on pause; title's
  "press Enter" line removed); new `godot/tests/test_menu.gd`; `.uid` files from `--import`.
- **Defect found and fixed in this run (from a probe):** on Enter, a focused menu button goes
  down and the same key still reaches `main._unhandled_input` as `confirm`. On the title that
  started a round and hid the menu before the button's release, so Difficulty and Quit never
  fired (first `test_menu` run: 26 checks, 8 failed). `confirm` from a key is now ignored while a
  control has focus (`main.gd`, `_unhandled_input`); with no focus (result screen), Enter still
  confirms. Every test that starts a round with Enter still passes (Start presses on release).
- **Result:** `test_menu.gd` 26 / 0 at 30, 60, 144 and realtime. Every other test: same counts as
  run 4, including `audit_pause_fsm.gd` 40 / 0 (Esc still toggles pause; the menu does not take Esc).
  Summary: `logs/a10_run5_summary.txt`.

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

- Menus: `main.menu` (`start_button`, `difficulty_button`, `start_quit`, `resume_button`,
  `to_title_button`, `pause_quit`); run 6 adds the prop-room entry to `StartMenu` and a return to
  the title. `main.quit_to_title()` resets to the title screen.
- `main.use_settings(path)`; `main._save_settings()` saves music, effects and `difficulty`.
- New `class_name` -> run `--import` before the tests.
- `teach/tools/make_starter.sh`'s same-file guard fails by design (brief F2, **[OPEN]**).

## Unverified

- No `--import` was run in this session (agent sessions may only call the wrapper); the project's
  `.godot/` cache was already present.
- Nothing was seen on screen; the cost numbers are one process, not three.
- The menus' look (position 245-395 x 212+, font 12) and any screen reader's announcement are
  not observed headless: HUMAN CHECK in play.
- The audit covers pausing from the fight phase only (the game refuses pause outside intro and
  fight, `main.gd:106`); one scripted P1 and one seed.
