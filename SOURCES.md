# SOURCES — walker-dusk-duel

## Started from

An empty Godot 4.7 project. The project settings (640×360 viewport, 2× window, canvas_items
stretch) were matched to my earlier `walker-jumpman` checkout by hand. No code or assets were
copied from walker-jumpman or from any template.

## Tools written for this project

| File | Author | Purpose |
|---|---|---|
| `tools/make_poses.py` | Claude Code (Opus 5.5), reviewed by Zhaohui | OpenPose conditioning skeletons, pose blocking, collision overlays, silhouette test, `poses.json` |
| `tools/make_storyboard.py` | Claude Code (Opus 5.5), reviewed by Zhaohui | Blocking thumbnails for gameplay storyboard panels |
| `notebooks/generate_images.ipynb` (built by `tools/build_colab_notebook.py`) | Claude Code (Opus 5.5), reviewed by Zhaohui | Colab/diffusers image generation; writes `ASSET-LOG.md` one row per generation |
| `notebooks/generate_audio.ipynb` (built by `tools/build_audio_notebook.py`) | Claude Code (Opus 5.5), reviewed by Zhaohui | Colab sound effects (Stable Audio Open) and music (MusicGen); trims SFX, cuts the loop at bar lines, logs to the same `ASSET-LOG.md` |
| `tools/notebook_common.py` | Claude Code (Opus 5.5) | Shared asset-log cell and notebook builder for both notebooks |
| `tools/colorblock.py` | Claude Code (Opus 5.5) | Colour-block mannequins (CHARACTER-SHEET palette painted on each pose) used as img2img starting images. Claude-drawn inputs, **not** generated assets; every log row names the starting image and strength |
| `tools/export_placeholders.py` | Claude Code (Opus 5.5) | Placeholder state sprites for Godot before the generated art existed |

These outputs are design specifications and ControlNet inputs. They are not generated assets and not game art.

## Generative models

| Model | Version | Where run | License / terms | Used for |
|---|---|---|---|---|
| Stable Diffusion XL base 1.0 (`stabilityai/stable-diffusion-xl-base-1.0`) | commit `4621659840` | Google Colab free tier, Tesla T4; torch 2.11, diffusers 0.40.0, transformers 5.18.0 | CreativeML Open RAIL++-M (`openrail++` on the model card) | all character and background images |
| ControlNet OpenPose SDXL (`xinsir/controlnet-openpose-sdxl-1.0`) | commit `23f966cd5c` | same | Apache-2.0 | pose control from `design/character/*/openpose/` |
| SDXL VAE fp16 fix (`madebyollin/sdxl-vae-fp16-fix`) | commit `207b116dae` | same | MIT | decoding in fp16 |
| IP-Adapter Plus SDXL ViT-H (`h94/IP-Adapter`) | commit `018e402774` | same | Apache-2.0 | keeps the character consistent across poses (Stage 2-3) |
| rembg `isnet-anime` | rembg (pip, latest at run time) | same | MIT | background removal on export |
| MusicGen medium (`facebook/musicgen-medium`) | commit `d3bd7b0076`, via transformers 5.19 | Colab T4 | CC-BY-NC 4.0 (weights) | music loop |
| Stable Audio Open 1.0 (`stabilityai/stable-audio-open-1.0`, gated) | commit `f21265c1e2`, via diffusers 0.41 | Colab T4 | Stability AI Community License (card field: other) | whiff, hit, block, K.O. |

Licence fields were read from the Hugging Face Hub by the notebook and are repeated in every
ASSET-LOG row. Non-commercial / attribution terms (MusicGen weights, Stable Audio Open) are
acceptable for coursework and are stated here.

## Assignment 3: 3D tools

| Tool | Version | Licence | Used for |
|---|---|---|---|
| Blender | 5.2.2 LTS (built 2026-09-15), Windows 11 | GPL-3.0-or-later | modelling the three props; glTF 2.0 export (the built-in exporter) |
| mcp-for-blender (`uvx mcp-for-blender`, https://github.com/ahujasid/blender-mcp) | server 2.1.9, Blender add-on 1.8, protocol 13 | MIT | lets Claude Code run Python in the live Blender, take viewport views and read scene facts. Telemetry, asset libraries and 3D generators were all **off** |
| Godot | 4.7.2 stable | MIT | glTF import, `godot/props3d/prop_room.tscn` |

No generative model made any part of the 3D props. Every mesh was built from primitives by Python
that Claude Code sent through `execute_blender_code`. Every call body is kept verbatim in
`tools/blender/build_lantern.py`, `build_makiwara.py` and `build_taiko.py`. `tools/blender/reproduce.py`
re-runs them headless, and the result matches the committed `.blend` files vertex for vertex.
`tools/blender/export_glb.py`, `check_blend.py`, `reproduce.py`, `godot/tests/check_props3d.gd` and
`godot/tests/capture_props3d.gd` were written by Claude Code (Opus 5.5).

**A3 film:** built with the same Brutalist toolkit as the A2 film (godot-gamedev, walker mode; Kokoro narration, local and free). Its sources, hashes and prompts are in `youtube/claude-liam-walker-dusk-duel-zhaohui-li-a3-gamedev/SOURCES.md` and `PROMPTS.md`.

**Who did what in A3:** Zhaohui chose the three assets, confirmed the brief's numbers as final,
installed Blender and enabled the add-on, chose the makiwara rope shape, and did the walk-around
look check in the Godot editor. Claude Code drafted the brief, set up the MCP on Windows, built and
checked the meshes, exported them, and wrote the Godot scene and scripts.

## Assignment 5: textures, tools and who did what

**Textures:** Poly Haven *Granite Wall*, https://polyhaven.com/a/granite_wall, by Dimitrios Savva
(all roles), CC0, 1k PNG (diffuse, roughness, `_nor_gl` used; `_nor_dx` for calibration only),
downloaded and checked 2026-10-26. File hashes in `godot/props3d/textures/ATTRIBUTION.md`.
`godot/hint_experiment/hint_grey_3x1.png` is written by code in this repository. No generative
model made any A5 asset.

**Tools:** Godot 4.7.2 stable (Compatibility); Claude Code 2.1.237, then 2.1.311 (Opus 5.5) for
the `claude -p` sessions; Godot 4.7.2-stable engine source on GitHub, read (not copied) to look up
import enums and the Compatibility colour pipeline. The curl check `godot/tests/normal_map_check.gd`
is copied unchanged from the course handout.

**Who did what in A5:**
- **Zhaohui Li:**
  - Chose the effect (hurt flash), kept the Compatibility renderer, chose red, and chose the
    lantern (later the floor and plinth, after the missing UVs).
  - **Wrote all three shaders by hand**: `hurt_flash.gdshader`, `granite.gdshader`,
    `hint_experiment.gdshader`. Claude explained the parts with unrelated examples and checked
    each file, but did not edit them.
  - Wrote the colour line and computed by hand, with a calculator, the six pixel predictions, the
    hint-experiment predictions, the contrast ratio and the frame-count answer (Q5); predicted Q7.
  - Made the three shader mutations and restored the first two.
  - Decided every brief revision (rules 3, 4 and 5, the plinth), and approved each agent step.
- **Claude Code (Opus 5.5):**
  - Drafted the A5 brief sections and revisions from Zhaohui's decisions, the short answers Q1–Q4
    and Q6 (marked as Claude's in the brief), and every FRICTIONAL entry.
  - Through `claude -p` sessions: CLAUDE.md, the driver `hurt_flash.gd`, `test_hurt_flash.gd`,
    the materials audit (`godot/MATERIALS.md`, `test_materials.gd`), each committed unedited and
    then reviewed. Claude wrote the prompts after the plan step from Zhaohui's approvals.
  - Directly: `scripts/run-test.sh` (the handout's, with a `GODOT` variable), the texture
    downloads and import settings, `calibrate_normal_map.gd`, `write_hint_png.gd`,
    `make_granite_materials.gd`, `make_hint_materials.gd`, `capture_a5.gd`, the plinth and quad
    wiring, the CLAUDE.md and audit reviews, and the TEST-REPORT measurements.
  - Restored `granite.gdshader` after the third mutation with `git checkout` of Zhaohui's commit.

## Assignment 6: textures, tools and who did what

**Textures:** both written by code in this repository, no sourced or generated image:
`godot/effects/hit_spark_star.png` (8 × 8 eight-point star) and `godot/effects/embers_soft.png`
(4 × 4 soft dot), drawn by `godot/effects/make_textures.gd`. No generative model made any A6 asset.

**Tools:** Godot 4.7.2 stable (Compatibility, Movie Maker for the strips); Claude Code 2.1.311
(Opus 5.5) for this session and the `claude -p` sessions in `sessions/a6/`; `scripts/run-test.sh`
is the course handout's A6 wrapper with a `GODOT` variable added. Example 09's cost script was not
available on this machine; `cost_effects.gd` was written from the handout's description.

**Who did what in A6:**
- **Zhaohui Li:**
  - Chose the two effects (hit spark; courtyard embers as ambience) and their jobs.
  - Wrote the A6 brief's intent, settings, rules, predictions, budgets and short answers, in a
    draft and two rounds of corrections after Claude's review (asked about authorship, Zhaohui
    answered "I wrote it" and "I wrote it myself"; recorded in the brief).
  - Decided the three CLAUDE.md questions (poll `phase`; wire through `main.tscn` only; textures
    saved as PNG), rule 6's labelled setup, and sharpening the star texture.
  - Ran every Movie Maker capture, wrote the hit spark first look, answered the embers first
    look as three multiple-choice questions, made both config mutations and judged the first in
    the preview ("slower"), and gave both tuning verdicts (kept).
  - Delegated the remaining agent steps to Claude Code ("你把剩下的任务自己做完吧").
- **Claude Code (Opus 5.5):**
  - Project facts and review notes in the brief; Revisions 2–3 from Zhaohui's verdicts.
  - Through `claude -p` sessions (prompts in `prompts/a6/`): CLAUDE.md (committed unedited, then
    reviewed), both effect scenes, config tests and previews, both controllers
    (`hit_spark_pool.gd`, `embers_controller.gd`), both state tests, `cost_effects.gd`. Each agent
    build was committed as delivered before any fix. Steps after the delegation were approved by
    Claude Code, as each prompt says.
  - Directly: the star texture fix, the preview's fixed seed, the pool's slot-freeing fix,
    `godot/game/debug_vsync.gd` (F9), the strip readings and predictions in TUNING.md, the
    TEST-REPORT entries, README and these notes.

## Assignment 7: the sheet, tools and who did what

**Sprite sheet:** `godot/art/sheets/lantern_flame.png`, written by code in this repository
(`godot/art/sheets/make_lantern_flame_sheet.gd`, by Claude Code), licence MIT (`LICENSE`), checked
2026-11-22; credits in `godot/art/sheets/ATTRIBUTION.md`. The course sprite set was not used: the
handout's path and licence were placeholders and the set was not found. No downloaded or generated
image and no generative model made any A7 asset. The kick arc is `Polygon2D` geometry in
`godot/fighter/fighter.tscn`.

**Tools:** Godot 4.7.2 stable (Compatibility; Movie Maker for the strips, run by Zhaohui); Claude
Code 2.1.311 (Opus 5.5) in the desktop app; `scripts/run-test.sh` is the course handout's A7
wrapper with the local `GODOT` variable kept. Both `claude -p` attempts for prompt-1 stopped on an
expired sign-in (`sessions/a7/`), so every A7 agent step ran in the desktop session.

**Who did what in A7:**
- **Zhaohui Li:**
  - Chose a code-generated sheet; chose the two clips and their routes, where each plays, the
    frame order and 10 fps, the 8 / 5 / 15 phase table (measured from the code), the interrupt
    rule, the rig's `MANUAL` clock, both fighters, and the lanterns' pause and offset behaviour,
    answering a question list and options laid out by Claude Code (recorded in the brief).
  - Wrote the brief's intent answers, predictions of failure and short answers (asked twice:
    "I wrote it myself"; the short answers rewritten after Claude's consistency notes).
  - Approved the Step 5 plan; ran both Movie Maker captures; gave the first look, the r0 verdict
    ("nothing to change"), the approval of r1 and the r1 verdict after play; did the four human
    checks in the running game; wrote the own account in FRICTIONAL.md.
  - Delegated the remaining agent steps ("你把剩下的都自己做了吧").
- **Claude Code (Opus 5.5):**
  - The sheet generator, the brief's project facts, structure and translations, and Revisions 3–5.
  - CLAUDE.md (draft, then a separate review), the pins, both clips and scenes, `kick_rig.gd`,
    the read-backs, the state, edge and mutation runs, the preview, the strip readings, the r1
    proposal and prediction, TEST-REPORT, README, these notes and the FRICTIONAL factual record.

## Assignment 9: the FSM CPU, the teaching projects, tools and who did what

**Assets:** none new. `teach/solution` and `teach/starter` are greybox: fighters, ground and
hit boxes are drawn rectangles, text uses the engine's default font (`ThemeDB.fallback_font`,
shipped with Godot 4.7.2); no image, sound or font file is in `teach/`. No generative model made
anything for A9. The game itself is unchanged apart from its CPU (`main.gd:37`, `:94`) and the
debug view.

**Code reused inside this repository:** `teach/solution/ai/cpu_fsm.gd` and `ai/ai_debug.gd` are
copies of `godot/fighter/cpu_fsm.gd` and `godot/game/ai_debug.gd`; `fighter/intent.gd` and
`player_controller.gd` are copies of the game's; `ai/cpu_if_else.gd` is the game's
`CpuController` renamed `CpuIfElse` for comparison; `fighter/fighter.gd` is a greybox rewrite of the
game's fighter with the same states, frame data and interface. No outside code.

**References consulted:** none outside the repository and the Godot 4.7.2 engine itself. The
tutorial does not describe how any commercial game uses an FSM.

**Tools:** Godot 4.7.2 stable (Compatibility); Claude Code 2.1.311 (Opus 5.5) in the desktop
app, one interactive session (no `claude -p` run in A9); `scripts/run-test.sh`, the A9 wrapper
(`GODOT_PROJECT`, log names with the project prefix).

**Licence of `teach/`:** MIT (`teach/LICENSE`, a copy of the repository's `LICENSE`), chosen by
Zhaohui on Claude Code's proposal.

**Who did what in A9:**
- **Zhaohui Li:**
  - Chose the technique (finite state machine) and wrote, in Chinese, the technique, learner,
    learning objectives, observable rules, scenarios, exercise plan, predicted learner challenges
    and implementation failures, short answers and design advice (translated by Claude Code,
    originals kept in the brief's appendix; "自己写的").
  - Answered every open item: thresholds, middle and near rules, low-health values, priority,
    cooldown and chances, option B, the 0.5 ms budget, the illegal-state behaviour, the
    objective–exercise map (Revisions 2–4), N15, N17–N19, N25, N26, the chatter limit of 3
    (Revision 6), dropped the low-health retreat claim (Revision 5), and changed the distance rule
    to two lines, retreat and approach, keeping the last movement between (Revision 7: 50 / 70 px),
    and chose 30 / 90 px from four measured candidates (Revision 8).
  - Approved each step's plan and each commit; found that F2 needs Fn on the laptop; did the
    debug-view and in-play human checks ("我看了，没问题", "我玩了，没问题"; on the 30 / 90 px
    rule, "两样都没问题").
  - Wrote `teach/TUTORIAL.md` in Chinese (`teach/TUTORIAL.zh.md`, as written; English translation
    by Claude Code) and adopted all seven of Claude Code's review edits, E1–E7 below.
  - Did the fresh-clone walkthrough of the tutorial (clone of `195f8eb`, all three exercises
    passed) and adopted E8–E10 from it.
  - Held the tryout with a CSYE 7270 classmate (`teach/TRYOUT-RECORD.md`) and adopted E11–E12
    from it.
  - Still to do: the film.
- **Claude Code (Opus 5.5):**
  - The brief's project facts, structure, translations and review notes N1–N33; the four
    candidate measurements for Revision 8; CLAUDE.md.
  - `cpu_fsm.gd`, the two-line `main.gd` change, `ai_debug.gd` and the F2 binding.
  - Tests: `test_pins_a9.gd`, `test_ai_fsm.gd`, `test_ai_debug.gd`, `test_ai_chatter.gd`,
    `cost_ai.gd`, and the mutant runs.
  - `teach/`: both projects, the three checks, `tools/make_starter.sh` and its stubs,
    DEBUGGING.md and REPORT.md; `TUTORIAL-CHECKLIST.md` (what the tutorial needs and the facts it
    can cite, no tutorial prose) and the blank `TRYOUT-RECORD.md`.
  - The A9 sections of TEST-REPORT (including the machine part of the fresh-clone run), README,
    these notes, the FRICTIONAL factual record, and the draft SUBMISSION.md (A7's note kept as
    SUBMISSION-A7.md).

## Tutorial edits Claude Code suggested and Zhaohui adopted (A9, 2026-12-12)

Zhaohui's answer, as given: "这 7 处我都采纳" ("I adopt all 7"). Each is marked in both
`teach/TUTORIAL.md` and `teach/TUTORIAL.zh.md` between `<!-- En … -->` and `<!-- /En -->`.

- **E1** Exercise 1: `read()` is the update function; what it does each call (count, cooldown,
  decision every 10 calls, illegal state). Replaces two bullets that treated them as two things.
- **E2** Exercise 1: the two regions, `EXERCISE 1a` and `EXERCISE 1b`.
- **E3** Exercise 2: the rules with their distances (30 / 90 / 150 px), chances (0.55 / 0.75
  block, 0.5 / 0.3 kick), cooldown (40) and timing (10, 20); "keep the last movement state" only
  in the 30–90 px buffer; a pointer to the rules at the top of `cpu_fsm.gd`.
- **E4** The diagram: fenced as Mermaid; "KICK → IDLE : round ends" removed (no such transition in
  the code); one sentence on when the AI is in `IDLE`.
- **E5** Before the first check: Git Bash, `GODOT`, and the one-time import of the starter.
- **E6** The five learning objectives, copied word for word from the brief (Zhaohui's text).
- **E7** The challenge may change code outside the exercise regions.

Then, after the fresh-clone walkthrough, Zhaohui's answer, as given: "E8、E9、E10 都采纳"
("I adopt E8, E9 and E10"). Marked the same way.

- **E8** Before the first check: on Windows 11, "Show more options" → "Open Git Bash here", or Git
  Bash from the Start menu and `cd` (walkthrough, DEBUGGING.md 5.1).
- **E9** Before the first check: tab indentation only, how to set the editor, and the
  `--check-only` command that shows the real parse error when a check prints only `Could not
  resolve class "CpuFsm"` (DEBUGGING.md 5.2).
- **E10** Exercise 3: the `Intent`'s fields (`fighter/intent.gd`); `move` is a screen direction,
  so the direction to the opponent comes from the two positions; `attack` is pressed once, on the
  tick KICK is entered (DEBUGGING.md 5.4).

After the tryout, Zhaohui's answer, as given: "Adopt both". Marked the same way.

- **E11** Exercise 1: why the AI starts in `IDLE`, what `IDLE` does, and how long it lasts.
- **E12** Exercise 1: "decide first, then count down", with a table of `ticks_to_decision` per call.

## Assignment 10: the finished game, tools and who did what

**Assets:** none new. No generative model made anything for A10. The prop room shows the A3
props (`godot/props3d/`) in the A4/A5 room, unchanged. The menus use the engine's default theme
and font, and `prop_room.tscn`, the granite shader and its materials are unchanged.

**Code reused inside this repository:** the A9 `CpuFsm` (extended with levels and
`current_state`); `cost_ai_levels.gd` follows `cost_ai.gd`'s method; the A10 tests follow the A2
/ A5 test pattern (`Input.parse_input_event`, a real physics loop). No outside code.

**Course material used:**
- *Zelda — Godot design partner for Walker* (`prompts/zelda-gdd.md` in the public Walker
  repository, https://github.com/nikbearbrown/walker), pasted by Zhaohui on 2026-12-17. It was
  used to label the GDD's features (GDD Appendix A). It is not copied into this repository; no
  licence for it was checked.
- The A10 handout's save-rule, menu and export requirements (brief "Proposals").

**References consulted:** the Godot 4.7.2 engine itself (`ClassDB`, `--export-pack`,
`--export-release` output). No outside tutorial or code.

**Tools:**
- Godot 4.7.2 stable (Compatibility, console build for every headless check). The editor was
  not used; windowed runs only for Zhaohui's human checks.
- Claude Code 2.1.311 (Opus 5.5) in the desktop app, one interactive session across runs 1–8b
  (no `claude -p` run).
- `scripts/run-test.sh`, the A9 wrapper, unchanged.
- No export templates (Zhaohui's decision 2).
- Every A10 commit was made from that session; no other agent tool was used.

**Who did what in A10:**
- **Zhaohui Li:**
  - The decisions and predictions in the brief (export target Web, source-ready claim, the
    persisted data, save rules, Start menu, integrating the props, delivering difficulty, the
    pitch-ledger and the test/export predictions), in English and Chinese (translated by Claude
    Code, originals kept).
  - Answered open items A1–A7, A10–A12 (Revisions 2-3): not downloading templates, the three
    predicted failure cases, the difficulty table and the low-health offsets, saving the level,
    Quit hidden on Web, the prop room by a menu entry; chose "View + orbit camera" (Run 6 notes).
  - Approved each run's plan and each commit.
  - The A10 human checks: the full flow, the menus, the prop room, the three levels ("这些都没有
    问题，hard版明显难"), and settings kept across a relaunch ("对，和之前一样").
  - Pasted the Zelda prompt for the GDD step.
  - Wrote the FRICTIONAL accounts of the changed ledger items (1, 3, 5) and of the five
    Supervisory Capacities, in Chinese (translated by Claude Code, originals kept). One moment
    each, in Zhaohui's choice:
    - **PA:** the hit spark read as a ring in play (A6, `1a1e60e`, `1fa6370`).
    - **PF:** the three save failure cases, listed before any code (A10, brief Revision 2, A3).
    - **TO:** runs 1–8, each starting with the tests, ending with HANDOFF.md, and continuing only
      after approval (`fa53395` to `1f56775`).
    - **IJ:** hard is clearly harder, judged in play (A10 human check).
    - **EI:** the semester's layers in one game (`main.tscn`; the props joined in `2d55115`).
  - Kept the `make_starter.sh` guard as a known limitation (F2), and confirmed the MIT licence and
    the pitch-ledger results (brief Revision 4).
  - Watched both A10 films ("Both watched", 2026-12-19) and uploaded them.
  - Still to do: the tag `a10`.
- **Claude Code (Opus 5.5):**
  - The brief's project facts, proposals, review notes A1–A14, fact corrections F1–F2, run notes;
    CLAUDE.md and HANDOFF.md.
  - Code: `current_state` and the levels in `cpu_fsm.gd`; `settings_store.gd`; `menu.gd`;
    `prop_view.gd`; the `main.gd`, `hud.gd` and `main.tscn` changes; `export_presets.cfg`.
  - Tests: `test_fsm_current_state.gd`, `audit_pause_fsm.gd`, `test_ai_difficulty.gd`,
    `test_settings_store.gd`, `test_menu.gd`, `test_prop_room.gd`, `cost_ai_levels.gd`; the
    `test_pins_a9.gd` re-pin (brief A12); the three mutant runs.
  - The exports, the clean clone, PERFORMANCE.md, the A10 sections of TEST-REPORT, README and
    these notes, and GDD Appendix A (feature status). The GDD's sections 1–10 are unchanged.

## References consulted (not copied)

- GDQuest, godot-4-hitbox-hurtbox demo: https://github.com/gdquest-demos/godot-4-hitbox-hurtbox
- CodingQuests, godot-hitbox-hurtbox: https://github.com/CodingQuests/godot-hitbox-hurtbox

## Asset log

See [ASSET-LOG.md](ASSET-LOG.md) and `asset_log.csv`: one row per generation, including every rejected one.

## Human / AI contributions

- **Zhaohui Li:**
  - Chose the genre, cartoon style and two-fighter premise, and accepted the proposed characters,
    proportions and arena.
  - Reviewed the design documents.
  - Judged reference rounds 1–3 and chose plan B (colour-block img2img).
  - Ran Colab sign-in, Drive authorisation and the Hugging Face licence and token.
  - Playtested the slice.
  - Delegated the later picks, which are labelled "Decided by Claude" in ASSET-LOG, and still has
    to re-judge them.
- **Claude Code (Opus 5.5):**
  - Theme options, template research, and first drafts of every design document, FRICTIONAL
    entries and the test report.
  - All GDScript, Python tools and both notebooks.
  - Every prompt, and the colour-block mannequins.
  - Operating Colab through the browser.
  - Measurement-based picks after round 3: art and all audio.
  - The explainer film's script, tools and renders.
- **Generative models (they made the assets, not Claude):**

  | Model | Made |
  |---|---|
  | SDXL + ControlNet OpenPose + IP-Adapter | all 16 state images and the background |
  | Stable Audio Open | the four sound effects |
  | MusicGen medium | the music loop |
  | Kokoro (`am_onyx`, local) | the film narration |

## Share of code by author (estimate)

| Code | Written by hand by Zhaohui | Written by Claude Code |
|---|---|---|
| GDScript (`godot/`) | 0 % | about 100 %, reviewed and playtested by Zhaohui |
| Python tools and notebooks (`tools/`, `notebooks/`) | 0 % | about 100 % |
| Film tools (`youtube/*/tools/`) | 0 % | about 100 % |
| Blender Python, A3 (`tools/blender/`) | 0 % | 100 % (run through the MCP; the required hand edit in Blender is to be done by Zhaohui with the mouse, not in code) |
| Shaders, A5 (`godot/shaders/*.gdshader`, three files, 46 lines) | **100 %** | 0 % (explained the parts and checked the files; edited none) |
| A10 code and tests (`godot/game/`, `godot/fighter/cpu_fsm.gd`, `godot/tests/`) | 0 % | 100 %, to Zhaohui's decisions; human-checked in play by Zhaohui |

Zhaohui's contribution is the specification, the decisions and the verification, not lines of
code. This is the course's intended division of work. A5 is the exception the course requires: the
three shaders are Zhaohui's own lines.

## Style guides

- **GDScript:** the official Godot GDScript style guide (snake_case functions and variables,
  PascalCase class names, tabs, typed declarations).
- **Python:** PEP 8.

## Licences of this repository's own files

- **Code and notebooks:** MIT. Claude proposed this licence for the submission, and Zhaohui
  confirmed it (A10, CHANGE-BRIEF Revision 4). It covers `godot/` scripts and scenes, `tools/`, `notebooks/`
  and the film tools.
- **Generated assets:** they keep the terms of the models that made them (table above). Music and
  sound effects are non-commercial or limited.

## Film toolkit

- **Toolkit:** the Brutalist video toolkit (course-provided), skill `godot-gamedev` in walker mode.
- **Toolkit change:** one layout line in `GodotDesignFigure.tsx` was changed. Details are in the
  reel's BUILD-LOG.
- **Narration:** Kokoro, local and free.
- **Film evidence:** under `youtube/claude-liam-walker-dusk-duel-zhaohui-li-gamedev/`.
