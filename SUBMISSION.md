# SUBMISSION — Assignment 10

> Prepared by Claude Code from the repository records, 2026-12-19, in the handout's field order.
> Fields marked **TO DO (Zhaohui)** are Zhaohui's to write. Earlier notes are kept unchanged in
> [SUBMISSION-A9.md](SUBMISSION-A9.md), [SUBMISSION-A7.md](SUBMISSION-A7.md),
> [SUBMISSION-A6.md](SUBMISSION-A6.md), [SUBMISSION-A5.md](SUBMISSION-A5.md),
> [SUBMISSION-A3.md](SUBMISSION-A3.md) and [SUBMISSION-A2.md](SUBMISSION-A2.md).

- **Assignment:** Assignment 10 - Final Project: From Brief to Export
- **Student:** Zhaohui Li
- **Project name:** walker-dusk-duel ("Dusk Duel")
- **GitHub repository URL:** https://github.com/Zhaohui-Li111/walker-dusk-duel-zhaohui-li
- **Tag a10 commit SHA:** tag `a10`. The SHA the tag points at goes in the Canvas note (a file cannot
  contain its own commit hash). The commits after `40a5b28` add only documents and logs
  (this file, the renamed A9 note, TEST-REPORT.md, HANDOFF.md and the clean-clone logs; nothing in `godot/`,
  `teach/` or `scripts/`); a clean clone of `40a5b28`
  reproduced every check (`logs/a10_tag_clone/summary.txt`), and so did a clean clone of the
  commit that added them (`logs/a10_final_clone/`).
- **Game-source revision shown in both films:** `f08a0bf02ed50694c4173341f2f7a25ed2288efd`
  (`f08a0bf`). Later commits add only the film sources, documents and logs; `godot/` and `teach/`
  are unchanged since then.
- **Godot version, renderer, and operating system:** Godot 4.7.2 stable
  (`4.7.2.stable.official.ed1daf0bf`), GL Compatibility, Windows 11 Home China 10.0.26300,
  Intel Core i5-13420H, Intel UHD Graphics.
- **Renderer changed for export (yes/no; if yes, from what):** no. The game has used GL
  Compatibility since the start, which the Web target requires.
- **Game-AI or systems element, in one sentence:** the A9 finite-state CPU (`CpuFsm`, five
  states, a 30 / 90 px buffer against flicker) now runs in the finished game through the menus,
  pause, rematches and saved settings, gains Zhaohui's three difficulty levels (easy / normal /
  hard, normal the default) and a read-only `current_state`, and was audited against pause
  (`audit_pause_fsm.gd`, 40 / 0).
- **Persisted data and save rules (one line):** music mute, effects mute and difficulty in
  `user://settings.json` (`{"version": 1, ...}`), validated whole before use; missing → defaults,
  corrupt or wrong type → warn and defaults without overwriting, newer version → never written,
  writes go to a `.tmp` file renamed over the old one, and a failed write warns while the game
  plays on (`test_settings_store.gd`, 40 / 0).
- **State claimed (source-ready or export-ready) and its evidence:** source-ready, not
  export-ready. A clean clone of tag `a10` imports with no errors and reproduces every check count
  (`logs/a10_tag_clone/summary.txt`); the `Web` preset's `--export-pack` exits 0 with 173 files;
  `--export-release` fails because no export templates are installed (TEST-REPORT.md, A10).
- **Export target; templates installed (yes/no):** Web (single-threaded preset `Web`); no.
- **Export package filename and SHA-256 (if built):** none built (no templates). The pack made
  with `--export-pack` was only listed and inspected, not submitted.
- **Pitch ledger (delivered / changed / dropped counts):** 2 delivered / 3 changed / 0 dropped
  (items 2 and 4 delivered; items 1, 3 and 5 changed; confirmed by Zhaohui, brief Revision 4;
  README "Pitch ledger").
- **License for my contributions:** MIT ([LICENSE](LICENSE), copyright Zhaohui Li; `teach/` MIT
  too). Generated music and sound effects keep their non-commercial terms (SOURCES.md).
- **Walkthrough film URL, filename, SHA-256:**
  https://drive.google.com/file/d/1Ghj1oPq-wS9e1usqGu8UHJIgcYRxylB3/view?usp=sharing,
  `claude-liam-walker-dusk-duel-zhaohui-li-a10-walkthrough.mp4`,
  `ccb3d3ec86e32ea8687d6fdd61a541473aa5299d5f34cb56b629c2912b7a2346`
- **GDD film URL, filename, SHA-256:**
  https://drive.google.com/file/d/1aQZEiur1Ad6bzCrCkp3vQTZ4Wx7NUiRP/view?usp=sharing,
  `claude-liam-walker-dusk-duel-zhaohui-li-a10-gdd.mp4`,
  `7e10f664cde3f5c8175922632eaa8e5f38109179bffd7f76f6d4f04477972f14`
- **Summary of my work:** drafted by Claude Code as a list from the record; adopted by Zhaohui as
  the summary ("就这么写吧", 2026-12-19, "write it like that"). In A10 Zhaohui:
  - answered every decision in the brief (CHANGE-BRIEF.md, decisions 1–8, Revisions 2–4);
  - wrote the predictions (9–12, and the export and failure-case predictions in Revisions 2–3);
  - set the difficulty table and the low-health rule (Revisions 2–3);
  - chose the prop room's interaction (view and orbit camera, run 6);
  - played the game and did the restart check by hand (TEST-REPORT.md, HUMAN CHECK);
  - wrote the ledger accounts and the five capacities in FRICTIONAL.md;
  - confirmed the licence and the pitch ledger (Revision 4);
  - watched and uploaded both films.
- **Known limitations:**
  - No browser: nothing has run on Web, so whether the game plays there is unknown.
  - `test_ai_chatter.gd` C3 still fails (3.1 flips per 600 ticks against 3; A9 N32, accepted).
  - One slow `read()` (254–1585 µs) every few processes; cause unknown (PERFORMANCE.md).
  - 1 of 5 fresh-clone imports of `godot/` crashed at exit (code 139) after finishing; the
    other four, and every test after the crash, were fine; cause unknown (TEST-REPORT.md).
  - Benchmarks are headless CPU on desktop only: no GPU or Web figures.
  - `teach/tools/make_starter.sh` fails its same-file guard by design, because the game's FSM has
    moved past A9; kept by Zhaohui's decision (brief Revision 4).
  - The CPU's fairness and fun are not settled (GDD A-05), and the GDD's missing sections and
    human gates stay open (GDD A.2, A.3, A.5).
  - Shown in the walkthrough film, not fixed: the F2 debug text runs off at the right wall, the
    orange warning overlaps Aotake's hat, and the menu's focus outline is not drawn until the
    first key press.
