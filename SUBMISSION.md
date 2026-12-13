# SUBMISSION — Assignment 9

> Prepared by Claude Code from the repository records, 2026-12-12. Fields marked
> **TO DO** wait for work that is not done yet (the tag). Earlier notes are
> kept unchanged in [SUBMISSION-A7.md](SUBMISSION-A7.md), [SUBMISSION-A6.md](SUBMISSION-A6.md),
> [SUBMISSION-A5.md](SUBMISSION-A5.md), [SUBMISSION-A3.md](SUBMISSION-A3.md) and
> [SUBMISSION-A2.md](SUBMISSION-A2.md).

- **Assignment:** Assignment 9 - Teach One Game-AI Technique: Explain, Show, Try
- **Student:** Zhaohui Li
- **Project name:** walker-dusk-duel
- **GitHub repository URL:** https://github.com/Zhaohui-Li111/walker-dusk-duel-zhaohui-li
- **Git tag and submitted commit SHA:** tag `a9`. **TO DO:** the SHA the tag points at goes in the
  Canvas note (a file cannot contain its own commit hash). The source ZIP is `git archive` of that
  commit.
- **Game-source revision shown in the film:** `godot/` at `195f8eb` (the last commit that changed
  `godot/`), `teach/` at `faf7544`. Later commits add only the film source and documentation;
  `godot/` and `teach/` are unchanged.
- **Godot version, renderer, and operating system:** Godot 4.7.2 stable, GL Compatibility,
  Windows 11 Home (Chinese), Intel Core i5-13420H, Intel UHD Graphics.
- **Technique, and where it works in the game:** a finite state machine for the CPU opponent
  Aotake (P2): `godot/fighter/cpu_fsm.gd` (`CpuFsm`), given to P2 by `godot/game/main.gd`. Five
  states (`IDLE`, `APPROACH`, `RETREAT`, `BLOCK`, `KICK`), one decision every 10 physics ticks,
  Zhaohui's rules in priority order, a seeded generator; it returns an `Intent` and writes nothing
  else. Debug view `godot/game/ai_debug.gd`, toggled by the `debug_ai` action (F2). The old
  if/elif `CpuController` and its tests are unchanged (option B). First implementation stage of
  the A8 pitch's AI opponent.
- **Learner (target audience):** a Godot learner with beginner game-development experience who
  knows GDScript, nodes and scenes, but has not designed an FSM (CHANGE-BRIEF.md, "The learner").
- **Exercises and their checks (starter: all FAIL; solution: all PASS):**
  - Exercise 1, state structure: `teach/*/tests/ex1_state_structure.gd`. Solution 9 / 0; starter
    8 of 9 failed, on assertions.
  - Exercise 2, transitions: `ex2_transitions.gd`. Solution 10 / 0; starter 1 of 1 failed.
  - Exercise 3, actions and determinism: `ex3_actions.gd`. Solution 13 / 0; starter 1 of 1 failed.
  - No `SCRIPT ERROR` on either project. Logs `logs/{solution,starter}_<check>_60fps.log`.
- **Measured cost per agent, at how many agents, on what machine:** 5.5–6.5 µs per agent per
  frame (median frame-time difference), at 2 agents (P1 handed to a second FSM in the cost script
  only), budget 500 µs; `read()` mean 3.0–3.3 µs, slowest 25 µs. A6 method, three fresh processes,
  `--fixed-fps 60`, debug view off, on the machine above (`logs/godot_cost_ai_60fps_run{1,2,3}.log`).
- **Tryout (who, date, which exercise; or "none, effectiveness labelled predicted"):** a CSYE 7270
  classmate, 2026-12-12, exercises 1, 2 and 3 (`teach/TRYOUT-RECORD.md`).
- **Final film URL and filename:** https://drive.google.com/file/d/1LNX-SuERzrRK8innNcZXKX40tKlmi_Do/view?usp=sharing · `claude-liam-walker-dusk-duel-zhaohui-li-a9-gamedev.mp4`
- **Final film SHA-256:** `88da94faad8a4a0a5bb91c833364bef7c68025ec0951d41935c49cfde3c44f1a` (68,962,446 bytes, 8:53.9, 3840 × 2160, 30 fps)
- **Summary of my work:** "我做了作业中要求我做的部分" (Zhaohui, 2026-12-12, as given) [I did the
  parts the assignment requires me to do]. Which parts those are, from the record (added by
  Claude Code): the technique choice, learner, learning objectives, observable rules and every
  rule number, scenarios, exercise plan, predictions and short answers (CHANGE-BRIEF.md,
  Revisions 2–8), the human checks in play, `teach/TUTORIAL.md`, the fresh-clone walkthrough and
  the tryout.
- **Known limitations:**
  - State chatter: with P1 standing still, P2 flips between `APPROACH` and `RETREAT` 3.1 times per
    600 ticks against Zhaohui's limit of 3; `test_ai_chatter.gd` fails on it, accepted as it
    stands (brief N32).
  - A kick chosen at 73–150 px against a blocking opponent cannot land (kick reach 72.18 px).
  - At the right wall the AI debug text runs off the screen (`godot/game/ai_debug.gd` does not
    clamp it); seen in the film (B09), not fixed.
  - The chance checks catch large shifts only (margin at least ± 0.12).
  - The cost is a headless measurement on one machine; at Revision 7 one run in six had a single
    `read()` of 1585 µs on a slowed machine, not seen since, cause not established.
  - A passing exercise check shows the code meets the check, not that a learner understood.
