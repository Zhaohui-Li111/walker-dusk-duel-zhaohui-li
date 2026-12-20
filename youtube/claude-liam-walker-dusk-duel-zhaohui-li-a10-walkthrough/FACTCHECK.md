# FACTCHECK — "Dusk Duel, Finished"

Every factual claim in the narration, with its source. "Log" means the driver's JSONL log of the take
used (`capture/run-a-log.jsonl`, `capture/run-b-log.jsonl`); ticks are physics ticks, t = tick / 60 s,
frame index = tick (measured on the probe). Repo paths are at `f08a0bf`.

| Beat | Claim | Source | Status |
|---|---|---|---|
| B00 | One-on-one martial-arts duel at dusk; P1 Akaken is the player, P2 Aotake the CPU | `GDD.md` §1; `CLAUDE.md` "State machine" (`main.gd:36-37`) | OK |
| B00 | A10 adds menus, saved settings, three difficulty levels, a prop room | `CHANGE-BRIEF.md` Build order 2–6; README A10 section | OK |
| B00 | Zhaohui made the design decisions; Claude Code built and checked it | `CHANGE-BRIEF.md` authorship header, Decisions / Revisions 2–4 "— Zhaohui" | OK |
| B00 | The film was played by script | `tools/capture_a10.gd`; every gameplay beat labelled SCRIPTED-INPUT CAPTURE | OK |
| B01 | Plays on the desktop from source; no Web build; templates never downloaded | brief Decision 2, Revision 2 A1; TEST-REPORT run 7 (`--export-release` fails without templates) | OK |
| B01, B20 | Fairness and fun are a human call | `GDD.md:362` A-05 "human decision pending" | OK |
| B02 | Recorded with Movie Maker from an isolated copy, keys sent by script | BUILD-LOG §1; `tools/make_capture_copy.sh` | OK |
| B02 | A cut-off settings file was seeded; the game warns in orange, uses defaults, leaves the file | `tools/seed_scratch.sh` (33 bytes); log check A1/A2 (status `corrupt`, notice shown, file bytes unchanged); `godot/game/settings_store.gd` | OK |
| B02 | Focus starts on Start; in this take the outline shows only from the first key press | log check A2 (focus Start); capture frames 1-174 show no outline, frame 176 on (after Down) does | OK |
| B03 | Down, Enter: normal → hard; warning gone because a valid file was saved | log: Enter tick 220, phase/difficulty hard, check A3 (file valid, notice empty) | OK |
| B04 | Before 33 characters; after `version 1, music off-mute, effects off-mute, difficulty hard` | log `settings_file` events (run A); brief "Save rules", A13 | OK |
| B04 | Broken file not overwritten until a setting changes; whole file validated first | brief "Save rules" (Decision 4 made concrete); `test_settings_store.gd` 40 / 0 | OK |
| B05 | Three Blender props from A3 in the granite room, own 3D world | brief R6-2; `godot/props3d/prop_room.tscn` | OK |
| B05 | D orbits at 60°/s; 3 s = half a turn; A back | brief R6-2; log `prop_camera` events (≈179° after 180 ticks of D; ≈91° back after 90 of A) | OK |
| B05 | View-only; A4 specified no 3D collision | brief R6-1 | OK |
| B06 | Opening punch from nearly 200 px: a whiff | log `attack` event, result `whiff`, gap 177.5 px | OK |
| B06 | The script blocks every second kick Aotake starts | `capture_a10.gd` `block_every = 2`; BUILD-LOG §1 | OK |
| B07 | Blocked kick; landed kick with 4 frames of hitstop, A5 hurt flash (red: `flash_color` default `vec4(1,0,0,1)` in `hurt_flash.gdshader`, and red in the capture), A6 sparks | log `attack` events (blocked, hit); `godot/game/main.gd` hitstop; `hurt_flash.gd`; `godot/effects/hit_spark.tscn` | OK |
| B07 | A7 kick arc (pale, as seen in the capture) keyed in a clip; lanterns on their own clip; embers; A2 generated art | `CLAUDE.md` Clip 1 / Clip 2; `godot/effects/embers.tscn`; GDD art section | OK |
| B08 | Debug text: state, rule, ticks to next decision, cooldown | `godot/game/ai_debug.gd` | OK |
| B08 | Easy: decision every 14 ticks, cooldown 18, block 25 % | `CpuFsm.LEVELS` (`godot/fighter/cpu_fsm.gd`); brief Revision 2 A5 | OK |
| B08 | "next" counts down from 13 | log `decision` events at easy: `next` = 13 after a decision | OK |
| B09 | Pause menu: Resume, Quit to Title, Quit, focus on Resume | log PAUSE checks | OK |
| B09 | Two and a half seconds paused: no CPU decision, no health change | log: pause held 150 ticks; PAUSE check "CPU reads unchanged, health unchanged" | OK |
| B12 | Akaken wins with 44 health; Aotake on 0 | log `round_over` / check A6 | OK |
| B13 | Rematch; Quit to Title; Difficulty cycles; M mutes music, title says so; Quit closes the game | log checks A7–A9, `end` event "Enter on the game's own Quit button"; process exit 0 | OK |
| B13 | Every change saved when made | brief "Save rules" (write on each toggle); `settings_file` events | OK |
| B14 | Between runs: version 1, music muted, effects on, hard | `capture/settings-1-after-run-a.json` | OK |
| B14 | Real save folder never used, bytes unchanged | BUILD-LOG "Real save folder" (SHA-256 before and after) | OK |
| B15 | Fresh process, same folder; music off, Difficulty hard; no warning | run B log check B1 | OK |
| B16 | Hard: decisions every 7 ticks, cooldown 8; blocks more | `CpuFsm.LEVELS`; brief Revision 2 A5 (65 % block) | OK |
| B16 | Akaken loses 0 against 50 | run B log check B3 | OK |
| B17 | Easy won with 44 left, hard lost with Aotake on 50; one round each | logs A6, B3 | OK |
| B17, B19 | Zhaohui's play: "none of these had a problem; hard is clearly harder" (2026-12-17) | `TEST-REPORT.md:1251`, as given "这些都没有问题，hard版明显难" | OK, quoted with date |
| B19 | Menus 26, settings 40 (missing, corrupt, newer, unwritable), levels 25, pause audit 40, prop room 18 | `TEST-REPORT.md:1114-1118` | OK |
| B19 | One known failure: A9 chatter check, accepted | `TEST-REPORT.md:1112`, A9 N32 | OK |
| B20 | Debug text not clamped at the walls | `README.md:460` (`ai_debug.gd` does not clamp it) | OK |
| B20 | No build, source-ready not export-ready | brief Decision 2; TEST-REPORT run 7 | OK |
| B21 | Writing the bad-file cases first | brief Revision 2 A3 (Zhaohui's three failure cases, before run 4) | OK |
| B22 | Title and channel | OUTRO-LOCK: "Dusk Duel, Finished", `@NikBearBrown` | OK |

Names: Zhaohui is voiced "Jow-hway Lee", Akaken "Ah-kah-ken", Aotake "Ah-oh-tah-keh" (Kokoro
respellings; on-screen text keeps the real spelling).
