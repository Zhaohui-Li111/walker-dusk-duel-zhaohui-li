# HANDOFF — A10 runs

Each A10 run starts by reading this file and rerunning every test listed under "Tests", and ends
by rewriting the "Last run" section. Brief: `CHANGE-BRIEF.md` ("Build order").

## Last run — run 3, difficulty levels (Claude Code, 2026-12-17)

- **Revision:** `c92a6d7` plus this run's uncommitted changes. Godot 4.7.2.stable.official.ed1daf0bf,
  Compatibility, headless, Windows 11, Git Bash.
- **Files changed:** `godot/fighter/cpu_fsm.gd` (`LEVELS` table with Zhaohui's values, low-health
  values written out as base +0.2 / -0.2; `CpuFsm.new(seed, level)`; no level = the A9 profile, which
  the A9 tests and `teach/` keep; the IDLE hold and decisions use the level's period; BLOCK stays 20;
  lines unchanged); `godot/game/main.gd` (`var difficulty := "normal"`, passed at `:40` and `:98`);
  new `godot/tests/test_ai_difficulty.gd`; `HANDOFF.md`; `CHANGE-BRIEF.md` (run 3 note).
- **Result:** `test_ai_difficulty.gd` 25 / 0, twice each at 30, 60, 144 fps and realtime
  (`logs/a10r3_difficulty_*_pass{1,2}.log`). At its first run, two low-health block checks had too
  few samples (24 and 18, need 25); rounds with an aggressive P1 were added for samples only (the
  file says so); no value changed. Mutant: normal kick 0.55 -> 0.35 fails L5 (0.34 vs 0.55 +/- 0.12),
  `logs/godot_mutation_a10_normal_kick_60fps.log`; the FSM file was restored from a copy.
- **Re-pinned (second commit of run 3):** `test_pins_a9.gd` pin 2 now holds the normal level's
  values, the A9 profile's kept in its comments; 21 / 0 twice (`logs/a10r3_pins_a9_repinned_run{1,2}.log`).
- **Before the re-pin, `test_pins_a9.gd` failed as expected:** 21 checks, 11 failed, all pin 2 (the game's CPU is now
  normal); pin 1 (class) and pin 3 (determinism) hold. Log kept:
  `logs/godot_test_pins_a9_before_repin_a10_60fps.log`. Re-pin is the next commit, on its own (brief A12).
- **`cost_ai.gd`:** one run of four had one `read()` of 806 µs (budget 500 µs; that run's frame-time
  check passed, per agent -0.5 µs); three fresh reruns passed with slowest reads 155, 124, 27 µs
  (`logs/a10r3_cost_ai_rerun{1,2,3}.log`). The same kind of single spike A9 saw once (1585 µs);
  cause still not established. `cost_ai` measures the A9 profile (`CpuFsm.new(seed)`).
- Every other test: same counts as run 2. Summary: `logs/a10_run3_summary.txt`.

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
| `scripts/run-test.sh test_pins_a9.gd 60` | 60 | 21 / 0 after the run 3 re-pin (19 / 0 until run 3) |
| `scripts/run-test.sh test_ai_fsm.gd 60` | 60 | 32 / 0 |
| `scripts/run-test.sh test_ai_debug.gd 60` | 60 | 10 / 0 |
| `scripts/run-test.sh test_ai_chatter.gd 60` | 60 | 9 checks, 1 failed, exit 1: **known limitation** (C3, P1 still, 3 flips in 589 reads = 3.1 per 600; A9 brief N32, accepted) |
| `scripts/run-test.sh test_fsm_current_state.gd 60` (also 30, 144, `realtime 180`) | all four | 5 / 0 in each, twice (run 2) |
| `scripts/run-test.sh audit_pause_fsm.gd 60 400` (also 30, 144, `realtime 400`) | all four | 40 / 0 in each, twice (run 2); about 2 min per run |
| `scripts/run-test.sh test_ai_difficulty.gd 60 600` (also 30, 144, `realtime 900`) | all four | 25 / 0 in each, twice (run 3); realtime about 7 min |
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
- `CpuFsm.current_state` is read-only; new tests read it, not `state`.
- `main.difficulty` ("easy" / "normal" / "hard", default "normal") is read when a round starts;
  run 4 saves it, run 5's menu sets it. `CpuFsm.LEVELS` holds the table.
- Run 5 (pause menu) changes what Esc does: rerun `audit_pause_fsm.gd`, which pauses with Esc.
- `teach/tools/make_starter.sh`'s same-file guard fails by design (brief F2, **[OPEN]**).

## Unverified

- No `--import` was run in this session (agent sessions may only call the wrapper); the project's
  `.godot/` cache was already present.
- Nothing was seen on screen; the cost numbers are one process, not three.
- The audit covers pausing from the fight phase only (the game refuses pause outside intro and
  fight, `main.gd:106`); one scripted P1 and one seed.
