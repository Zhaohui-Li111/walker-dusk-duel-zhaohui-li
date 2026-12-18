# HANDOFF — A10 runs

Each A10 run starts by reading this file and rerunning every test listed under "Tests", and ends
by rewriting the "Last run" section. Brief: `CHANGE-BRIEF.md` ("Build order").

## Last run — run 6, the prop room (Claude Code, 2026-12-17)

- **Revision:** `1df4d90` plus this run's uncommitted changes. Godot 4.7.2.stable.official.ed1daf0bf,
  Compatibility, headless, Windows 11, Git Bash; all tests under the scratch `APPDATA`.
- **Files changed:** new `godot/game/prop_view.gd` (SubViewportContainer: instances
  `props3d/prop_room.tscn` into a SubViewport with its own 3D world while open, orbits the room's
  camera with the move keys, frees the room on close); `godot/game/main.tscn` (`HUD/PropView`,
  `StartMenu/PropRoom` button with an accessible name); `godot/game/menu.gd` (`prop_room_pressed`);
  `godot/game/main.gd` (phase `props`: `enter_prop_room()`, `leave_prop_room()` on Esc);
  new `godot/tests/test_prop_room.gd`; `godot/tests/test_menu.gd` (M6's path to Quit is three Downs
  now and M8 includes the new button: fixture steps only, same 26 checks);
  `CHANGE-BRIEF.md` (run 6 notes R6-1, R6-2); `.uid` files from `--import`.
  Unchanged: `prop_room.tscn`, the granite shader and materials, `check_props3d.gd` (49 / 0).
- **Finding (brief R6-1):** A4's GDD specifies no 3D interaction; its collision is the 2D hit-box
  system. Zhaohui chose "View + orbit camera" over a new physics strike.
- **Result:** `test_prop_room.gd` 18 / 0 at 30, 60, 144 and realtime. Limit: R3 (fight not stepped
  while the room is open) cannot fail through the room alone, because the title screen it opens
  from does not step the fight either. Every other test: same counts as run 5. Summary:
  `logs/a10_run6_summary.txt`.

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

- Menus: `main.menu` (`start_button`, `difficulty_button`, `prop_room_button`, `start_quit`,
  `resume_button`, `to_title_button`, `pause_quit`).
- The prop room is loaded by path at runtime (`prop_view.gd`, `ROOM`); the export must keep
  `props3d/` (run 7: check the pack listing). `main.quit_to_title()` resets to the title screen.
- `main.use_settings(path)`; `main._save_settings()` saves music, effects and `difficulty`.
- New `class_name` -> run `--import` before the tests.
- `teach/tools/make_starter.sh`'s same-file guard fails by design (brief F2, **[OPEN]**).

## Unverified

- No `--import` was run in this session (agent sessions may only call the wrapper); the project's
  `.godot/` cache was already present.
- Nothing was seen on screen; the cost numbers are one process, not three.
- The prop room's look in the game (lighting, granite, camera orbit) is not observed headless:
  HUMAN CHECK in play.
- The menus' look (position 245-395 x 212+, font 12) and any screen reader's announcement are
  not observed headless: HUMAN CHECK in play.
- The audit covers pausing from the fight phase only (the game refuses pause outside intro and
  fight, `main.gd:106`); one scripted P1 and one seed.
