# SOURCES — "Dusk Duel, Finished"

## The game (all footage)

- Repository `walker-dusk-duel-zhaohui-li`, revision `f08a0bf02ed50694c4173341f2f7a25ed2288efd`, project
  `godot/` (Godot 4.7.2 stable, GL Compatibility). Source snapshot: `SOURCE-SNAPSHOT.json`
  (build_id = SHA-256 over 262 files).
- Captured from the isolated copy `capture/game` with the harness changes listed in BUILD-LOG §1, by
  Godot's Movie Maker (`--write-movie`, `--fixed-fps 60`). All gameplay is SCRIPTED-INPUT CAPTURE.
- Game art (A2, generated), sound and music (A2), shaders (A5, hand-written by Zhaohui Li), particles
  (A6), animation clips (A7), the CPU state machine (A9) and the A10 menus, saves, levels and prop room:
  Zhaohui Li's project, built with Claude Code, MIT licence (`LICENSE`, brief Revision 4). The game's own
  audio is heard only in beat B11, from the capture.
- The three Blender props and the granite room: A3 / A4 / A5 of the same project.

## Documents quoted or cited

- `CHANGE-BRIEF.md` (A10 brief, Decisions, Revisions 2–4, R6-1/R6-2).
- `TEST-REPORT.md` (A10 test counts, lines 1112–1118; HUMAN CHECK 2026-12-17, lines 1239–1272).
  Zhaohui's words are quoted as given, with their date: "这些都没有问题，hard版明显难" and "对，和之前一样".
- `GDD.md` Appendix A (A-05, human decision pending); `README.md` (known defects, line 460).

## Film toolkit

- brutalist.art (`D:\courses\7270\brutalist.art-main\brutalist.art-main`), skill `godot-waikthrough`,
  walker mode; Remotion components ClaudeComposerAsk, BrutalistHesitantWriter, WalkerGodotSetup,
  GodotDesignFigure, ClaudeVerdictArtifact, ClaudeTitleOutro. Not modified.
- Narration: Kokoro TTS, voice `am_onyx`, local. Transcription check: faster-whisper `base.en`, local.
- ffmpeg for cuts, crops, remux and audio. No stock footage, no music bed, no paid service.

## Illustrative content

- B00's prompt ("Please use Walker to convert my game design document about …") is a reconstruction,
  labelled illustrative; the real prompts are in `PROMPTS.md`.
- B21's prompt is a suggestion for the viewer, not something that was run.
