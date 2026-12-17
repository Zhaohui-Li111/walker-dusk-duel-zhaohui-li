# HANDOFF — A10 runs

Each A10 run starts by reading this file and rerunning every test listed under "Tests", and ends
by rewriting the "Last run" section. Brief: `CHANGE-BRIEF.md` ("Build order").

## Last run — run 2, the FSM in the finished game (Claude Code, 2026-12-17)

- **Revision:** `fa53395` plus this run's uncommitted changes. Godot 4.7.2.stable.official.ed1daf0bf,
  Compatibility, headless, Windows 11, Git Bash.
- **Files changed:** `godot/fighter/cpu_fsm.gd` (read-only `current_state`, outside the exercise
  markers; `state` and every rule unchanged); new `godot/tests/test_fsm_current_state.gd`; new
  `godot/tests/audit_pause_fsm.gd`; `CHANGE-BRIEF.md` (fact corrections F1, F2, appended);
  `HANDOFF.md`. Not changed: `main.gd`, `fighter.gd`, every existing test, `teach/`.
- **Result:** both new files pass twice each at 30, 60, 144 fps and realtime (`logs/a10r2_*_pass{1,2}.log`).
  The audit found **no gap**: in all 8 cases (pause at IDLE, APPROACH, RETREAT, mid-BLOCK, KICK,
  right after a decision, one read before one, during hitstop) the FSM made no read while paused
  and all 799 reads of the round equal the unpaused reference's. Why: `main.step()` returns at once
  while paused (`main.gd:56`), so no controller is read. Prediction 9 therefore did not find a
  defect; the audit is the evidence that pause and the FSM are safe together today.
- **The audit can fail:** a temporary mutant in `main.gd` that let P2's controller read while
  paused failed 16 checks (P2 and P3 in every case after round start);
  `logs/godot_mutation_a10_pause_reads_60fps.log`. `main.gd` was restored with `git checkout`
  (`git status` clean for it).
- Every earlier test: same counts as run 1. Summary: `logs/a10_run2_summary.txt`.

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
| `scripts/run-test.sh test_fsm_current_state.gd 60` (also 30, 144, `realtime 180`) | all four | 5 / 0 in each, twice (run 2) |
| `scripts/run-test.sh audit_pause_fsm.gd 60 400` (also 30, 144, `realtime 400`) | all four | 40 / 0 in each, twice (run 2); about 2 min per run |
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

- The renderer is already Compatibility: no switch for Web (brief "Export target").
- `CpuFsm.current_state` exists and is read-only; new tests read it, not `state`.
- Run 3 (difficulty) changes the game's CPU: `test_pins_a9.gd` is re-pinned in its own commit
  (brief A12); the audit's reference is recomputed each run, so it needs no re-pin.
- Run 5 (pause menu) changes what Esc does: rerun `audit_pause_fsm.gd`, which pauses with Esc.
- `teach/tools/make_starter.sh`'s same-file guard now fails by design (brief F2, **[OPEN]**).

## Unverified

- No `--import` was run in this session (agent sessions may only call the wrapper); the project's
  `.godot/` cache was already present.
- Nothing was seen on screen; the cost numbers are one process, not three.
- The audit covers pausing from the fight phase only (the game refuses pause outside intro and
  fight, `main.gd:106`); one scripted P1 and one seed.
