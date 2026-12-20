# PROMPTS — every prompt in or behind the film

## On screen

| Beat | Prompt | Status |
|---|---|---|
| B00 | "Please use Walker to convert my game design document about Dusk Duel, a one-on-one martial-arts duel at dusk against a CPU opponent run by a state machine, into a finished Godot game: start and pause menus by keyboard, saved settings, three difficulty levels, the 3D prop room, and a Web export preset. I make the design decisions; you build and check." | **Illustrative reconstruction** written for the film, labelled "reconstructed ask · illustrative · A10 was built in eight runs, each plan approved by Zhaohui" on screen. A10 was built in runs 1–8 from the A10 brief (`CHANGE-BRIEF.md`), with Zhaohui's answers recorded there; it was not one Walker prompt. |
| B21 | "Please use Walker to add one saved setting to my game. Before any code, write the save rules into the brief: the file format, what a corrupt or a newer file does, and when the file may be overwritten. Then build it with a test for each bad file, and let me relaunch the game to check it survives." | Handoff prompt written for the viewer. |

## Behind the work (in the repo)

- The A10 brief (`CHANGE-BRIEF.md`, Revisions 1–4) records Zhaohui's answers to Claude Code's questions
  (decisions, predictions, the difficulty table, the save rules' failure cases), originals kept.
  `HANDOFF.md` and FRICTIONAL.md (A10) trace the eight runs.

## Behind the film

Built by Claude Code (Opus 5.5) as a subagent, from a film brief written by the main Claude Code session
after Zhaohui approved its plan ("开始做影片", then "Approve"). No prompt was sent to any paid service; no
outside fetch was made. See BUILD-PROMPT.md to rebuild.
