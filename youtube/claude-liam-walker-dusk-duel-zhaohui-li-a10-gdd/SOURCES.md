# SOURCES — "Dusk Duel, Specified"

Built by Claude Code (Opus 5.5) for Zhaohui Li, CSYE 7270 A10 Film 2, 2026-12-18, with the brutalist.art
`godot-gdd` skill in walker mode (`D:\courses\7270\brutalist.art-main\brutalist.art-main\skills\make\godot-gdd`).

## Source shown

- Repository `walker-dusk-duel-zhaohui-li` at `f08a0bf02ed50694c4173341f2f7a25ed2288efd` (same as film 1; game code
  unchanged since `1187550`).
- `GDD.md`, SHA-256 `98195d42a7219922b1da80cefb96e8902a4421fc4367e3538834a4a9b4e3bfa2` (version 1, 2026-10-22, with
  Appendix A, 2026-12-17). Unchanged by this build.
- Documents read in full or by section: GDD.md (all), CHANGE-BRIEF.md (all), README.md (A10), TEST-REPORT.md (A10),
  PERFORMANCE.md, HANDOFF.md, FRICTIONAL.md (A10 entries), SOURCES.md (A10), pitch/PROJECT-BRIEF.md ("Current lists").
  Copies are in `evidence/repo/`; run logs in `evidence/logs/`; repository images in `evidence/images/`. All hashed in
  `gdd-evidence.json`.

## Footage (reused, no new capture)

Film 1 ("Dusk Duel, Finished", `youtube/claude-liam-walker-dusk-duel-zhaohui-li-a10-walkthrough/`), take 4, copied
byte for byte into `capture/`:

| File | SHA-256 | Equals film 1 CAPTURE.md |
|---|---|---|
| capture/run-a.avi | b059b9b978f2e0ea4b4296fd9ced4fb3996c0131788713e6a0f20a9a6bd6dbaa | yes |
| capture/run-b.avi | f26706306ba9489ac7153491a67d76e3299caacf613b3172d5041ef1c96f3ca7 | yes |
| capture/run-a-log.jsonl | 51c1b7389480c9f7bb61e80f5c97762a8e35674fa146f80c23e47b89bfb85d71 | copied |
| capture/run-b-log.jsonl | 87d9ce27952f9cab04b15b11da8e459595778b1135f1eed69cab3a46ed621919 | copied |

Method (film 1 CAPTURE.md): SCRIPTED-INPUT CAPTURE, Godot 4.7.2 Movie Maker, `--fixed-fps 60`, native 3840 × 2160,
an isolated copy of `godot/` with a capture driver autoload, scratch APPDATA. Not a playtest.

## Generated here

- Narration: Kokoro `am_onyx` (local, free), `runtime/scripts/generate_audio_kokoro.py`.
- Remotion scenes: `ClaudeComposerAsk`, `BrutalistHesitantWriter`, `GodotDesignBoard`, `GodotDesignFigure`,
  `WalkerGodotSetup` (terminal), `ClaudeVerdictArtifact`, `ClaudeTitleOutro`, rendered by
  `runtime/scripts/remotion_scenes.py`.
- Figures: `tools/build_figures.py` (PIL), numbers and phrases copied from the evidence copies;
  sources per figure in `figures/figures-sources.json`.
- Terminal beats B21 and B26 show the output of read-only `sed`/`grep` commands run by `tools/build_beatsheet.py` on
  the evidence copies.

## Tools adapted from film 1 (copied, then edited in this reel)

`build_media.py` (label size 56 → 52 for longer labels), `transcribe.py`, `contact_sheet.py` (beat selection),
`pad_audio.py`, `build_shotlist.py`, `render_queue.sh`, `crops.json`; `events.py` and `build_beatsheet.py` adapted from
film 1's builder.

## Zhaohui's words

Quoted only from the repository, as given: FRICTIONAL.md (ledger account; the five capacities), TEST-REPORT.md
(HUMAN CHECK, relaunch), CHANGE-BRIEF.md (decisions, predictions, Revisions 2-4). Translations are Claude Code's,
as recorded in those files.

## Corrections applied while scripting

- Version 1's "white spark" checked against the capture: the spark is white, the hurt flash red; narration says both.
- Prediction 11.2 is reported as "succeeds, but a ZIP", as TEST-REPORT and brief A14 record.
- Ledger item 5: Zhaohui's account says "the browser that was tried"; the settled record is "No browser was tried".
