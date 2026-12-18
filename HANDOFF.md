# HANDOFF — A10 runs

Each A10 run starts by reading this file and rerunning every test listed under "Tests", and ends
by rewriting the "Last run" section. Brief: `CHANGE-BRIEF.md` ("Build order").

## Last run — run 8a, clean clone and performance (Claude Code, 2026-12-17)

- **Revision:** `1187550` plus this run's uncommitted changes. Godot 4.7.2.stable.official.ed1daf0bf,
  Compatibility, headless, Windows 11, Git Bash.
- **Files changed:**
  - new `PERFORMANCE.md`;
  - new `godot/tests/cost_ai_levels.gd` and its `.uid`;
  - the A10 section appended to `TEST-REPORT.md`;
  - `HANDOFF.md`;
  - logs: `logs/a10r8_clone/` and `logs/godot_cost_*_a10_*.log`.

  No game code changed.
- **Clean clone** of `1187550` into the empty `D:\tmp\a10-check`.
  - `--import` of all three projects: exit 0, 0 `ERROR` lines.
  - It creates the three ignored `.godot/` folders and rewrites the `.import` files with CRLF only.
  - No uncommitted `.uid` files appear.
  - Every test below gives exactly the counts in the table.
  - The main scene run, `--quit-after 120`, exits 0.
  - `--export-pack` from the clone gives the same 173-file list as run 7.
  - Logs and summary: `logs/a10r8_clone/`.
- **Cost, three fresh processes each** (PERFORMANCE.md).
  - Effect A +9 to +10 µs and Effect B +5 to +6 µs (median), as at a6.
  - `cost_ai` gives 5.5–7.5 µs per agent, as at a9.
  - The new `cost_ai_levels` gives 4.5–6.5 µs per agent at easy, normal and hard.
  - One `read()` of 254 µs in `cost_ai` run 2: under budget, cause unknown.
- **`cost_ai_levels.gd`'s first harness check was wrong.** It expected 600 reads, but hitstop skips
  the step. It was corrected to "both agents read once per stepped tick". The first three logs are
  kept as `logs/godot_cost_ai_levels_60fps_a10_firstharness_run*.log`.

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
| `scripts/run-test.sh cost_ai.gd 60 300` | 60 | 21 / 0; run 8a, three processes: per agent median +5.5 to +7.5 µs, slowest `read()` 254 µs (budget 500 µs) |
| `scripts/run-test.sh cost_ai_levels.gd 60 300` (new, run 8a) | 60 | 20 / 0, three processes; per agent +4.5 to +6.5 µs at every level |
| `scripts/run-test.sh cost_effects.gd 60 300` | 60 | 24 / 0, three processes (run 8a); A +9 to +10 µs, B +5 to +6 µs median |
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

- `godot/export_presets.cfg` is committed; `build/` is ignored.
- The clean clone of `1187550` reproduces every count. The clone folder `D:\tmp\a10-check` may be
  deleted.
- **Run 8b:**
  - GDD status labels (needs the course prompt `prompts/zelda-gdd.md`, not in the repo: ask
    Zhaohui);
  - the README A10 section (run steps, controls, test commands with time modes, claimed state and
    evidence, pitch ledger, license, film links);
  - SOURCES.md.
- The final clean clone is of tag `a10` once it exists. Run 8a's clone was of `1187550`.
- `teach/tools/make_starter.sh`'s same-file guard fails by design (brief F2, **[OPEN]**).

## Unverified

- Nothing was seen on screen. The cost numbers are headless CPU only; no GPU or browser figures
  were taken in A10.
- No Web build was played: no templates (Zhaohui's decision 2, brief A1).
- The prop room's look in the game (lighting, granite, camera orbit) is not observed headless:
  HUMAN CHECK in play.
- The menus' look (position 245-395 x 212+, font 12) and any screen reader's announcement are
  not observed headless: HUMAN CHECK in play.
- The audit covers pausing from the fight phase only (the game refuses pause outside intro and
  fight, `main.gd:106`); one scripted P1 and one seed.
