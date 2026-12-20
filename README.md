# walker-dusk-duel

A one-on-one cartoon martial-arts duel at dusk, built as the **asset slice** for CSYE 7270
Assignment 2 (Generate Art, Sound, and Music for Your Game). You play **Akaken** (red gi, topknot,
big wrapped fists) against the CPU-controlled **Aotake** (teal robe, straw hat, long legs) in a stone
temple courtyard.

- **Started from:** an empty Godot 4.7 project. Project settings (640×360 viewport shown at 2×) match
  my earlier `walker-jumpman` checkout; no code was copied from it. See [SOURCES.md](SOURCES.md).
- **Engine:** Godot 4.7.2 stable (GL Compatibility renderer), tested on Windows 11.
- **Assignment 3 tools:** Blender 5.2.2 LTS · mcp-for-blender 2.1.9 (Blender add-on 1.8) · see
  [Assignment 3](#assignment-3-three-3d-props) below.
- **Design:** [CONCEPT.md](CONCEPT.md) · [STORYBOARD.md](STORYBOARD.md) ·
  [CHARACTER-SHEET.md](CHARACTER-SHEET.md) · [CHANGE-BRIEF.md](CHANGE-BRIEF.md)
- **Process:** [FRICTIONAL.md](FRICTIONAL.md) · [ASSET-LOG.md](ASSET-LOG.md) (one row per generation) ·
  [TEST-REPORT.md](TEST-REPORT.md)

## Run it

1. Install Godot **4.7.2 stable** (the version every check was run on).
2. After cloning, import once (creates the ignored `godot/.godot/` cache):

```bash
godot --headless --path godot --import
```

3. Open `godot/project.godot` in the editor and press F5, or from a terminal:

```bash
godot --path godot
```

Automated checks run headless through `scripts/run-test.sh` from the repository root (set `GODOT`
to the console build if `godot` is not on PATH). The full list, with time modes and expected
counts, is in [Assignment 10](#assignment-10-final-project-from-brief-to-export) below. The first
check:

```bash
./scripts/run-test.sh test_runner.gd 60
```

## Controls

| Action | Keyboard | Gamepad |
|---|---|---|
| Move | A / D or ← / → | D-pad / left stick |
| Jump / crouch | W / S or ↑ / ↓ | D-pad / left stick |
| Punch / kick / block | J / K / L | X / A / RB |
| Menus: move the focus / press the focused button | ↑ / ↓, Enter or Space | — |
| Start menu: Start · Difficulty (easy → normal → hard, saved) · Prop Room · Quit (A10) | Enter on the focused button | — |
| Rematch on the result screen | Enter or Space | — |
| Pause menu: Resume · Quit to Title · Quit (A10) | Esc or P | Start |
| Result screen: quit (Windows) / back to the title (Web) | Esc | — |
| Prop room: orbit the camera / back to the title (A10) | A / D or ← / →, Esc | — |
| **Mute music / mute effects** (saved across restarts, A10) | **M / N** | — |
| Show collision boxes | F1 | — |
| AI debug view: P2's FSM state, rule, next decision, cooldown, 30 / 90 / 150 px lines (A9) | F2 | — |
| Toggle vsync (A6, for the GPU price) | F9 | — |

On many laptops the top row sends media keys by default: press **Fn+F1**, **Fn+F2** or
**Fn+F9**. (F2 alone did nothing on the laptop used for A9; Fn+F2 worked.)

## What the slice demonstrates

- One static image per state (idle, walk, crouch, rise, fall, punch, kick, block, hurt, K.O., win),
  swapped by the fighter state machine, facing the opponent, aligned to the planned hurt/hit boxes.
- A generated temple-courtyard background.
- Four event sounds — whiff, hit, block, K.O. — each played exactly once per event by an
  `AudioDirector` that only listens to game signals, and a music loop that starts on the title,
  ducks on pause, stops at K.O. and restarts on rematch.
- A full round: title → round call → fight → K.O. → winner pose → rematch.

## Generated assets and tools

Art: SDXL base 1.0 + xinsir OpenPose ControlNet + IP-Adapter, img2img from colour-block mannequins,
run on free Google Colab (`notebooks/generate_images.ipynb`). Audio: Stable Audio Open 1.0 and
MusicGen medium (`notebooks/generate_audio.ipynb`). Models, versions and licences: [SOURCES.md](SOURCES.md).
Code, prompts, pose skeletons and colour blocks were written by Claude Code; see SOURCES.md for the
split between Claude, the models and me.

## Known limitations

- Aotake has 5 poses, so its walk / jump / win reuse other images (see CHARACTER-SHEET appendix).
- The accepted Akaken reference has a blank face (no eyes); it barely reads at 112 px.
- The CPU opponent is simple and was tuned by automated tests, not yet by playtesting.
- Akaken's top is drawn lighter than the sheet's orange; the RISE image has lost the belt and the
  FALL belt is green.
- All audio picks were made by measurement (Claude cannot listen) and still need a human ear; see
  TEST-REPORT.
- Music is MusicGen (CC-BY-NC 4.0) and SFX are Stable Audio Open (Stability AI Community License):
  fine for coursework, not for commercial release.

## Assignment 3: three 3D props

Three low-poly props built in **Blender 5.2.2** through the **Blender MCP** (Claude Code drove
Blender with Python; no asset libraries or 3D generators were used), exported to glTF and set up
in a small separate Godot 3D scene. The 2D game does not use them yet.

| Prop | Size W × D × H (m) | Triangles (budget) |
|---|---|---|
| Stone lantern (`PROP-LANTERN`) | 0.60 × 0.60 × 1.40 | 100 (150) |
| Makiwara striking post (`PROP-MAKIWARA`) | 0.30 × 0.30 × 1.50 | 92 (120) |
| Taiko drum on a stand (`PROP-TAIKO`) | 0.70 × 0.55 × 0.95 | 168 (200) |

- **Spec and results:** [CHANGE-BRIEF.md](CHANGE-BRIEF.md), Assignment 3 (spec, predicted failure
  cases, build result). **Process log:** [FRICTIONAL.md](FRICTIONAL.md), Assignment 3.
  **Results:** [TEST-REPORT.md](TEST-REPORT.md), Assignment 3. **Interface notes:**
  [BLENDER-NOTES.md](BLENDER-NOTES.md).
- **Code Claude ran in Blender:** `tools/blender/build_<asset>.py` (verbatim), plus
  `export_glb.py`, `check_blend.py`, and `reproduce.py` (re-runs the builds into a scratch folder).
- **Files:** `blender/*.blend` (sources) → `godot/props3d/models/*.glb` →
  `godot/props3d/prop_room.tscn` (floor, one light, a camera and a 1.70 m reference box).
  Renders: [evidence/props3d/](evidence/props3d/).
- **Open the scene:** open `godot/project.godot` in the Godot editor and double-click
  `props3d/prop_room.tscn` in the FileSystem dock, or:

```bash
godot --editor --path godot res://props3d/prop_room.tscn
```

- **Check against the brief** (size ±0.02 m, transforms applied, tallest axis, gap to the floor,
  triangle budget, colours; 49 checks). Run `--import` once after cloning:

```bash
godot --headless --path godot --import
```

```bash
timeout 120 godot --headless --path godot --script res://tests/check_props3d.gd --fixed-fps 60
```

- **A3 film: "Dusk Duel, Measured".** A Brutalist explainer made with the `godot-gamedev` skill in
  walker mode. It is 5:22 long, 3840 × 2160, 30 fps.
  - **Link:** https://drive.google.com/file/d/1D2tbScAO8qrlzJBOb68VAFXHdIzu7u_f/view?usp=sharing
  - **File name:** `claude-liam-walker-dusk-duel-zhaohui-li-a3-gamedev.mp4`
  - **SHA-256:** `9331a6244a9c8e33ef414912a8e3d0a02cff78ce59994771401339ab61c771d2`. The copy on Drive was downloaded
    without signing in and gives the same hash (2026-10-16).
  - **Game source shown:** `godot/` at `1e88b83`.
  - **Film source and evidence:**
    [youtube/claude-liam-walker-dusk-duel-zhaohui-li-a3-gamedev/](youtube/claude-liam-walker-dusk-duel-zhaohui-li-a3-gamedev/).
    Start with BUILD-LOG.md, FACTCHECK.md and SOURCES.md.
- **A3 known limitations:** the checks prove numbers, not looks; the look check is the human
  one in TEST-REPORT. The makiwara rope bands are chamfered rings rather than the round cylinders
  the brief first said. The taiko stand is shallow (0.12 m) and looks tippy from the side. The
  prop room is not connected to the 2D game.

- Opening the project in the Godot editor re-saves `godot/project.godot` and drops the
  `[physics]` lines (60 is the default value). Run `git status` after an editor session.

## Assignment 5: shaders and materials

Two hand-written shaders and the materials that use them, plus a hint experiment. **Every
`.gdshader` file in `godot/shaders/` was typed by Zhaohui**; no agent session changed that
folder (`git log -- godot/shaders/` shows only Zhaohui's commits).

- **Shader from code — the hurt flash.** `godot/shaders/hurt_flash.gdshader` (canvas_item) tints a
  fighter's sprite red while that fighter is in `"hurt"`: `COLOR.rgb = mix(COLOR.rgb,
  flash_color.rgb, hurt_amount);`. The driver `godot/fighter/hurt_flash.gd` gives each fighter
  its own material and sets `hurt_amount = stun / HITSTUN` every physics tick, so the flash
  follows game time (0.367 s) at any frame rate.
- **Textured shader — granite.** `godot/shaders/granite.gdshader` (spatial) samples a colour texture
  with `source_color`, and a roughness map and an OpenGL normal map as data, with four uniforms in
  the groups `surface` and `detail`. Two materials use it in `godot/props3d/prop_room.tscn`: the
  floor (`granite_floor.tres`) and a new stone plinth (`granite_plinth.tres`). The A3 props have no
  UVs, which is why the floor and the plinth carry it.
- **Hint experiment.** `godot/hint_experiment/hint_experiment.tscn`: one 3 × 1 grey PNG (written by
  `write_hint_png.gd`) read by two samplers of `godot/shaders/hint_experiment.gdshader`, with and
  without `source_color`, on two unshaded quads.
- **Documents:** [CHANGE-BRIEF.md](CHANGE-BRIEF.md) (Assignment 5 and Revisions 2–8) ·
  [CLAUDE.md](CLAUDE.md) · [godot/MATERIALS.md](godot/MATERIALS.md) ·
  [TEST-REPORT.md](TEST-REPORT.md) (Assignment 5) · [FRICTIONAL.md](FRICTIONAL.md) ·
  texture credits in [godot/props3d/textures/ATTRIBUTION.md](godot/props3d/textures/ATTRIBUTION.md).
- **Controls added:** none. Play as before; the flash shows on whichever fighter is hit.

Run the A5 checks through the wrapper (set `GODOT` to the console build if `godot` is not on
PATH; run `--import` once after cloning):

```bash
./scripts/run-test.sh test_hurt_flash.gd 30
```

```bash
./scripts/run-test.sh test_hurt_flash.gd 60
```

```bash
./scripts/run-test.sh test_hurt_flash.gd 144
```

```bash
./scripts/run-test.sh test_materials.gd 60
```

```bash
./scripts/run-test.sh calibrate_normal_map.gd 60
```

Expected: 69 / 0 at each rate, 96 / 0, and exit 0. The earlier suites stay at 94 / 0
(`test_runner.gd`) and 49 / 0 (`check_props3d.gd`). In-engine captures need a window:

```bash
godot --path godot --script res://tests/capture_a5.gd
```

- **A5 known limitations:**
  - The headless tests prove that the shaders parse and are driven and wired as specified, not
    how anything looks; the look is the human checks in TEST-REPORT.
  - A second hit cannot land during hurt in real play, so the retrigger rule is checked only with
    labelled test setup (CHANGE-BRIEF Revisions 6–7).
  - `Engine.time_scale` does not slow the fight or the flash (Revision 7).
  - In the Compatibility renderer the hint experiment shows the same values on both quads; the
    Forward+ prediction does not apply (TEST-REPORT).
  - The BoxMesh UVs stretch the granite (2.25 : 1 on the floor), so it reads as planks
    (MATERIALS.md findings 1–3).
- **A5 film: "Dusk Duel, Shaded".** A Brutalist explainer made with the `godot-gamedev` skill in walker
  mode. 5:35, 3840 × 2160, 30 fps.
  - **Link:** https://drive.google.com/file/d/1XPTY_w03okY8gLEg4A__CYZmh8PpySFP/view?usp=sharing
  - **File name:** `claude-liam-walker-dusk-duel-zhaohui-li-a5-gamedev.mp4`
  - **SHA-256:** `e04cbc986b195d4cb0f3a45b8427f1de4660bdb699ee7d2469c524e7519d3143`
  - **Game source shown:** `godot/` at `043df17`.
  - **Film source and evidence:** [youtube/claude-liam-walker-dusk-duel-zhaohui-li-a5-gamedev/](youtube/claude-liam-walker-dusk-duel-zhaohui-li-a5-gamedev/)
    (start with BUILD-LOG.md, FACTCHECK.md and SOURCES.md).

## Assignment 6: particle effects

Two particle effects on the 2D fight, both `CPUParticles2D` with every setting in a scene file in
`godot/effects/`, and the textures drawn once by `godot/effects/make_textures.gd`.

- **Effect A, hit spark** (`hit_spark.tscn`): a one-shot white-to-cyan burst at the contact point
  on every clean hit (`Fighter.attack_resolved`, result `"hit"`). Four pooled slots in
  `main.tscn`, started by `hit_spark_pool.gd`; retrigger rule **overlap** (a new hit takes a free
  slot, never restarts a live burst); frozen during the game's pause and hitstop.
- **Effect B, courtyard embers** (`embers.tscn`): ambience, a continuous field of faint amber
  embers behind the fighters while `main.phase == "fight"`, started and stopped by
  `embers_controller.gd`. Uses what Effect A doesn't: a rectangle emission shape and `preprocess`
  1.5 s, so the field is already there when the fight starts.
- **Tuning:** one revision per effect, each with a prediction, strips before and after, and
  Zhaohui's verdict ([TUNING.md](TUNING.md)); preview scenes in `godot/previews/`, strips in
  `captures/` (fixture captures).
- **Documents:** [CHANGE-BRIEF.md](CHANGE-BRIEF.md) (A6, Revisions 2–3) · [CLAUDE.md](CLAUDE.md) ·
  [TUNING.md](TUNING.md) · [TEST-REPORT.md](TEST-REPORT.md) (Assignment 6) ·
  [FRICTIONAL.md](FRICTIONAL.md) · prompts in `prompts/a6/`, agent transcripts in `sessions/a6/`.
- **Controls added:** F9 toggles vsync (for an uncapped FPS comparison only).

Run the A6 checks through the wrapper (`scripts/run-test.sh <test> <fps|realtime> [timeout]`;
set `GODOT` to the console build if `godot` is not on PATH; run `--import` once after cloning):

```bash
./scripts/run-test.sh test_hit_spark_config.gd 60
```

```bash
./scripts/run-test.sh test_hit_spark_state.gd 60
```

```bash
./scripts/run-test.sh test_embers_config.gd 60
```

```bash
./scripts/run-test.sh test_embers_state.gd 60
```

```bash
./scripts/run-test.sh cost_effects.gd 60 300
```

Expected: 69 / 0, 57 / 0, 85 / 0, 38 / 0, and 24 / 0. The earlier suites keep their counts
(94, 49, 69 at 30/60/144, 96, PASS). Strips need a window, for example:

```bash
godot --path godot res://previews/hit_spark_preview.tscn --write-movie "$PWD/captures/hit_spark/r1/frame.png" --fixed-fps 30 --quit-after 120
```

- **A6 known limitations:**
  - Headless runs see node state, never particles: the look is the strips and the human checks.
  - A hidden `CPUParticles2D` freezes its particles in Godot 4.7.2, so Effect B's rule 4 was
    revised to say so (CHANGE-BRIEF Revision 4); the evidence is indirect (node flags over time).
  - The all-four-busy fallback of Effect A's pool was never reached in a test.
  - Rule 6 (a round reset clears live bursts) is reachable only with labelled test setup.
  - The hit spark has no impact direction (`spread` 180°).

- **A6 film: "Dusk Duel, Sparked".** A Brutalist explainer made with the `godot-gamedev` skill in
  walker mode. 8:10.7, 3840 × 2160, 30 fps.
  - **Link:** https://drive.google.com/file/d/14RO54dogIjB1_7lQKjMlKed8cd_hiId3/view?usp=sharing
  - **File name:** `claude-liam-walker-dusk-duel-zhaohui-li-a6-gamedev.mp4`
  - **SHA-256:** `fda51db799b8005ed25ff272b2e2fb5139c9d88b8c83b389aef1bafd65cf5040`
  - **Game source shown:** `godot/` at `840bcfd`.
  - **Film source and evidence:** [youtube/claude-liam-walker-dusk-duel-zhaohui-li-a6-gamedev/](youtube/claude-liam-walker-dusk-duel-zhaohui-li-a6-gamedev/)
    (start with BUILD-LOG.md, FACTCHECK.md and SOURCES.md).

## Assignment 7: animation

Two clips, each with exactly one authority, as resources in `godot/animations/`:

- **Lantern flame (the cycle)**: route *Sprite2D + AnimationPlayer frame track*. A sprite sheet
  written by code (`godot/art/sheets/make_lantern_flame_sheet.gd` → `lantern_flame.png`, 12 × 16
  cells, 4 × 2, credits in `godot/art/sheets/ATTRIBUTION.md`). `lantern_flicker.tres` keys
  `Sprite2D:frame` 0–7 at 10 fps, `UPDATE_DISCRETE`, `LOOP_LINEAR`. Two instances on the background
  lanterns in `main.tscn` (`LanternLeft`, `LanternRight`, half a cycle apart). Each lantern's own
  `AnimationPlayer` is the only writer to its sprite's `frame`; it keeps burning through the pause.
- **Kick arc (the committing action)**: route *cutout rig keyed as resource text*. A `Polygon2D`
  swing arc in `fighter.tscn` (`KickRig` → `Pivot` → `Trail`, `Core`), keyed in `kick_arc.tres` at
  the phase table's boundaries: startup frames 0–7, active 8–12, recovery 13–27, at 60 fps (step
  1/60). Driven by the fighter's state machine through `godot/fighter/kick_rig.gd`, which reads
  `state` and `frame` and calls `seek(frame / 60, true)` on a `MANUAL` player every physics tick,
  so hitstop and pause freeze the arc and the clip never disagrees with the hit check. A hit during
  the kick returns the arc to rest at once. `fighter.gd` is unchanged.
- **Tuning:** one revision, r1 (the arc shows from the first startup frame), with a prediction,
  strips r0 and r1 and Zhaohui's verdict ([TUNING.md](TUNING.md)); preview
  `godot/previews/kick_arc_preview.tscn`, strips in `captures/kick_arc/` (fixture captures).
- **Documents:** [CHANGE-BRIEF.md](CHANGE-BRIEF.md) (A7, Revisions 2–5) · [CLAUDE.md](CLAUDE.md) ·
  [TUNING.md](TUNING.md) · [TEST-REPORT.md](TEST-REPORT.md) (Assignment 7) ·
  [FRICTIONAL.md](FRICTIONAL.md) · prompt in `prompts/a7/`, the two failed `claude -p` attempts in
  `sessions/a7/`.

Run the A7 checks through the wrapper (now also exit 1 on `Failed loading resource`; set `GODOT`
to the console build if `godot` is not on PATH; run `--import` once after cloning):

```bash
./scripts/run-test.sh test_pins_a7.gd 60
```

```bash
./scripts/run-test.sh test_lantern_readback.gd 60
```

```bash
./scripts/run-test.sh test_kick_readback.gd 60
```

```bash
./scripts/run-test.sh test_anim_states.gd 60
```

```bash
./scripts/run-test.sh test_kick_edges.gd 60
```

Expected: 19 / 0, 47 / 0, 52 / 0, 58 / 0, 38 / 0. The earlier suites keep their counts. The strip
needs a window:

```bash
godot --path godot res://previews/kick_arc_preview.tscn --write-movie "$PWD/captures/kick_arc/r1/frame.png" --fixed-fps 30 --quit-after 90
```

- **A7 known limitations:**
  - Headless runs prove structure and timing, never the look: that is the strips and the human
    checks.
  - The interrupt and round-reset edges use labelled test setup (a hit injected where
    `check_hit()` would make it), because only P1 takes input.
  - The left lantern is hidden behind Akaken at the start position (noted, not changed).
  - The empty-cache mutation cannot fail here: neither clip is imported.
  - The tuning revision came from Claude Code's strip reading, approved and judged by Zhaohui,
    not from an observation Zhaohui made first.
  - A kick pressed on the kick's last tick is dropped (existing game behaviour, unchanged).

- **A7 film: "Dusk Duel, Animated".** A Brutalist explainer made with the `godot-gamedev` skill in
  walker mode. 7:39.7, 3840 × 2160, 30 fps.
  - **Link:** https://drive.google.com/file/d/1TYkiBOUcC-Wmi4-TbCMUwKvcN_ZCdb5c/view?usp=sharing
  - **File name:** `claude-liam-walker-dusk-duel-zhaohui-li-a7-gamedev.mp4`
  - **SHA-256:** `8496e357676eef3aaea118863e090a8dff57b06e2771efa412c45019974e674b`
  - **Game source shown:** `godot/` at `8049c54`.
  - **Film source and evidence:** [youtube/claude-liam-walker-dusk-duel-zhaohui-li-a7-gamedev/](youtube/claude-liam-walker-dusk-duel-zhaohui-li-a7-gamedev/)
    (start with BUILD-LOG.md, FACTCHECK.md and _qc/REPORT.md).

## Assignment 9: a finite state machine CPU, and a tutorial project

The CPU opponent Aotake (P2) is now a finite state machine, `godot/fighter/cpu_fsm.gd`
(`CpuFsm`), the first implementation stage of the A8 pitch's AI-opponent feature. Five states
(`IDLE`, `APPROACH`, `RETREAT`, `BLOCK`, `KICK`), one decision every 10 physics ticks (`BLOCK`
held 20), Zhaohui's rules in priority order (opponent attacking → low health → distance →
cooldown; it retreats inside 30 px, approaches outside 90 px and keeps its last movement in
between, brief Revisions 7-8), a seeded generator, and nothing written but the `Intent` it returns. `main.gd`
changes only which controller P2 gets; the old if/elif `CpuController` and its tests are
unchanged.

- **Debug view:** **F2** (Fn+F2 on many laptops) shows, above P2, the state and the rule that
  chose it, ticks to the next decision, the kick cooldown and `LOW HP`, with the 30 / 90 / 150 px lines
  on the ground. Off at start; it only reads.
- **Teaching material, in [teach/](teach/):** two standalone greybox Godot projects,
  `teach/starter` (generated from the solution by `teach/tools/make_starter.sh`) and
  `teach/solution`, three exercises with checks, [DEBUGGING.md](teach/DEBUGGING.md),
  [REPORT.md](teach/REPORT.md), MIT licence ([teach/LICENSE](teach/LICENSE)). `teach/TUTORIAL.md`
  is Zhaohui's and still to come.
- **Documents:** [CHANGE-BRIEF.md](CHANGE-BRIEF.md) (A9, Revisions 2–6) · [CLAUDE.md](CLAUDE.md) ·
  [TEST-REPORT.md](TEST-REPORT.md) (Assignment 9) · [FRICTIONAL.md](FRICTIONAL.md) ·
  [SOURCES.md](SOURCES.md).

Run once after cloning, for each project:

```bash
godot --headless --path godot --import
```

```bash
godot --headless --path teach/starter --import
```

```bash
godot --headless --path teach/solution --import
```

The A9 game checks (set `GODOT` to the console build if `godot` is not on PATH):

```bash
./scripts/run-test.sh test_pins_a9.gd 60
```

```bash
./scripts/run-test.sh test_ai_fsm.gd 60
```

```bash
./scripts/run-test.sh test_ai_debug.gd 60
```

```bash
./scripts/run-test.sh test_ai_chatter.gd 60
```

```bash
./scripts/run-test.sh cost_ai.gd 60 300
```

Expected: 19 / 0, 32 / 0, 10 / 0, **9 checks with 1 failed** (see limitations), 21 / 0. The
earlier suites keep their counts. An exercise check, on the starter (fails on an assertion until
the exercise is done) or on the solution (passes):

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_state_structure.gd 60
```

```bash
GODOT_PROJECT=teach/solution ./scripts/run-test.sh ex1_state_structure.gd 60
```

The same for `ex2_transitions.gd` and `ex3_actions.gd`. Open either project in the editor and run
it to play the three scenarios (keys 1 / 2 / 3, R restart, F2 the AI view).

- **A9 known limitations:**
  - State chatter: with two lines (Revision 8: retreat inside 30 px, approach outside 90 px), P2 flips between `APPROACH` and `RETREAT` 2.0–3.1 times
    per 600 ticks, against Zhaohui's limit of 3; `test_ai_chatter.gd` fails in one of three scenarios (P1 still, 3.1). The code
    follows the rules; nothing was tuned. Zhaohui accepted this as a known limitation (brief N32).
  - A kick chosen at 73–150 px against a blocking opponent cannot land (kick reach 72.18 px).
  - The chance checks catch large shifts only (margin at least ± 0.12).
  - The cost (5.5–6.5 µs per agent at Revision 8, budget 500 µs) is headless, on one machine; at
    Revision 7, on a slowed machine, one run in six had a single `read()` of 1585 µs, over the budget; it did not recur at Revision 8 (cause not established).
  - Zhaohui checked the debug view and play on the 30 / 90 px rule ("两样都没问题"); no learner has played it.
  - One tryout (a CSYE 7270 classmate, exercises 1–3, reported by Zhaohui in summary, `teach/TRYOUT-RECORD.md`); claims beyond it are predictions.
- **A9 film: "Dusk Duel, State by State".** A Brutalist explainer made with the `godot-waikthrough`
  skill in walker mode (the `show-tell` skill the handout suggests for Explain is not in this
  checkout). Explain → Show → Try, 8:53.9, 3840 × 2160, 30 fps. Watched by Zhaohui ("Watched, it's OK").
  - **Link:** https://drive.google.com/file/d/1LNX-SuERzrRK8innNcZXKX40tKlmi_Do/view?usp=sharing
  - **File name:** `claude-liam-walker-dusk-duel-zhaohui-li-a9-gamedev.mp4`
  - **SHA-256:** `88da94faad8a4a0a5bb91c833364bef7c68025ec0951d41935c49cfde3c44f1a`
  - **Source shown:** `godot/` at `195f8eb`, `teach/` at `faf7544` (`teach/starter` unchanged since `83776e3`).
  - **Film source and evidence:** [youtube/claude-liam-walker-dusk-duel-zhaohui-li-a9-gamedev/](youtube/claude-liam-walker-dusk-duel-zhaohui-li-a9-gamedev/) (start with BUILD-LOG.md and FACTCHECK.md).
  - **Shown in the film, not fixed:** at the right wall the debug text runs off the screen
    (`godot/game/ai_debug.gd` does not clamp it), so "LOW HP" is cut off (B09).

## Assignment 10: final project, from brief to export

The A9 FSM now runs in the finished game, alongside a start menu, a pause menu, saved settings,
three difficulty levels and the A3 prop room. The brief is [CHANGE-BRIEF.md](CHANGE-BRIEF.md);
the "— Zhaohui" sections are Zhaohui's decisions and predictions.

### What changed

- **CPU levels.** `CpuFsm` gains easy / normal / hard (Zhaohui's table, brief Revisions 2-3;
  the default is normal) and a read-only `current_state`. The A9 rules and lines are unchanged.
  Choose the level on the start menu.
- **Saved settings.** Music mute, effects mute and the level survive a restart, in
  `user://settings.json` (`{"version": 1, ...}`) under the brief's save rules. Missing, corrupt,
  newer-version and unwritable files each warn and keep the game playable; a newer-version file
  is never overwritten. On Windows the file is under
  `%APPDATA%\Godot\app_userdata\walker-dusk-duel\`.
- **Menus.** Start and pause menus, usable by keyboard alone. Focus is on Start when the scene
  starts, and every button has an accessible name. Quit is hidden on Web; Quit to Title stays on
  both platforms.
- **Prop room.** The A3 props in their granite room, opened from the start menu, with an orbit
  camera. It is view-only: A4 specified no 3D collision (brief R6-1).
- **Web export preset** (`godot/export_presets.cfg`): Compatibility, single-threaded, with tests,
  previews and generators excluded.
- **Documents:** [TEST-REPORT.md](TEST-REPORT.md) (Assignment 10) ·
  [PERFORMANCE.md](PERFORMANCE.md) · [GDD.md](GDD.md) (Appendix A, feature status) ·
  [HANDOFF.md](HANDOFF.md) · [SOURCES.md](SOURCES.md) · [FRICTIONAL.md](FRICTIONAL.md).

### Claimed state: source-ready, not export-ready

| Evidence | Result |
|---|---|
| A clean clone imports (three projects) and passes every documented check | yes (run 8a, `logs/a10r8_clone/`); the final clone of tag `a10` is still to run |
| `--export-pack "Web"` (no templates needed) | exit 0; 173 files; nothing from tests, previews or generators (`logs/a10r7_pack_listing.txt`) |
| `--export-release "Web"` | **fails**, exit 1: the export templates are not installed (`logs/a10r7_export_release.log`) |
| The game played in a browser | **not done**: there is no Web build, by Zhaohui's decision not to download templates (brief A1) |

The desktop game runs from source with Godot 4.7.2 (above).

### Checks and time modes

Run once after cloning, for each project:

```bash
godot --headless --path godot --import
```

```bash
godot --headless --path teach/starter --import
```

```bash
godot --headless --path teach/solution --import
```

On Windows, point `APPDATA` at a scratch folder first, so no check can reach the real save folder:

```bash
export APPDATA="<a scratch folder>"
```

Every check, from the repository root. The second argument is the time mode: a number fixes
the frame rate (`--fixed-fps`); `realtime` uses the real frame clock, still headless.

| Command | Modes run | Expected |
|---|---|---|
| `./scripts/run-test.sh test_runner.gd 60` and the 11 other earlier suites (CLAUDE.md, "Tests", all but `test_hurt_flash`) | 60 | baseline counts, exit 0 |
| `./scripts/run-test.sh test_hurt_flash.gd 30` | 30, 60, 144 | 69 / 0 |
| `./scripts/run-test.sh test_pins_a9.gd 60` | 60 | 21 / 0 |
| `./scripts/run-test.sh test_ai_fsm.gd 60`, `test_ai_debug.gd 60` | 60 | 32 / 0, 10 / 0 |
| `./scripts/run-test.sh test_ai_chatter.gd 60` | 60 | **9 checks, 1 failed** (known limitation, below) |
| `./scripts/run-test.sh test_fsm_current_state.gd 60` | 30, 60, 144, `realtime 180` | 5 / 0 |
| `./scripts/run-test.sh audit_pause_fsm.gd 60 400` | 30, 60, 144, `realtime 400` | 40 / 0 |
| `./scripts/run-test.sh test_ai_difficulty.gd 60 600` | 30, 60, 144, `realtime 900` | 25 / 0 |
| `./scripts/run-test.sh test_settings_store.gd 60` | 30, 60, 144, `realtime 180` | 40 / 0 |
| `./scripts/run-test.sh test_menu.gd 60` | 30, 60, 144, `realtime 180` | 26 / 0 |
| `./scripts/run-test.sh test_prop_room.gd 60` | 30, 60, 144, `realtime 180` | 18 / 0 |
| `./scripts/run-test.sh cost_effects.gd 60 300`, `cost_ai.gd 60 300`, `cost_ai_levels.gd 60 300` | 60, three fresh processes each | 24 / 0, 21 / 0, 20 / 0 (PERFORMANCE.md) |
| `GODOT_PROJECT=teach/solution ./scripts/run-test.sh ex1_state_structure.gd 60` (also `ex2_transitions`, `ex3_actions`) | 60 | 9 / 0, 10 / 0, 13 / 0 |
| `GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_state_structure.gd 60` (also `ex2`, `ex3`) | 60 | exit 1 on an assertion, never `SCRIPT ERROR` (unfinished exercises) |

Each log goes to `logs/<project>_<test>_<mode>.log`.

### Pitch ledger (the A8 "will exist" list)

The predictions are Zhaohui's (brief decision 8, Revision 2). The results below were drafted by
Claude Code from the evidence and confirmed by Zhaohui (brief Revision 4).

| # | Item | Predicted | Result | Evidence |
|---|---|---|---|---|
| 1 | A Web export that plays a full match and a rematch in Microsoft Edge | changed | **changed**: a source-ready Web project and an inspected pack; no playable build | export rows above; FRICTIONAL.md |
| 2 | A CPU with more deliberate decisions, distance-aware attack choice, better block timing, adjustable difficulty | delivered | **delivered**, with A9's limits: the FSM's rules and three levels; a kick chosen at 73–150 px against a blocking opponent cannot land | `test_ai_fsm`, `test_ai_difficulty`, `test_pins_a9`; human check "hard版明显难" |
| 3 | Repeatable CPU and GPU benchmarks, desktop against Web | changed | **changed**: repeatable headless CPU benchmarks on desktop only; no Web figures, and no A10 GPU run | PERFORMANCE.md |
| 4 | Wider tests: complex combat interactions, repeated matches, state transitions, edge cases | delivered | **delivered**: the pause audit (8 cases), save-file cases, menus, prop room, levels across many rounds, four time modes | TEST-REPORT, A10 |
| 5 | A test report a stranger can re-run, naming the browser environment | changed | **changed**: re-runnable from a clean clone; it names "no browser", because nothing ran in one | TEST-REPORT, A10 "Environment" |

### A10 known limitations

- No browser: nothing has run on Web.
- `test_ai_chatter.gd` C3 still fails (A9 N32, accepted).
- One slow `read()` (254–1585 µs) every few processes; cause unknown.
- `teach/tools/make_starter.sh` fails its same-file guard by design, because the game's FSM has
  moved past A9 (brief F2). It was kept as a known limitation by Zhaohui's decision (brief
  Revision 4); `teach/` stays at A9 and its checks pass.
- The fairness and fun of the CPU are not settled (GDD A-05). The human check covered the flow,
  the settings, the looks and the levels.

### Licence

Code, scenes and notebooks: MIT, [LICENSE](LICENSE) (copyright Zhaohui Li). Claude Code proposed
MIT, and Zhaohui confirmed it (brief Revision 4). The project was
started from an empty Godot project, with no code from `walker-jumpman` or a template.
Generated assets keep their models' terms (SOURCES.md). The music (MusicGen, CC-BY-NC 4.0) and
sound effects (Stable Audio Open, Stability AI Community License) are non-commercial, so the
game is fine for coursework but not for sale. `teach/` is MIT ([teach/LICENSE](teach/LICENSE)).

### A10 films

Both films are Brutalist explainers in walker mode, 3840 × 2160, 30 fps, made by Claude Code with
the toolkit's `godot-waikthrough` and `godot-gdd` skills. Both show the source at `f08a0bf`. Zhaohui
watched both ("Both watched", 2026-12-19).

- **godot-walkthrough film: "Dusk Duel, Finished".** 6:04.5. The finished game, played by script:
  the menus by keyboard, a broken save file recovered, the prop room, easy and hard, pause, rematches,
  and saved settings surviving a restart.
  - **Link:** https://drive.google.com/file/d/1Ghj1oPq-wS9e1usqGu8UHJIgcYRxylB3/view?usp=sharing
  - **File name:** `claude-liam-walker-dusk-duel-zhaohui-li-a10-walkthrough.mp4`
  - **SHA-256:** `ccb3d3ec86e32ea8687d6fdd61a541473aa5299d5f34cb56b629c2912b7a2346`
  - **Film source and evidence:** [youtube/claude-liam-walker-dusk-duel-zhaohui-li-a10-walkthrough/](youtube/claude-liam-walker-dusk-duel-zhaohui-li-a10-walkthrough/) (start with BUILD-LOG.md and FACTCHECK.md).
  - **Shown in the film, not fixed:** the F2 debug text still runs off at the right wall; the
    orange warning overlaps Aotake's hat; the menu's focus outline is not drawn until the first
    key press.
- **godot-gdd film: "Dusk Duel, Specified".** 10:59.9. The GDD against the build: exact excerpts,
  the Appendix A labels, the ledger, the save rules, the export evidence, the five capacities.
  - **Link:** https://drive.google.com/file/d/1aQZEiur1Ad6bzCrCkp3vQTZ4Wx7NUiRP/view?usp=sharing
  - **File name:** `claude-liam-walker-dusk-duel-zhaohui-li-a10-gdd.mp4`
  - **SHA-256:** `7e10f664cde3f5c8175922632eaa8e5f38109179bffd7f76f6d4f04477972f14`
  - **Film source and evidence:** [youtube/claude-liam-walker-dusk-duel-zhaohui-li-a10-gdd/](youtube/claude-liam-walker-dusk-duel-zhaohui-li-a10-gdd/) (start with BUILD-LOG.md, FACTCHECK.md and GDD-COVERAGE.md).
  - **Toolkit:** one layout fix in the toolkit's `GodotDesignBoard.tsx` (the handle sat past the
    title-safe line), recorded in the film's BUILD-LOG.md, section 5.

## Final film

**"Dusk Duel, Generated"**: a Brutalist explainer made with the `godot-gamedev` skill in walker
mode. It is 5:13 long, 3840 × 2160, 30 fps.

- **Link:** https://drive.google.com/file/d/1p-VSLTgdrnx0TcIbniZmUvhgoe0bU3iV/view?usp=drive_link
- **File name:** `claude-liam-walker-dusk-duel-zhaohui-li-gamedev.mp4`
- **SHA-256:** `544bc91d9aeef43274419d6768ce84d1c7b81f412c091a2c9092511423928e39`
- **Source revision shown:** `4e0cf14`. Later commits add only film files and documentation;
  `godot/` is unchanged.
- **Film source and evidence:** the beat sheet, narration, prompts, captures, fact check and QC
  reports are in [youtube/claude-liam-walker-dusk-duel-zhaohui-li-gamedev/](youtube/claude-liam-walker-dusk-duel-zhaohui-li-gamedev/).
  Start with BUILD-LOG.md and CAPTURE.md.
- **Slice audio segment:** 3:24–3:42 (B13). It plays the game's own recorded sound, with no
  narration over it.
