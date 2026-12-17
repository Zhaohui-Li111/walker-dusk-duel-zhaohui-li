# CLAUDE.md — walker-dusk-duel

## Project context

- **Engine:** Godot 4.7.2 stable (`README.md:10`), feature "4.7" (`godot/project.godot:15`), project
  in `godot/`. **Renderer:** GL Compatibility, desktop and mobile (`godot/project.godot:35-36`).
- **Main scene:** `res://game/main.tscn` (`godot/project.godot:14`). Viewport 640 × 360, window
  1280 × 720, `canvas_items` stretch (`:23-27`); physics 60 ticks/s (`:31`).
- **State machine:** `godot/fighter/fighter.gd`, shared by both fighters: `state` and `frame`
  (ticks in the state, `:48-49`), reset by `_set_state()` (`:231-236`). `main.gd` steps both
  fighters on the physics tick (`godot/game/main.gd:51-52`, `:64-65`) and checks hits after
  (`:67-68`); `paused` and `hitstop` skip that step (`:56-62`). P1 Akaken is the player
  (`PlayerController`), P2 Aotake the CPU (`main.gd:36-37`).
- **The CPU (A9's FSM, A10's subject):** `CpuFsm` (`godot/fighter/cpu_fsm.gd`), a `RefCounted`
  whose `read(f)` returns an `Intent` (`godot/fighter/intent.gd`) every physics tick and decides
  every 10 ticks; P2's controller at `main.gd:37` and per round at `main.gd:94` (seed
  `7270 + round_number`); F2 debug view `godot/game/ai_debug.gd`. The old `CpuController`
  (`cpu_controller.gd`) stays beside it, unchanged, with the tests that name it (A9 option B,
  `a9:CHANGE-BRIEF.md`, Revision 2 answer 8). A10 adds difficulty levels and a read-only
  `current_state` (brief Revisions 2-3).
- **A10 runs and handoff.** Every run starts by reading `HANDOFF.md` and rerunning every test it
  lists through `scripts/run-test.sh`; if any fails other than a known limitation listed there,
  stop and report. Every run ends by updating `HANDOFF.md`. Build order: brief "Build order".
- **A9 references** cite the A9 brief at tag `a9` (`git show a9:CHANGE-BRIEF.md`).
- **A7 references** below cite the A7 brief at tag `a7` (`git show a7:CHANGE-BRIEF.md`).
- **Kick, from the code** (`a7:CHANGE-BRIEF.md:28-36`): frame 0–7 startup, 8–12 active
  (`check_hit()`, `fighter.gd:164-165`), 13–27 recovery, `idle` on frame 28 (`:106-108`).
- **Clip 1, lantern flame (cycle):** route Sprite2D + AnimationPlayer frame track
  (`a7:CHANGE-BRIEF.md:59`). One scene, `godot/animations/lantern_flame.tscn`: `Sprite2D`,
  `AnimationPlayer` with `flicker`, root script that only `play()`s and `seek()`s a per-instance
  start offset; `LanternLeft`/`LanternRight` in `main.tscn` after `Embers` (`godot/game/main.tscn:24-29`).
  Sheet `godot/art/sheets/lantern_flame.png`, 12 × 16 cells, 4 × 2 (`a7:CHANGE-BRIEF.md:90-99`).
- **Clip 2, kick arc (committing):** route cutout rig keyed as resource text (`a7:CHANGE-BRIEF.md:59`):
  `Node2D` pivot, `Polygon2D` segments, `AnimationPlayer`, rig controller, all in
  `godot/fighter/fighter.tscn` (`a7:CHANGE-BRIEF.md:60`), so on P1 and P2 (`main.tscn:23`, `:28`).
- **Scenes:** `main.tscn` (`Stage`, `Embers`, `P1`, `P2`, `Effects`, A6 hit sparks, `HUD`, audio,
  `:15-65`); `fighter.tscn` = `Fighter` → `Sprite2D` → `HurtFlash` (`fighter.tscn:6-13`).
- **Tests** — repo root, only `scripts/run-test.sh <file in <project>/tests/> <fps|realtime> [timeout]`
  (A9 wrapper, `scripts/run-test.sh:2`). The project is `GODOT_PROJECT` (default `godot`, `:11`),
  so one script runs the game, `teach/starter` and `teach/solution`. `GODOT` names the console
  build if `godot` is not on PATH (`:6-8`, `:10`). Always `--headless`; a number adds
  `--fixed-fps N`, `realtime` adds none (`:13-17`). Log: `logs/<project basename>_<test>_<tag>.log`,
  e.g. `logs/godot_test_runner_60fps.log` (`:18`); logs named without the project prefix are from
  the A7 and earlier wrapper. Timeout 120 s default (`:19`, exit 124). Exit 1 on `SHADER ERROR`,
  `SCRIPT ERROR` or `Failed loading resource` in the log (`:21`).

  **The game** (`godot/tests/`). The current list, with A10's real counts, is in `HANDOFF.md`.
  A9 baseline, revision `b728396`, 2026-12-12, all exit 0:

  ```bash
  scripts/run-test.sh test_runner.gd 60            # 94 / 0 (logs/godot_test_runner_60fps.log:24)
  scripts/run-test.sh check_props3d.gd 60          # 49 / 0 (logs/godot_check_props3d_60fps.log:22)
  scripts/run-test.sh test_hurt_flash.gd 30        # 69 / 0 at 30, 60, 144 (logs/godot_test_hurt_flash_*fps.log:172)
  scripts/run-test.sh test_materials.gd 60         # 96 / 0 (logs/godot_test_materials_60fps.log:125)
  scripts/run-test.sh test_hit_spark_config.gd 60  # 69 / 0 (logs/godot_test_hit_spark_config_60fps.log:77)
  scripts/run-test.sh test_hit_spark_state.gd 60   # 57 / 0 (logs/godot_test_hit_spark_state_60fps.log:112)
  scripts/run-test.sh test_embers_config.gd 60     # 85 / 0 (logs/godot_test_embers_config_60fps.log:93)
  scripts/run-test.sh test_embers_state.gd 60      # 38 / 0 (logs/godot_test_embers_state_60fps.log:75)
  scripts/run-test.sh test_pins_a7.gd 60           # 19 / 0 (logs/godot_test_pins_a7_60fps.log:44)
  scripts/run-test.sh test_lantern_readback.gd 60  # 47 / 0 (logs/godot_test_lantern_readback_60fps.log:51)
  scripts/run-test.sh test_kick_readback.gd 60     # 52 / 0 (logs/godot_test_kick_readback_60fps.log:56)
  scripts/run-test.sh test_anim_states.gd 60       # 58 / 0 (logs/godot_test_anim_states_60fps.log:86)
  scripts/run-test.sh test_kick_edges.gd 60        # 38 / 0 (logs/godot_test_kick_edges_60fps.log:54)
  scripts/run-test.sh <new_test>.gd realtime 180   # real frame clock, still headless
  ```

  **The teaching projects** (`teach/solution/tests/`, `teach/starter/tests/`): `ex1_state_structure.gd`,
  `ex2_transitions.gd`, `ex3_actions.gd` in both. On the solution every check exits 0; on the starter every check
  exits 1 on an assertion (a FAIL line), never on `SCRIPT ERROR`:

  ```bash
  GODOT_PROJECT=teach/solution scripts/run-test.sh <check>.gd 60   # → logs/solution_<check>_60fps.log
  GODOT_PROJECT=teach/starter scripts/run-test.sh <check>.gd 60    # → logs/starter_<check>_60fps.log
  ```

  `test_runner.gd` turns physics off and calls `main.step()` itself (`godot/tests/test_runner.gd:48`);
  `test_hurt_flash.gd` keeps `_physics_process` on and presses keys with
  `Input.parse_input_event` (`godot/tests/test_hurt_flash.gd:5-6`, `:548`): the model for pins,
  state and edge tests. Run `godot --headless --path godot --import` once after cloning
  (`README.md:105-108`), and the same with `--path teach/starter` and `--path teach/solution`.

## Headless facts (this machine: Windows 11, Godot 4.7.2, Git Bash)

- A headless run advances clips and reads their structure. It draws nothing, so whether the
  motion reads is not observable here.
- Key times are 32-bit floats; compare them with a tolerance (13/60 reads back as 0.2166666687
  after a `.tres` round trip, probe 2026-11-22).
- `value_track_get_update_mode` applies only to value tracks (on a 3D position track it prints
  `ERROR: Condition "t->type != TYPE_VALUE"` and returns `UPDATE_CONTINUOUS`, same probe).
- Frame strips come from a windowed Movie Maker run, which Zhaohui starts.
- Two clocks, measured: kick clip time = `Fighter.frame / 60` on every tick, gap 0 s (`logs/test_anim_states_60fps.log:58`).
- `--fixed-fps N` fixes the frame delta; physics still runs 60 ticks per game second.
- A track path resolves from the player's `root_node` (default `..`); a wrong path is silently
  inert (the 2026-11-22 probe's own `..:rotation` track moved nothing).

## Current change

@CHANGE-BRIEF.md

## Ownership

- Every file in `godot/shaders/` is hand-written by Zhaohui. An agent never creates, edits,
  reformats or "fixes" these files. If a shader looks wrong, report it and stop.
- Clips live as resources in `godot/animations/` or in the scene that owns them (`.tscn`/`.tres`),
  and are never built in code at runtime. Scripts only play, stop and `seek()` clips.
- **The tutorial's prose and the learning objectives are Zhaohui's.** Agents do not edit
  `teach/TUTORIAL.md`'s explanations or the learning objectives (`a9:CHANGE-BRIEF.md`, "Learning objectives — Zhaohui"), not even
  to fix them: report a problem and stop. The same holds for the brief's other "— Zhaohui"
  sections (A9: technique, learner, rules, scenarios, exercise plan, predictions, short answers,
  revisions; A10: decisions, predictions and every Zhaohui revision) and for Zhaohui's verdicts. If Zhaohui adopts an edit Claude suggested for the
  tutorial, it is recorded in `SOURCES.md`.
- The brief marks each section's author in its heading ("— Zhaohui" / "— Claude Code",
  `CHANGE-BRIEF.md`, header). It is only appended to, with dated revisions.
- Each A9 rule's numbers (30 / 90 / 150 px since brief Revision 8, was 60 / 150, then
  50 / 70 / 150; 0.55 / 0.75 block, 0.5 / 0.3 kick, 40-tick cooldown, 10-tick decision, 20-tick
  block) are Zhaohui's initial design values: never tuned to make a test pass
  (`a9:CHANGE-BRIEF.md`, Revision 2, implementation note). The same holds for A10's difficulty
  table and low-health offsets (brief Revisions 2-3).

## One authority

Exactly one node writes to each animated node. Never add a second writer to a node that already
has one; if a change needs one, stop and say so.

| Animated node | Its one writer |
|---|---|
| A fighter's `Intent` (what its controller wants this tick) | that fighter's one `controller` (`PlayerController`, `CpuController`, the A9 FSM, or a test's scripted controller); the AI reads `Fighter` state and returns an `Intent`, and writes nothing else |
| Lantern `Sprite2D.frame` (each instance) | that lantern's `AnimationPlayer` (`a7:CHANGE-BRIEF.md:61`) |
| Arc `Pivot` and its `Polygon2D` segments (each fighter) | that fighter's rig `AnimationPlayer`, positioned by the rig controller's `seek()` (`a7:CHANGE-BRIEF.md:61`, `:162`) |
| `KickRig` `position` and `scale` (hip pivot, size, facing) | `KickRig`'s own script, `godot/fighter/kick_rig.gd` (`_fit()`, `_physics_process`); no clip keys it |
| Fighter `Sprite2D` (`texture`, `flip_h`, `offset`) | `fighter.gd` `_update_sprite()` (`fighter.gd:286-291`); no clip keys it |
| Fighter `Sprite2D.material` / `hurt_amount` | `HurtFlash` (`godot/fighter/hurt_flash.gd:21`, `:28`) |

## Godot 4 names

- Use Godot 4.7.2 names only: `AnimationPlayer`, `Animation`, `Sprite2D`, `Node2D`, `Polygon2D`,
  `Animation.loop_mode` (`LOOP_NONE`, `LOOP_LINEAR`), `Animation.step`, `Animation.length`,
  `AnimationPlayer.speed_scale`, `current_animation`, `callback_mode_process`
  (`ANIMATION_CALLBACK_MODE_PROCESS_IDLE` / `_PHYSICS` / `_MANUAL`), `Animation.UPDATE_DISCRETE`.
  Never Godot 3 names: a boolean `loop` (absent, `a7:CHANGE-BRIEF.md:47-48`), `playback_speed`
  (absent), `AnimatedSprite`, `frames` or a settable `playing`.
- Confirmed by the 2026-11-22 probes (`a7:CHANGE-BRIEF.md:44-48`; review probe): `Animation` has
  `loop_mode`, `step`, `length`, `value_track_get_update_mode`; `AnimationPlayer` has
  `speed_scale`, `current_animation`, `callback_mode_process`; `ANIMATION_CALLBACK_MODE_PROCESS_MANUAL`
  = 2, and on it `seek(t, true)` applies keys within the call and the player never advances itself.
  For any other property, check `ClassDB.class_get_property_list` first; if missing, say so.

## Out of scope

- Fight logic: collision, movement, input, the state machine and its timings in `fighter.gd` and
  `main.gd`. Presentation code reads `state`, `frame`, `paused`, `hitstop` and signals; it never
  writes game state.
- A5 and A6 work: `godot/shaders/`, `hurt_flash.gd`, the granite and hint materials, the prop room,
  `godot/effects/` and the A6 previews. Also `effects.gd`, `audio_director.gd`, the HUD,
  `stage.gd`, `art/env/bg.png`, sprite images, `data/poses.json`.
- The sheet as committed (`godot/art/sheets/lantern_flame.png`) and its generator.
- Existing tests and their counts (new checks go in new files); project settings and renderer.
- A7 work: the lantern and kick-arc clips, `kick_rig.gd`, `lantern_flame.tscn`.
- A9: the old `CpuController` and the tests that name it (option B).
- A10 may change, each only in its own run (brief "Build order"): `cpu_fsm.gd` (difficulty,
  `current_state`), `main.gd` (menu, pause menu, settings, prop-room entry), the HUD's title and
  pause text, new save code, `godot/export_presets.cfg`, and `test_pins_a9.gd` re-pinned in its own
  commit (brief A12). Each such change is named in the run's plan before any edit.
- `teach/starter/` never receives solution code to make a check pass; a check that passes on the
  starter is a broken check.

## Unconfirmed

- `blender/prop_taiko.blend` has an uncommitted change from before A5; never commit it with A9 or A10.
- There is no `AGENTS.md` at the repository root (checked 2026-12-12), so none is imported.
