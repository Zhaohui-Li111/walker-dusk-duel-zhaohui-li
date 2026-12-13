# SOURCES — "Dusk Duel, State by State" (godot-waikthrough, walker mode)

## Source revisions

- **Game source shown:** `godot/` at `195f8eb`, the last commit that changed `godot/`
  (`git log -1 -- godot/`). `godot/` had no uncommitted changes (only untracked `.uid` files).
- **Teaching projects:** `teach/` at `faf7544` (`git log -1 -- teach/`, the repo's HEAD when the
  film was finished). `teach/starter/` is unchanged since `83776e3`. While the film was being built
  the tryout record, E11/E12 and the matching README/SOURCES/TEST-REPORT rows were uncommitted
  working-tree changes; they were committed as `faf7544` during the build. The film quotes them
  as committed there. `FRICTIONAL.md` and `SUBMISSION.md` still have uncommitted changes; the film
  quotes neither.
- **Versions:** Godot 4.7.2.stable.official.ed1daf0bf, GL Compatibility · Windows 11 Home · Brutalist
  toolkit (course-provided) at `D:\courses\7270\brutalist.art-main\brutalist.art-main`, skill
  `skills/make/godot-waikthrough` in walker mode (not edited) · Kokoro `am_onyx` (local, free) ·
  faster-whisper `base.en` (local) · ffmpeg 9.0.2 · Remotion (the toolkit's).

## Engine evidence

### Capture (this build), isolated copy, scripted input

Made on `capture/game`, a copy of `godot/` built by `tools/make_capture_copy.sh` (window override
3840 × 2160; `tools/capture_a9.gd` copied to its root). Nothing in `godot/` was changed.

| File | SHA-256 | How it was made |
|---|---|---|
| capture/a9_play.avi (984 MB, MJPEG, 3840 × 2160, 60 fps, 48.43 s, 2906 frames) | `53a9b406d5e9cbc87ee17fec37afea219d73586f7ba25cf04ad9ce4c46f5cdac` | Movie Maker, windowed, `--fixed-fps 60 --disable-vsync --resolution 3840x2160 --script res://capture_a9.gd`. **Scripted input** (labelled on screen): Enter, F2 (`debug_ai`), P1's walk, kick and block as `InputEventAction` through `Input.parse_input_event`. P2 Aotake keeps the game's own `CpuFsm` (seed 7271). The driver reads `fsm.history` and fighter state for its log and writes no game state. |
| capture/a9_play.log | `96c64ec832252f3d6c139496cafc9b6f8cbfc08faefbab651b90c9b50f2aba8c` | Its event log: every FSM decision (tick, state, rule, distance, both HP), every input, hit, block and whiff. Ends "capture done, frames 2906; P1 health 44, P2 health 0; low since tick 2077". 0 `SCRIPT ERROR`. |
| capture/dryrun1.log (= dryrun2.log) | `33144399ef0548a3065ff774e289d8952dd6bac394e1bda6faf4d0ef5d5f0044` | Headless dry run of the same driver. Its tick lines equal the windowed take's through tick 1549; from tick 1556 they differ (BUILD-LOG, "Windowed take vs dry run"). |
| tools/capture_a9.gd | `8a70825d323ae3365e6e9d77eea8d185c92db8fc1e7fe223509d50772dcb804a` | The driver, written for this film (adapted from the A7 reel's `capture_a7.gd`). |

Clips cut by `tools/build_media.py` (segments in `beat_sheet.json`, listed in SHOTLIST.md). Real speed
drops alternate 60 fps frames to 30 fps; the 1/4 replays hold each captured frame and carry the
on-screen label "REPLAY 1/4 SPEED · each captured frame held, none added"; crops say "cropped N×".
B07 is one **held frame** (tick 540), labelled so.

### Try runs (this build), scratch copy, real terminal output

`D:\tmp\a9-film-try` holds byte-identical copies of `scripts/run-test.sh` (SHA-256 `b8e66da4…368d`)
and `teach/starter` (`cpu_fsm.gd` SHA-256 `2167ef37…2236`). Three runs of
`GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_state_structure.gd 60`, recorded as text and
shown as labelled terminal cards (not screen captures):

| File | SHA-256 | Result |
|---|---|---|
| capture/try/run1_starter.txt | `e77446122c9d4635238936668fc4d6735b53117ca94ce8e5dcd9c24cc384e102` | starter untouched: 9 checks, 8 failed, exit 1 |
| capture/try/run2_attempt1.txt | `fecd16db2ca1908bc33df251ba198222a4043641329cacd4c1ce66914b06ec4a` | attempt 1 (count down, then decide): FAIL [3] "got 9", 9 checks, 1 failed, exit 1 |
| capture/try/run3_fixed.txt | `78860783ebb339863b1dbcebabff7d54379fe289152adf2476bd81274227da62` | fixed (decide, then count down): 9 checks, 0 failed, exit 0 |
| capture/try/cpu_fsm_attempt1.gd · diff_attempt1.txt | `08248ea0…cc9a5b` · `f394c2de…2d29f2e` | the attempt, **typed by Claude Code** as a reconstruction of the clock-order mistake TRYOUT-RECORD reports; not the classmate's code |
| capture/try/cpu_fsm_fixed.gd · diff_fix.txt | `33105c96…c013` · `f475dd8d…a202` | the fix, typed by Claude Code |

`teach/starter` in the repo was never modified.

## Figures

`tools/build_figures.py` lays out `figures/fig_*.png` from text copied from CHANGE-BRIEF.md,
teach/TUTORIAL.md, teach/TRYOUT-RECORD.md, TEST-REPORT.md and SOURCES.md, one held frame of the capture
(fig_overlay) and the two outside sources below. Hashes in `figures/figures.json`. Editor and terminal
views are reconstructions (GodotDevWorkbench, WalkerGodotSetup) with verbatim excerpts. B00's prompt
card is a reconstructed prompt, labelled illustrative.

## Outside sources (fetched 2026-12-12; copies outside the repo in `D:\tmp\a9-film-refs`)

- Robert Nystrom, *Game Programming Patterns*, "State" — https://gameprogrammingpatterns.com/state.html.
  Quoted in fig_fsm: the four bullets defining a state machine, and "In games, they are most known for
  being used in AI".
- Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", Monolith Productions, Game Developers
  Conference 2006 (paper, https://www.gamedevs.org/uploads/three-states-plan-ai-of-fear.pdf). Quoted in
  fig_why: "Nearly every game that exhibits any A.I. at all uses some form of an FSM to control character
  behavior"; "The FSM for characters in F.E.A.R. has only three states"; "The three states in our state
  machine are Goto, Animate, and UseSmartObject". The only commercial-game claim in the film, and it is
  the paper's own.

The repo's own SOURCES.md says the tutorial consulted no outside references; these two are the film's,
not the tutorial's.

## Repo records quoted

- CHANGE-BRIEF.md (A9, Version 1 and Revisions 2–8): technique, learner, objectives, rules, N16, N17,
  N26–N33.
- teach/TUTORIAL.md (§2 exercise 1, §6 challenge), teach/TRYOUT-RECORD.md, teach/starter/tests/ex1_state_structure.gd.
- TEST-REPORT.md (A9), README.md (F2 / Fn+F2), SOURCES.md (A9 "Who did what", E11, E12).
- `godot/fighter/cpu_fsm.gd`, `godot/fighter/cpu_controller.gd`, `godot/game/ai_debug.gd`.
- Logs: `logs/godot_test_ai_fsm_60fps.log`, `godot_test_ai_debug_60fps.log`, `godot_test_pins_a9_60fps.log`,
  `godot_test_ai_chatter_60fps.log`, cost runs (as cited in FACTCHECK.md).

## Authorship

- **Zhaohui Li:** the technique, learner, objectives, rules and every value in them, the tutorial (written
  in Chinese), the human checks, the tryout with a CSYE 7270 classmate and the edits adopted from it
  (repo SOURCES.md, A9).
- **Claude Code (Opus 5.5):** `cpu_fsm.gd`, `ai_debug.gd`, the tests, the teaching projects and checks
  (repo SOURCES.md, A9).
- **This film:** built by Claude Code (Opus 5.5) as a subagent of the main Claude Code session: capture
  driver, try runs, figures, narration script, edit. Voice is synthetic (Kokoro). No paid service.
  Zhaohui has not yet watched the export (pending).
