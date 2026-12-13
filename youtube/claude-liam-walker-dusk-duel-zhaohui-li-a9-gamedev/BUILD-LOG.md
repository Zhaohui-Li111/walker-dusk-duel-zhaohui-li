# BUILD-LOG — "Dusk Duel, State by State" (godot-waikthrough, walker mode)

Every deviation, workaround and failure in building this reel. Built by Claude Code (Opus 5.5), as a
subagent of the main Claude Code session, for Zhaohui Li on 2026-12-12. The toolkit, the earlier reels,
everything under `godot/`, `teach/`, `scripts/` and the repo's top-level docs were not edited; nothing was
committed or pushed; no upload; no paid call.

Host: Windows 11 Home China · Python 3.12 (shim `D:\tmp\py3shim\python3`, `PYTHONUTF8=1`) · Godot 4.7.2
(GL Compatibility) · ffmpeg 9.0.2 · Kokoro `am_onyx` (local) · faster-whisper `base.en` (local).
Source shown: `godot/` at `195f8eb`; `teach/` at `faf7544` (`teach/starter` unchanged since `83776e3`).

## 1. What the A9 film brief asks for, and where it is

| Requirement | Beat(s) |
|---|---|
| Walker opening: reconstructed prompt (labelled illustrative), what was built | B00, B01 |
| Explain: what an FSM is, why games use it (cited only), the learner and the five objectives in Zhaohui's words | B02 (Nystrom), B03 (Zhaohui's four problems + Orkin, GDC 2006), B04 (the old if/elif chain), B05 (learner, objectives) |
| Show: the FSM CPU in the real game, debug view on via F2, more than one scenario | B06 far opening, B07 held frame of the debug view, B08 close exchange, B09 low-health defence (all SCRIPTED-INPUT CAPTURE) |
| Show: key lines of `cpu_fsm.gd`, each followed by the behaviour it causes | B10 → B11, B12 → B13, B14 → B15, B16 → B17; B18 what the tests proved |
| Try: exercise 1 from `teach/starter`, failing run with FAIL/HINT, a fix, passing run; the §6 challenge | B19 (exercise), B20 (run 1, 8 failed), B21 (attempt), B22 (run 2, FAIL [3] + HINT), B23 (fix), B24 (run 3, 0 failed), B25 (CROUCH challenge) |
| Close: what the checks prove and don't; the tryout (TRYOUT-RECORD only); next step; contributions; revision | B26, B27 (Verdict), B28 (Your Turn), B29 (outro) |

Segments (beat_sheet metadata): Explain B00–B05, Show B06–B18 (longest), Try B19–B25, Close B26–B29.

## 2. Skill and components

- The brief named a `show-tell` skill; **it does not exist** in the toolkit (no `skills/**/show-tell*`).
  The film uses the `godot-waikthrough` skill in walker mode with the ai-explainer components it ships:
  `ClaudeComposerAsk`, `BrutalistHesitantWriter`, `GodotDesignFigure`, `GodotDevWorkbench` (code mode),
  `WalkerGodotSetup` (terminal mode), `ClaudeVerdictArtifact`, `ClaudeTitleOutro`.
- The skill's folder is spelled `godot-waikthrough` (sic); the CLI is `./art godot-waikthrough`.

## 3. Capture (new, isolated copy, scripted input)

- `tools/make_capture_copy.sh` copies `godot/` to `capture/game` (4K window override, driver
  `capture_a9.gd` added). Movie Maker, absolute output path, `--fixed-fps 60 --disable-vsync`.
- P2 keeps the game's own `CpuFsm` (seed 7271 for round 1). P1 is driven by `InputEventAction`s: still for
  300 ticks (scenario 1, far opening), then a small bot (walk in, kick, block P2's kicks) for scenarios 2 and
  3. F2 is tapped in the intro (tick 140) and again on the result screen (tick 2846).
- **Windowed take vs dry run.** Two headless dry runs were identical. The windowed take's tick lines equal
  them through tick 1549; there the bot pressed block on the same tick P2 chose KICK, and in the windowed
  run the block did not take before the hit (P1 hit at 1556, HP 44; in the dry run the kick is blocked).
  From then on the two fights differ. P2's decisions are the same rules on a different fight. The film
  times every beat from `capture/a9_play.log` (the take used), not from the dry run; B09 was re-timed
  (low health at 2077, K.O. 2665, result 2756, F2 off 2846; the dry run had 1777 / 2264 / 2355 / 2445).
- **Rule 2 is not in the capture:** P2 never came within 30 px while low on health. The film says so
  (coverage `not_shown_in_play`), with middle-distance KICK against a blocker and the illegal state.
- **Defect seen, reported, not fixed (out of scope):** at the right wall the debug text is drawn at
  `x − 40` from P2 with no clamp to the viewport (`godot/game/ai_debug.gd`, `_draw`), so it runs off the
  screen ("BLOCK 1 oppo…", "next 19 cd 0 L…", `_qc/wall_2101.png`) and LOW HP is cut off. B09's narration
  says so. Clamping it is Zhaohui's decision.
- Crops (labelled "cropped N×"): B06 replay, B08, B11, B13, B15, B17 at 4K `[840, 690, 2160, 1215]`
  (1.8×); B09 at the right wall `[1920, 900, 1920, 1080]` (2.0×), full frame for the result screen. Slow
  segments are labelled 1/4 replays, each captured frame held. B07 is a **held frame** (tick 540).
- The capture also shows the A5 hurt flash and A6 hit sparks; neither is part of A9.

## 4. Try runs (scratch copy, recorded terminal output)

- `D:\tmp\a9-film-try` holds byte-identical copies of `scripts/run-test.sh` and `teach/starter`; imported
  once. Three runs of `GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_state_structure.gd 60`:
  untouched (9 checks, 8 failed, exit 1), attempt 1 (FAIL [3] "the first decision is on read 10, counted
  from 0 (got 9)" with its HINT; 1 failed, exit 1), fixed (0 failed, exit 0). Output saved in
  `capture/try/` and shown as **terminal cards** (WalkerGodotSetup terminal mode, labelled "RECORDED
  OUTPUT · scratch copy … excerpt"), not screen captures.
- The attempt and the fix were **typed by Claude Code**; the attempt reconstructs the clock-order mistake
  TRYOUT-RECORD.md reports, labelled "LEARNER ATTEMPT, reconstructed · typed by Claude Code". The film does
  not show the classmate's code or claim anything beyond TRYOUT-RECORD.md.
- The `ERROR:` lines in each run are the check's own illegal-state setup (`push_error`, exercise 1
  check 6), not failures (brief N21).

## 5. Narration

- Kokoro `am_onyx`, 30 beats; respellings Zhaohui → Jow-hway, Akaken → Ah-kah-ken, Aotake → Ah-oh-tah-keh.
  faster-whisper read every clip back (`_qc/transcripts.json`).
- **Re-voiced after the transcript (reworded):** B02 (twice; "In this picture, approach is the current
  state"), B04, B06, B07, B08, B10, B11, B14, B16, B17, B19, B20, B25, B26, B27 ("enum" → "list of
  states", "read number ten", "C, S, Y, E", "starts at forty, then counts down", "minus one, an illegal
  state"); B09 rewritten for the real take and the clipped debug text.
- **Accepted readings:** "Zhao Hui" / "jowh way"; "Arotake" / "Otake" / "Auro Take"; "Nistrom"; "fear"
  (F.E.A.R.); "block role"; "a line"; "Use LAM in forbear" (sign-off, as in A6/A7); "Nick Bear Brown";
  "195F8eB"; "C-S-Y-E7270".

## 6. Rendering

- Two Remotion queues (`tools/render_queue.sh`), staggered, `TEMP`/`TMP`/`TMPDIR` on `D:\tmp\remotion`.
- `remotion_scenes.py` stamps each render into `beat_sheet.json`, so the sheet was only rebuilt when no
  render was running; `build_beatsheet.py` now carries a render stamp forward when a beat's props are
  unchanged.
- **Stamp race:** the two queues each wrote `beat_sheet.json` after every beat, so the last writer dropped
  the other queue's render stamps (B02, B04, B10, B14, B18, B20, B22, B24, B26, B28 lost theirs; all ten
  had exited 0). Their media files were checked (each duration matches its narration within 0.04 s) and
  the stamps restored from the files' modification times. A copy of the sheet before the fix is
  `_qc/beat_sheet_after_queues.json`. Next time: one queue, or stamps merged on write.
- Re-rendered after the queues: B07 (the real held frame replaced a placeholder), B19 and B27 (`--force`;
  revision labels changed from `785b2f8` to `83776e3` / `faf7544` after `teach/` was committed during
  the build). All 22 Remotion beats exit 0.
- Footage beats cut by `tools/build_media.py` after the capture (B06, B08, B09, B11, B13, B15, B17); each
  clip's length equals its narration within 0.015 s (no retiming of the action).

## 7. QC and checks

- **Visual QC:** frames at 15 / 50 / 85 % of every beat (`_qc/contact_1..6.png`) and extra footage frames
  (`_qc/fx_sheet.png`), read by Claude Code. No BLOCKER or MAJOR. MINOR, kept: on the terminal cards
  (B20, B22, B24) the one-line result under the terminal touches the "RECORDED OUTPUT …" source line
  below it (both still readable); the held-frame callouts and figure footnotes are small at 4K but above
  the floor; the debug text clipping in B09 is the game's (§3), shown and narrated, not hidden.
- `./art godot-waikthrough --check`: **PASS** before and after export (7 implemented features, 9 evidence
  intervals, capture 3840 × 2160, 48.43 s; `_qc/walkthrough_check_after_export.json`). It checks structure,
  hashes and intervals, not truth.
- **GATE T** in `./art final`: **PASS**, 0 FAILs (`TYPECHECK.md`); the seven capture beats are skipped as
  "no video" by the checker, as in A7. A masked GATE T for the footage labels was **not** run (deviation);
  the labels are drawn at 56 px, above the 41 px floor A7 measured with the same script.
- **Transcripts:** every beat read back by faster-whisper (`_qc/transcripts.json`); see §5. The exported
  outro read back: "…This was LAM in for bear. Dusk dual state by state at Nick Bear Brown." (accepted
  readings), followed by clean silence to the end.
- **Audio:** whole film mean −27.0 dB, max −3.1 dB; last 9 s mean −27.9 dB, max −5.5 dB; no clipping.
- Game tests were **not re-run** for this film: it quotes TEST-REPORT.md and the committed logs. The
  capture, the dry runs and the three try runs had no `SCRIPT ERROR`.
- **Not done by Claude Code, pending for Zhaohui:** watching and listening to the export end to end, and
  uploading it to the course media storage.

## 8. Final export

- `./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape`: status `ready`, 30/30 slots
  filled, receipt `exports/landscape/claude-liam-walker-dusk-duel-zhaohui-li-a9-gamedev.verified.json`.
- Master: `exports/landscape/claude-liam-walker-dusk-duel-zhaohui-li-a9-gamedev.mp4`, 533.87 s (8:53.9),
  3840 × 2160, 30 fps, H.264 + AAC, 68,962,446 bytes,
  SHA-256 `88da94faad8a4a0a5bb91c833364bef7c68025ec0951d41935c49cfde3c44f1a`. Beat timings:
  `_qc/beat_timings.txt`. Segments: Explain 0:00–2:07.9 (incl. walker opening), Show 2:07.9–6:01.6
  (3:53.8, longest), Try 6:01.6–7:21.3, Close 7:21.3–8:53.9.

## 9. Disk and git

- Everything is on D:. Files over 25 MB (`capture/a9_play.avi` 984 MB, `clips/_work/master.wav`, the
  master MP4) are all git-ignored (`git check-ignore`). Nothing was staged, committed or pushed.
- Outside the repo: `D:\tmp\a9-film-try` (scratch try copy), `D:\tmp\a9-film-refs` (Nystrom/Orkin
  copies), `D:\tmp\remotion` (render temp).

## Human gate: watched (2026-12-12)

Zhaohui watched and listened to the export (`exports/landscape/claude-liam-walker-dusk-duel-zhaohui-li-a9-gamedev.mp4`,
SHA-256 `88da94faad8a4a0a5bb91c833364bef7c68025ec0951d41935c49cfde3c44f1a`) and answered, as given:
"Watched, it's OK". Recorded by Claude Code; no change requested. The debug-text clipping at the right
wall (deviation 3) was pointed out before the viewing and stays unfixed. Uploaded by Zhaohui to the
course Google Drive: https://drive.google.com/file/d/1LNX-SuERzrRK8innNcZXKX40tKlmi_Do/view?usp=sharing
