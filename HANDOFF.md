# HANDOFF — A10 runs

Each A10 run starts by reading this file and rerunning every test listed under "Tests", and ends
by rewriting the "Last run" section. Brief: `CHANGE-BRIEF.md` ("Build order").

## Last run — run 1, baseline (Claude Code, 2026-12-17)

- **Revision:** `bd65450` (A10 brief) plus this run's uncommitted changes. Godot
  `v4.7.2.stable.official.ed1daf0bf`, Compatibility renderer, headless, Windows 11, Git Bash.
- **Files changed:** `CLAUDE.md` (A10 pointers: FSM as the CPU, this file, A9 references to tag
  `a9`, A10's allowed changes in "Out of scope"); `HANDOFF.md` (new). No file in `godot/` or
  `teach/` changed.
- **To commit with this run:** the seven generated `.uid` files left uncommitted by A9
  (`godot/game/ai_debug.gd.uid`, `godot/previews/kick_arc_preview.gd.uid`,
  `godot/tests/cost_ai.gd.uid`, `test_ai_chatter.gd.uid`, `test_ai_debug.gd.uid`,
  `test_ai_fsm.gd.uid`, `test_kick_edges.gd.uid`). Never `blender/prop_taiko.blend`.
- **Result:** every count equals the A9 fresh-clone result (`TEST-REPORT.md`, "Fresh clone, machine
  part"). Summary file: `logs/a10_run1_summary.txt`.

## Tests (rerun all at the start of every run)

From the repository root, with `GODOT` set to the console build if `godot` is not on PATH.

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
| `scripts/run-test.sh test_pins_a9.gd 60` | 60 | 19 / 0 |
| `scripts/run-test.sh test_ai_fsm.gd 60` | 60 | 32 / 0 |
| `scripts/run-test.sh test_ai_debug.gd 60` | 60 | 10 / 0 |
| `scripts/run-test.sh test_ai_chatter.gd 60` | 60 | 9 checks, 1 failed, exit 1: **known limitation** (C3, P1 still, 3 flips in 589 reads = 3.1 per 600; A9 brief N32, accepted) |
| `scripts/run-test.sh cost_ai.gd 60 300` | 60 | 21 / 0; per agent median +16.5 µs; `read()` mean 12.85 µs, max 42 µs (budget 500 µs) |
| `GODOT_PROJECT=teach/solution scripts/run-test.sh ex1_state_structure.gd 60` (and `ex2_transitions`, `ex3_actions`) | 60 | 9 / 0, 10 / 0, 13 / 0 |
| `GODOT_PROJECT=teach/starter scripts/run-test.sh ex1_state_structure.gd 60` (and `ex2`, `ex3`) | 60 | exit 1 on assertions: 8 of 9, 1 of 1, 1 of 1 failed; no `SCRIPT ERROR` |

**Other `ERROR:` lines (none is `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource`):**
`ERROR: N resources still in use at exit` in `test_runner`, `test_hit_spark_state`,
`test_anim_states`, `test_kick_edges`, `test_ai_debug`, `test_hurt_flash` (144) and `cost_ai`:
Godot's exit-time leak report from scripts that quit with nodes still alive; present before A10,
no effect on results. `ERROR: CpuFsm: illegal state 99; back to IDLE` in `test_ai_fsm` and
`solution/ex1`: the illegal-state rule's own error log, provoked on purpose (A9 answer 10, N21).

## What the next run may rely on

- The renderer is already Compatibility: no switch for Web (brief "Export target").
- The FSM is P2's controller in play; its tests and the teach checks pass as at A9.
- Run 2 (FSM in the finished game: `current_state`, the pause audit) and run 3 (difficulty) both
  edit `cpu_fsm.gd`; run 3 changes the game's CPU and re-pins `test_pins_a9.gd` in its own commit
  (brief A12).

## Unverified

- No `--import` was run in this session (agent sessions may only call the wrapper); the project's
  `.godot/` cache was already present.
- Nothing was seen on screen; the cost numbers are one process, not three.
