# CHANGE-BRIEF — Assignment 10: final project, from brief to export

> **Version 1 · DRAFT · 2026-12-17.** This file replaces the A9 brief, which stays in history at
> tag `a9` (`git show a9:CHANGE-BRIEF.md`; earlier briefs at `a3`–`a8`). Within A10 it is only
> appended to, with dated revisions.
>
> **Authorship.** As in A9, every section heading names its author. "— Zhaohui" sections are
> Zhaohui's answers to Claude Code's 12 questions (chat, 2026-12-17), translated where given in
> Chinese, with nothing added; the originals are in the appendix, as given. "— Claude Code"
> sections are project facts, proposals for Zhaohui's approval, and review notes (numbered
> A1, A2, …). Items Zhaohui still has to settle are marked **[OPEN]**.
>
> **Timing.** To be committed before the first build run. Nothing in `godot/` or `teach/` was
> changed before this brief.

## Project facts — Claude Code (checked 2026-12-17, at `21228fc` = tag `a9`)

- **Engine and renderer.** Godot 4.7.2 stable; `renderer/rendering_method="gl_compatibility"` and
  the same for mobile (`godot/project.godot`). Project name `walker-dusk-duel`. Viewport 640 × 360.
- **The game-AI element in play.** `CpuFsm` (`godot/fighter/cpu_fsm.gd`) is already P2's
  controller in the real game: `main.gd:37` and per round `main.gd:94` (seed `7270 + round`).
  Five states (`IDLE`, `APPROACH`, `RETREAT`, `BLOCK`, `KICK`, `:35`); a decision every 10 ticks
  (`:37`); two lines with a buffer between them, 30 / 90 px (`:39-40`, brief A9 Revision 8). The F2
  debug view is `godot/game/ai_debug.gd`. Its state is a plain `var state: int` (`:51`), which tests
  read and which `test_ai_fsm.gd:220` writes (99) to exercise the illegal-state rule.
- **What the A9 checks covered.** `test_ai_fsm.gd`, `test_ai_chatter.gd`, `test_ai_debug.gd`,
  `test_pins_a9.gd`, `cost_ai.gd`; `teach/starter` and `teach/solution` with their own checks.
  Known limitation carried over: the chatter check C3 fails in the P1-still scenario (3.1 flips per
  600 ticks against a limit of 3; A9 brief N32, accepted by Zhaohui).
- **Other live systems around the FSM in the game.** `main.gd`'s phases title → intro → fight →
  ko → result (`main.gd:4`); pause (Esc/P, `set_paused`, `:105-116`) and hitstop skip `step()`;
  the A5 hurt flash, A6 sparks and embers, A7 lantern and kick arc, the audio director and the HUD.
- **Persistence.** None today: no `user://` path, `FileAccess` write or `ConfigFile` in game code.
  Music and effects mute are toggled with M / N (`main.gd:175-176`) through
  `audio_director.gd:83-90` (`AudioServer.set_bus_mute` on the `Music` and `Effects` buses) and
  are lost on restart.
- **Front door.** The title, "PAUSED" and the controls hint are drawn with `draw_string`
  (`hud.gd:24-38`): no `Control` node, no keyboard focus, no `accessibility_name`. Enter starts
  a round (`main.gd:84-86`).
- **Export.** No `godot/export_presets.cfg`. No export templates installed. C: has 8.9 GB free;
  the 4.7.2 templates are about 1.3 GB as a download (handout).
- **Renderer risk for Web.** The Web target needs Compatibility and GDScript: both already hold.
  Searched `godot/` for the handout's risk list: no `Decal`, no compute shader, no particle
  `trail_enabled`, no particle `collision_mode`. The particle scenes are `godot/effects/embers.tscn`
  and `hit_spark.tscn`. Hand-written shaders in `godot/shaders/` (Zhaohui's) are already compiled
  and checked under Compatibility (A5 tests). Not yet seen in a browser.
- **The 3D layer.** The A3 Blender props and the A4/A5 granite room are `godot/props3d/prop_room.tscn`,
  a separate scene, not in `main.tscn`. `check_props3d.gd` tests it (49 / 0).
- **Generated files not committed.** Seven `.uid` files (`ai_debug.gd.uid`, `kick_arc_preview.gd.uid`,
  `cost_ai.gd.uid`, `test_ai_chatter.gd.uid`, `test_ai_debug.gd.uid`, `test_ai_fsm.gd.uid`,
  `test_kick_edges.gd.uid`). `blender/prop_taiko.blend` has an uncommitted change from before A5;
  it stays out of A10.
- **Missing documents.** `HANDOFF.md` and `PERFORMANCE.md` do not exist yet.
- **The A8 pitch's "will exist" list** (`pitch/PROJECT-BRIEF.md`, "Current lists", 2026-11-24):
  1. A Web export that plays a full match and a rematch in Microsoft Edge on this machine (Milestone 1).
  2. A CPU opponent with more deliberate decisions, distance-aware attack choice, better block timing
     and adjustable difficulty.
  3. Repeatable CPU and GPU benchmarks, desktop against Web.
  4. Wider tests: complex combat interactions, repeated matches, state transitions, edge cases.
  5. A test report a stranger can re-run, naming the browser environment.

## Decisions — Zhaohui

Answers to Claude Code's questions, as given (translated where Chinese; originals in the appendix).

1. **Export target:** Web.
2. **Templates / state claimed:** source-ready, not export-ready (templates not downloaded).
3. **Persisted data:** music mute and effects mute.
4. **Save rules:** the handout's rules are accepted.
5. **Menu:** Start.
6. **3D props:** integrated together (into the one game).
7. **Adjustable difficulty:** deliver it.
8. **Pitch ledger, predicted:** "CPU/GPU benchmarks: desktop vs Web" → changed; every other item →
   delivered.

## Predictions — Zhaohui

9. **Gap the A9 tests miss (the audit's subject):** the interaction between pause and the FSM's
   states may not be covered well enough.
10. **Where existing tests' runs will be saved once persistence exists:** Godot's
    `user://test_runs/` folder.
11. **What a fresh-clone import creates, and what `--export-release` / `--export-pack` do without
    templates:** "both results need to be verified."
12. **Predicted failure cases and their checks:** "launch and check."

## Proposals — Claude Code (for Zhaohui's approval; nothing built yet)

### The element in the finished game

The FSM keeps its A9 rules and numbers. What finishing it means in the full game: it now runs
beside the menu, the pause menu, saved settings and a difficulty choice, from the title through
repeated rounds and rematches. Scenes: `main.tscn` (all rounds) and, through the menu, whatever
form decision 6 takes. A10's minimum for this option — three behaviours with explicit transitions,
hysteresis where a boundary could flicker, a read-only state property — is met by the first two
already (five states; 30 / 90 px buffer). For the third, see A4.

### Test contract

Tests read only: `CpuFsm`'s public state (through the read-only property of A4), its `reason`
and per-decision `history`; `Fighter.state`, `position`, `health`; `main.phase`, `main.paused`;
the menu's focused control and visibility; the save file's bytes on disk and the bus mute flags.
Tests never read `_`-prefixed fields, never call `_decide()` directly (A9 rule N11), and move
fighters only through input events or a scripted controller printed as a fixture.

### Save rules (decision 4, made concrete)

- **Path:** `user://settings.json`, injectable: the game sets it at start; a test-mode session saves
  nothing unless a test sets a path.
- **Format:** JSON object `{"version": 1, "music_muted": bool, "effects_muted": bool}`.
- **Read order:** `version` first. Missing → defaults (both unmuted), no warning. Unreadable, not
  JSON, `version` missing or not an integer, or a field missing or of the wrong type → warn, use
  defaults for the session, **do not overwrite** the file until the player changes a setting.
  `version` > 1 → warn, use defaults, **never write** to that file in this session. The whole file
  is validated before any bus mute changes.
- **Write:** on each M / N toggle: write `settings.json.tmp`, then rename it over `settings.json`.
  Any failure (unwritable folder, rename refused) → warn, the game keeps playing with the toggle
  applied.
- **Tests and the real save folder.** On Windows, `user://` for this project is under `%APPDATA%`;
  the backstop is to run save-touching tests with `APPDATA` pointed at a scratch folder. Verified on
  this machine before it is relied on, and recorded in TEST-REPORT.md.
- **[OPEN]** Does the difficulty choice (decision 7) persist too? Decision 3 names only the mute flags.

### Export target and renderer

Web, Compatibility, GDScript only (no C#). Renderer unchanged, so no earlier suite needs a re-run
for a switch; every suite is still re-run on the final build. One preset named `Web`, excluding
`tests/*`, `previews/*` and the generator scripts; `.godot/export_credentials.cfg` never committed.
Expected claim (decision 2): source-ready, not export-ready, with `--export-pack` inspected and
`--export-release`'s missing-template error kept as evidence.

### Build order (one agent run each, each ending with HANDOFF.md)

1. Commit generated `.uid` files; `CLAUDE.md` points at HANDOFF.md; baseline: every suite re-run.
2. FSM in the finished game: read-only state property (A4), the pause audit (prediction 9).
3. Difficulty (decision 7), once its numbers are given (A5).
4. Persistence (mute flags), with its five file-case tests and the real-folder check.
5. Menu: start and pause, keyboard only, focus on start, accessible names (A6).
6. 3D props in the game (A7).
7. Export preset, pack listing, release attempt.
8. Clean clone of the candidate commit; TEST-REPORT.md, PERFORMANCE.md, GDD labels, README.

## Review notes — Claude Code

Consistency notes on Zhaohui's sections; nothing in them was changed.

- **A1 — Ledger vs claimed state [OPEN].** Item 1 (a Web export playing a full match in Edge) and
  item 5 (a test report naming the browser) are predicted **delivered**, but decision 2 claims
  "not export-ready" without templates. A Web build cannot be played in Edge without
  `--export-release`, which needs templates. Either download the templates (and claim export-ready
  if the build plays), or mark items 1 and 5 **changed** (source-ready Web project + inspected pack)
  with a FRICTIONAL entry.
- **A2 — Prediction 11 is not yet a prediction [OPEN].** The handout asks what each of the two
  export commands will do without templates, and which files a fresh-clone import will create. The
  answer as given says both need verifying. A prediction may be wrong; it has to be stated first.
- **A3 — Prediction 12 [OPEN].** The handout asks for at least three predicted failure cases and
  how each is checked. The answer as given names one method and no case.
- **A4 — Read-only state property.** `state` is a writable `var`, and `test_ai_fsm.gd:220` writes
  99 to it to test the illegal-state rule (A9 answer 10). Proposed: add a read-only property beside
  it (for example `current_state`, a getter returning `state`) that A10 tests read; `state` and the
  A9 test stay as they are (A9 tests and counts unchanged). **[OPEN]** confirm.
- **A5 — Difficulty needs numbers [OPEN].** "Adjustable difficulty" needs: how many levels and their
  names; which values change per level (for example block chance, kick chance, kick cooldown,
  decision period) and to what; which level is the default (the A9 values?); how the player picks
  it (the start menu?). These are design values and Zhaohui's, as in A9.
- **A6 — Menu [OPEN].** The handout requires start, play, **pause** and **quit** by keyboard alone.
  Decision 5 names Start. Proposed: start menu Start / Difficulty / Quit; pause menu (Esc)
  Resume / Quit to title. On Web, `get_tree().quit()` does not close the tab: should Quit be hidden
  in the Web build, or return to the title?
- **A7 — How the 3D props join the game [OPEN].** Options: (a) a menu entry that opens the prop
  room and returns with Esc; (b) the prop room rendered through a `SubViewport` as part of the
  fight stage's backdrop; (c) another way. (a) keeps the A4 interaction as it was tested; (b) puts
  the props in every fight but changes how they are drawn. The granite shader stays untouched
  either way.
- **A8 — Prediction 10.** Recorded as given; checked in run 4, when persistence exists.
- **A9 — Prediction 9.** The audit will pause and unpause at each FSM state and at a decision tick,
  and compare the state sequence with an unpaused run (it should be identical in fight ticks).

## Revision 2 · 2026-12-17 · Open items A1, A3–A7 answered — Zhaohui

Zhaohui's answers in chat (translated; original as R2-original below).

- **A1:** templates are not downloaded; ledger items 1 (Web export playable in Edge) and 5 (test
  report naming the browser) become **changed**. Predicted ledger now: items 1, 3, 5 changed;
  items 2, 4 delivered.
- **A3 — predicted failure cases and their checks:**
  1. corrupt save file → check that the game recovers and continues;
  2. newer-version save file → check that it refuses to overwrite it;
  3. unwritable save folder → check that the player is told (warned).
- **A4:** agreed: a read-only `current_state` beside `state`; the A9 test and `state` unchanged.
- **A5 — difficulty, three levels** (Claude Code's reading of the table, rows = parameters,
  columns = easy / normal / hard; to be confirmed, A10):

  | Parameter       | Easy      | Normal    | Hard     |
  | --------------- | --------- | --------- | -------- |
  | block chance    | 25 %      | 45 %      | 65 %     |
  | kick chance     | 35 %      | 55 %      | 75 %     |
  | kick cooldown   | 18 frames | 12 frames | 8 frames |
  | decision period | 14 frames | 10 frames | 7 frames |

- **A6:** agreed: start menu Start / Difficulty / Quit; pause menu (Esc) Resume / Quit to title.
  (Claude Code: the Web question — Quit hidden on Web or back to the title — is read as covered by
  "agreed" to the proposal only for the menus; it stays **[OPEN]**, A11.)
- **A7:** (a): a menu entry opens the prop room; Esc returns.
- **A2:** answered "写成预测" ("write it as a prediction"). Still **[OPEN]**: the predictions are
  Zhaohui's to write (handout, "Predictions, in writing"); Claude Code does not write them.

### Review notes on Revision 2 — Claude Code

- **A10 — Difficulty: reading and gaps [OPEN].** (1) Confirm the table's reading above.
  (2) Which level is the default? (3) **Normal is not the A9 FSM:** A9 uses block 0.55, kick 0.5,
  cooldown 40, decision 10. Only the decision period matches. If normal is the default, the game's
  CPU changes and `test_pins_a9.gd` (which pins the game's CPU) fails; under A9's option B the
  pins are re-pinned in their own commit, with this as the reason. Is normal meant to differ
  from A9? (4) Below 25 % HP, A9 raises the block chance to 0.75 and lowers the kick chance to
  0.3. What happens per level at low health: keep 0.75 / 0.3 for all, or a per-level value?
  (5) A cooldown of 12 or 8 frames is shorter than the kick itself (28 frames, frame 0–27); the
  cooldown then expires during the kick. Allowed; noted, not changed. (6) Does the level persist
  (A-proposal "Save rules", still open)? The `teach/` projects keep the A9 values either way.
- **A11 — Quit on Web [OPEN].** `get_tree().quit()` does nothing in a browser tab: hide Quit in the
  Web build, or make it return to the title?

### R2-original — Zhaohui, as given (2026-12-17)

A1:不下载模板，把两项改成 Changed。
A2:写成预测
A3:存档损坏，验证能否回复并继续；新版本存档验证是否拒绝覆盖；存档目录不可写验证是否提示用户
A4:agree
A5: 3个级别 easy normal hard  block chance, kick chance, cooldown, decision period  25%	45%	65%
35%	55%	75%  18 frames	12 frames	8 frames   14 frames	10 frames	7 frames
A6:AGREE
A7:a

## Revision 3 · 2026-12-17 · A2, A10, A11 answered — Zhaohui

Zhaohui's answers in chat (translated; original as R3-original below).

- **A2 — predictions (prediction 11, now stated):**
  1. A fresh-clone import creates `.godot/`: import cache and editor cache.
  2. `--export-pack` without templates: **succeeds**, producing a PCK resource pack.
  3. `--export-release` without templates: **fails**, missing export templates.
- **A10 — difficulty:** (1) the table's reading in Revision 2 is confirmed. (2) Default: **normal**.
  (3) "保留" ("keep"), on whether normal is meant to differ from A9: read by Claude Code as
  *keep normal as in the table* (block 45 %, kick 55 %, cooldown 12, decision 10), so the game's
  CPU changes and the A9 pins of the game's CPU are re-pinned in their own commit
  (A12, to confirm). (4) Low health (below 25 % HP), per level: **block chance + 0.2, kick
  chance − 0.2** (easy 45 % / 15 %, normal 65 % / 35 %, hard 85 % / 55 %; Claude Code's arithmetic).
  (5) The level **is saved** with the mute flags.
- **A11 — Quit:** Web hides the Quit button; Windows keeps Quit. Both keep Quit to Title.

### Review notes on Revision 3 — Claude Code

- **A12 — "保留" [OPEN].** If it meant *keep the A9 values for normal* instead, normal becomes
  block 0.55, kick 0.5, cooldown 40, decision 10 (low health 0.75 / 0.3, as A9), the game's CPU
  does not change and the A9 pins stay. Revision 3 follows the other reading until Zhaohui says.
- **A12 — answered (Zhaohui, in chat, 2026-12-17, as given: "Yes, commit", to "Commit the A10
  brief, reading '保留' as keeping your table's normal?"):** normal is the table's normal
  (45 % / 55 % / 12 / 10). The game's CPU changes; the A9 pins are re-pinned in their own commit.
- **A13 — Save format, updated.** With the level saved: `{"version": 1, "music_muted": bool,
  "effects_muted": bool, "difficulty": "easy" | "normal" | "hard"}`; an unknown level string is a
  validation failure (whole file rejected, defaults used, file not overwritten until a setting
  changes).
- **A14 — Prediction 2.** The command in the handout writes `../build/pack/game.zip`; the prediction
  says a PCK. Recorded as given; checked in run 7.

### R3-original — Zhaohui, as given (2026-12-17)

A2: .godot/   导入缓存和编辑器缓存    succeed    PCK 资源包   fail   缺少 Export Templates
A10:  对，  normal   保留    三个难度分别调整   低于HP 25%  block + 0.2  kick - 0.2    是的
A11:Web 隐藏 Quit 按钮，Windows 保留 Quit。两个平台都保留 Quit to Title。

## Fact corrections · 2026-12-17 · during run 2 — Claude Code

- **F1 — The effects bus is `SFX`, not `Effects`.** "Project facts" says mute works on the `Music`
  and `Effects` buses; `main.gd:179` toggles `"SFX"`. The save field stays `effects_muted`
  (it means the `SFX` bus). Nothing else changes.
- **F2 — The teach copy is frozen at A9.** `teach/tools/make_starter.sh:19-20` refuses to build a
  starter unless `teach/solution/ai/cpu_fsm.gd` equals `godot/fighter/cpu_fsm.gd`. From run 2 on,
  the game's file gains `current_state` (A4) and, in run 3, the difficulty levels, so the two
  files differ by design: the `teach/` projects keep the A9 FSM, and their checks still pass. The
  guard now fails if `make_starter.sh` is run again. **[OPEN]** for Zhaohui: leave the guard and
  record it as a known limitation, or let an agent change the guard to compare against tag `a9`.

## Run 3 notes · 2026-12-17 — Claude Code

- **R3-1 — The A9 profile.** `CpuFsm.new(seed)` with no level keeps the A9 values (block 0.55 /
  0.75, kick 0.5 / 0.3, cooldown 40, decision 10); it is not a choosable level. The A9 tests and
  `teach/` test it; the game always passes `main.difficulty`. Zhaohui's low-health rule
  (+0.2 / -0.2, Revision 3) gives exactly A9's low values from A9's base values.
- **R3-2 — Two values confirmed with the run 3 plan** (Zhaohui, in chat, 2026-12-17, as given:
  "Approve", to a plan that asked to confirm both): the round-start IDLE lasts one decision period
  of the level (14 / 10 / 7); BLOCK is held 20 ticks at every level.
- **R3-3 — Observed, not changed.** With cooldowns of 18 / 12 / 8 ticks, shorter than the 28-tick
  kick, the shortest gap between KICK decisions in the test was 28 / 20 / 14 reads: P2 can decide
  KICK again while its own kick is still running, and that press does nothing.

## Run 6 notes · 2026-12-17

### The prop room's interaction — Zhaohui

Zhaohui's choice in chat, as given: "View + orbit camera", between "View + orbit camera" and
"Add a physics strike" (Claude Code's two options, below).

### Finding and options — Claude Code

- **R6-1 — No 3D interaction was specified in A4.** The handout asks the finished build for "a 3D
  interaction with the collision or physics behaviour specified in Assignment 4". `GDD.md`
  specifies collision only for the 2D fight ("Fair collision", `GDD.md:149`; "Custom kinematics,
  not the physics engine", `:289`) and lists the 3D props as "not yet in the 2D game" (`:75`).
  `prop_room.tscn` has no collision body. So A4's collision behaviour is the 2D hit-box system
  (in the game, tested since A2–A7), and the 3D layer is a room to look at.
- **R6-2 — Built (Zhaohui's choice):** a Prop Room button on the start menu opens the A3 room in
  a SubViewport with its own 3D world (phase `props`, fight not stepped); A/D or Left/Right orbits
  the camera at 60 degrees per second around the props at the room's own distance and height;
  Esc frees the room and returns to the title. `prop_room.tscn`, the granite shader and materials
  are unchanged. The README and GDD say the 3D layer is view-only and why (R6-1).

---

## Appendix — Zhaohui's answers, original, as given (2026-12-17)

1. WEB
2. Source-ready, not export-ready
3. Music mute / Effects mute
4. 接受 handout 规则
5. Start
6. 整合再一起
7. deliver it
8. CPU/GPU benchmarks: Desktop vs Web changed 其他delivered
9. 可能没有充分覆盖暂停和 FSM 状态之间的交互
10. Godot 的 user://test_runs/ 目录
11. 两个结果都需要验证
12. 启动并检查

## Revision 4 · 2026-12-17 · F2, the licence and the pitch ledger — Zhaohui

Zhaohui's answers in chat, as given: "保留  确认  确认". They answer, in order, three questions
Claude Code asked:

- **F2: "保留" (keep).** The `teach/tools/make_starter.sh` same-file guard is left as it is. It
  fails by design because the game's FSM has moved past A9, and it is recorded as a known
  limitation. `teach/` stays at A9 and its checks still pass. No file changes.
- **Licence: "确认" (confirm).** MIT for the repository's own code, scenes and notebooks
  (`LICENSE`, copyright Zhaohui Li), as Claude Code proposed.
- **Pitch ledger: "确认" (confirm).** The results in README ("Pitch ledger") stand: items 2 and 4
  delivered; items 1, 3 and 5 changed.
