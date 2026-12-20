# HANDOFF — A10 runs

Each A10 run starts by reading this file and rerunning every test listed under "Tests", and ends
by rewriting the "Last run" section. Brief: `CHANGE-BRIEF.md` ("Build order").

## Last run — run 8b, GDD labels, README, SOURCES (Claude Code, 2026-12-17)

- **Revision:** `77aaa8a` plus this run's uncommitted changes. Godot 4.7.2.stable.official.ed1daf0bf.
- **Start-of-run rerun:** every test below gave its listed count (`logs/a10_run8b_summary.txt`).
  The only failures are the known `test_ai_chatter` C3 and the starter checks, which fail on
  assertions by design.
- **Files changed (documents only, no game code):**
  - `GDD.md`: a header note and Appendix A (37 features labelled proposed / implemented / tested
    / human decision pending, following the Zelda prompt Zhaohui pasted; human gates; the prompt's
    18 sections mapped; art provenance; where version 1 no longer matches the build). Sections
    1–10 are unchanged. `GDD.pdf` was not regenerated and still shows version 1.
  - `README.md`: "Run it" (4.7.2, import, the wrapper), the A10 controls, and a new "Assignment 10"
    section (what changed, claimed state and evidence, checks with time modes, pitch ledger,
    limitations, licence, film placeholders).
  - `SOURCES.md`: the A10 section and the share-of-code row.
  - `TEST-REPORT.md`: Zhaohui's human checks (2026-12-17, the full flow and the relaunch), with
    logs `logs/a10_human_play*.log` and `logs/a10_human_restart_settings_after_launch1.json`.
  - `HANDOFF.md`.
- **Real save folder:** Zhaohui's play wrote the real `user://settings.json` (music muted, hard).
  That is the player's own file and was left as it is.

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

- Every document the handout lists now has an A10 part. FRICTIONAL.md has Zhaohui's accounts of
  the changed ledger items and the five capacities (`9bed2b9`).
- Settled by Zhaohui (brief Revision 4): the F2 guard is kept as a known limitation, the MIT
  licence is confirmed, and the pitch-ledger results are confirmed.
- **Open for Zhaohui:**
  - the GDD's missing sections and human gates (GDD A.2, A.3, A.5).
- **Films (2026-12-19):** both made, checked and watched by Zhaohui ("Both watched"); links,
  file names and SHA-256s in README ("A10 films"). Their sources are under `youtube/` (big media
  ignored).
- **Tag and clean clone (2026-12-19):** a clean clone of `40a5b28` reproduced every count in the
  table below, the main scene and the 173-file pack (`logs/a10_tag_clone/summary.txt`). The final
  tag `a10` is the commit that adds SUBMISSION.md and those logs; it is checked again by a clean
  clone after tagging (results reported in chat and in the next commit, if any).
- **Next:** push `main` and `a10`; the source ZIP (`git archive` of `a10`).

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
