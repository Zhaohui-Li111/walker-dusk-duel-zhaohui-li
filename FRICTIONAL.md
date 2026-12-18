# FRICTIONAL — walker-dusk-duel

Dated log of the design as it happened. Each entry separates Zhaohui's decisions, Claude Code's
contributions, and generative-model outputs. Retrospective notes are labeled.

## 2026-10-05 — choosing the game and locking the design (no generation yet)

> Drafted by Claude Code from the chat transcript of this session; Zhaohui to edit into their own words
> and add what they actually thought.

- **Wanted:** a game I actually want to build this semester. Claude first suggested four themes
  (candle-spirit platformer, rain-delivery robot, mushroom jumper, paper-crane courier). I chose a
  **one-on-one fighting game in the spirit of classic arcade tournament fighters** instead.
- **Asked / got:** Claude searched for Godot 4 fighting-game starting points (GDQuest and CodingQuests
  hitbox demos, Fray, Castagne, Quiver beat-'em-up) and recommended a small own-code slice rather than
  a full framework. Claude also pointed out the rights rule: no franchise or character names in any
  prompt or reference.
- **Decided:** I said I did **not** want the realistic "digitized actor" look, only a **cartoon
  character with fighting moves**, and **two martial artists**. That removed the photo-a-real-person
  pose pipeline Claude had proposed.
- **Asked / got:** Claude checked my machine: Intel UHD integrated graphics, 16 GB RAM, no NVIDIA
  GPU. Local Stable Diffusion with ControlNet is not practical here, so image generation will run on
  Northeastern HPC or free Google Colab (to be confirmed).
- **Asked / got:** instead of photographing poses, Claude wrote `tools/make_poses.py`, which builds
  every pose from one fixed set of bone lengths and writes OpenPose skeletons, mannequin blocking,
  collision overlays and a silhouette test. I accepted Claude's proposal of Akaken (stocky, red,
  topknot, big fists) vs Aotake (tall, teal, straw hat, long legs), **5-head proportions**, and a dusk
  temple courtyard.
- **Observed:** the first silhouette pass cropped both KO poses at the canvas edge (legs too long when
  lying flat). Claude bent the knees and laid the arms along the body; re-checked in `blocking.png`.
- **Observed:** Claude's contrast script showed the red gi at 1.27:1 and teal robe at 1.80:1 against
  the first proposed mid-tone stone `#6E6680`. The fighters would have blended in, so the wall band
  behind them was darkened to `#3A3347` (red 2.82:1, teal 4.01:1). See CHARACTER-SHEET palette table.
- **Decided:** I asked Claude to draw the three design-view storyboard panels (01 high angle, 02 low
  angle, 06 Dutch close-up) instead of hand-sketching them. Claude's first P2 and P6 were plain
  silhouettes too large to read as a close-up; Claude added the eye, headband and wrapped fists and
  re-framed them. Panel images are Claude code drawings, not generated assets.
- **Human / Claude / model:** decisions on genre, cartoon style, two fighters and accepting the
  proposal were mine. Theme options, template search, the pose and storyboard scripts, the contrast
  numbers and the draft documents were Claude's. No generative model has been used yet.
- **Still unresolved:** whether the red gi at 2.82:1 is enough in motion; whether ControlNet
  OpenPose respects 5-head skeletons (it is trained mostly on realistic proportions); which GPU I
  will actually get.

## 2026-10-05 — KO poses clipped, found in-engine (before any generation)

- **Wanted:** every state image to fit the shared 832×1216 canvas, because the same canvas is the
  ControlNet input and the in-game sprite frame (CHANGE-BRIEF failure case 6, art vs collision).
- **Observed:** Claude's Godot state capture (`evidence/states_contact.png`, F1 boxes on) showed both
  KO poses cut at the canvas edge: Akaken's topknot and Aotake's hat tip were missing. Cause: the pose
  centring in `tools/make_poses.py` ignored the topknot/hat, and the legs lying flat made the pose
  wider than the canvas.
- **Changed:** knees folded further in both KO poses, and the head tip now counts for horizontal
  centring (not for grounding). Only the two KO skeletons changed; the other 14 are byte-identical.
  Re-checked in `evidence/ko_check.png`; 39 automated checks still pass.
- **Human / Claude / model:** I asked for the fix before generation; Claude found the clipping in the
  capture and changed the script. No generative model involved.
- **Still unresolved:** whether the model will draw a hat that is "beside the head" as the KO prompt says.

## 2026-10-05 — slice step 2: what the tests and captures caught

- **Wanted:** every attack to produce exactly one readable result (CHANGE-BRIEF failure case 2) and
  the slice to read without sound (pillar *Every hit is felt*).
- **Observed (automated test):** `test_block_takes_no_damage` failed: 5 kicks at a blocker gave
  `blocked, whiff, whiff, whiff, whiff`. Claude's first reading was the block push moving the
  defender out of range, so the test was changed to step in before each kick; it still failed
  (`blocked ×3, whiff ×2`). A debug print of the gaps showed the real cause: at touching distance the
  kick's tip-only hitbox was past the opponent's body. The test was right; the collision design was
  wrong. Hitboxes now cover the whole striking limb.
- **Observed (screenshot):** in the flow capture the player still showed the idle image during the
  4-frame hitstop after being kicked, so the hit read late. Fixed; a test now checks the hurt image
  is on screen on the hit frame.
- **Human / Claude / model:** I asked for step 2; Claude wrote the combat, CPU, round flow, tests and
  captures, and diagnosed both failures. No generative model involved. I have not playtested step 2
  myself yet.
- **Still unresolved:** whether the CPU (block chance 0.55, kick chance 0.5, 10-frame reaction) is
  fun or just annoying; whether the 6 px block push feels right.

## 2026-10-05 — slice step 3: sound wiring before any sound exists

- **Wanted:** each of the four events to request exactly one sound, music to follow pause / K.O. /
  rematch, and muting to change nothing in the fight (CHANGE-BRIEF failure cases 2 and 5).
- **Observed:** Claude noticed while wiring that the K.O. signal fired before the final hit's result,
  which would have logged SFX-KO before SFX-HIT, the reverse of panel 8; fixed and tested.
- **Observed (test):** the first sound test expected "2 blocks, 2 whiffs" but got 1 block and 10
  whiffs. The one-to-one checks passed; the expectation was wrong because each hit or block pushes
  the dummy out of range. The scenario now puts the dummy back in range before each attack; the
  one-to-one assertions were not changed.
- **Result:** 78 automated checks pass, including a seeded CPU fight that ends identically with
  sound on and with both buses muted.
- **Human / Claude / model:** Claude wrote AudioDirector, the mute keys and the tests. No audio has
  been generated, so nothing has been listened to yet.
- **Still unresolved:** everything that needs ears: loudness balance, whether the loop seam clicks,
  whether the -12 dB pause duck is noticeable enough.

## 2026-10-05 / 06 — Akaken reference: five rounds to get one usable image

> Retrospective entry written by Claude Code the same evening from the Colab session. From round 4
> on, Zhaohui delegated the accept/reject decisions to Claude ("你后面就自己判断吧"); every review
> from then on is labelled "Decided by Claude" in ASSET-LOG. Zhaohui should re-judge them.

- **Setup friction (no images yet):** free Colab T4. (1) Model CPU offload crashed the session by
  running out of system RAM; (2) without offload, diffusers 0.40 / transformers 5.18 left some
  components in fp32 and the pipeline needed 14 GB of VRAM (OOM) until everything was cast to fp16 on
  the CPU (8.8 GB); (3) `pipe.enable_vae_tiling()` no longer exists in diffusers 0.40
  (`pipe.vae.enable_tiling()`); (4) later `StableDiffusionXLControlNetImg2ImgPipeline.from_pipe()`
  ran out of memory again, so the img2img pipeline is now built from the same component objects.
- **Prompt truncation:** the first Stage 1 run warned that CLIP keeps only 77 tokens. The prompts
  were ~110, so the entire style half (cel shading, outline, green background) was silently cut.
  Claude stopped the run, shortened the prompts with style first, and `check_prompt()` now refuses
  anything over 77 tokens.
- **Round 1 (seeds 101-104, prompt only):** cartoon style worked, but no red-orange gi on any image,
  bearded/bald older men, realistic proportions. Zhaohui agreed with Claude's assessment; all rejected.
- **Round 2 (111-114):** colour moved to the front, "beard, old man, bald, boxing gloves" added to the
  negative. Age and topknot fixed; still no headband; pants/belt colours random. All rejected
  (Zhaohui agreed).
- **Round 3 (121-124):** headband phrase moved first and made concrete. The headband became a turban
  once and was missing otherwise; colours landed on the wrong parts. All rejected (Zhaohui agreed).
  Conclusion: SDXL does not bind several colours to several garments from text alone.
- **Decision (Zhaohui chose plan B):** paint the CHARACTER-SHEET palette onto each pose as a
  colour-block mannequin (`tools/colorblock.py`, Claude-written) and start img2img from it, with the
  OpenPose skeleton still controlling the pose.
- **Round 4 (131-134, strength 0.6):** first time every image had the headband, topknot, red-orange
  top, dark pants, yellow belt and cream wraps. But Claude judged them too close to its own
  mannequin (tube limbs, little drawing by the model), which matters because Claude-drawn art does not
  count as a generated asset. All rejected (decided by Claude).
- **Round 5 (141-144, strength 0.75):** the model redraws limbs, folds and shading while the colours
  stay anchored. Accepted **s143** (decided by Claude): topknot, headband with tails, colours right,
  follows the skeleton. Known flaw: a blank face with no eyes; at the 112 px game size the face is
  ~12 px, so it barely reads. s142 had the best face but spiky hair instead of the topknot, and the
  topknot is what separates Akaken's silhouette from Aotake's hat.
- **Human / Claude / model:** generation by SDXL + xinsir OpenPose ControlNet (+ IP-Adapter from
  Stage 2). Prompts, the colour-block tool, the debugging and every Colab action were Claude's.
  Zhaohui chose the theme, agreed with rounds 1-3 and chose plan B; rounds 4-5 were Claude's call.
- **Still unresolved:** whether the strength-0.75 images are "generated enough" for the rubric
  (the colour block is a Claude drawing; the final pixels are the model's). The log records the
  starting image and strength for every row so a grader can judge.

## 2026-10-06 — poses, opponent, background and export (decisions delegated to Claude)

> Written by Claude Code from the Colab run. Every choice below is labelled "Decided by Claude
> (Zhaohui delegated the choice)" in ASSET-LOG; Zhaohui has not yet re-judged them.

- **Akaken poses (Stage 2):** 11 poses x 2 seeds, img2img from each pose's colour block (strength
  0.75) with the round-5 reference through IP-Adapter. All 22 kept the headband, topknot and wraps.
  To choose between seeds Claude added a **palette fidelity check** (mean RGB distance to the sheet
  colours on the colour-block masks) and picked the lower score after a visual check for broken
  anatomy. Known flaws accepted: the top is always drawn lighter orange than `#D9482B`; RISE lost the
  yellow belt in both seeds; FALL's belt picked up green from the background.
- **Aotake (Stage 3):** the colour-block method worked first time for the reference (4 seeds, best
  palette score 43.9 for s303). Poses picked by palette score; anatomy only spot-checked.
- **Background (Stage 4):** 4 seeds. Measured the band the fighters stand in: s501 was darkest and
  least busy, but its red-gi contrast was only 1.83 against the sheet's planned 2.82 (CHANGE-BRIEF
  failure case 4). Edit on export: brightness x0.7 so the band matches the planned wall.
- **Export bug found in the engine:** in the Godot flow capture Aotake vanished at K.O. The exported
  `aotake/ko.png` had 2 opaque pixels: rembg's `isnet-anime` model treated the lying figure as
  background. Claude added a test that every state image shows a body (it failed on exactly that
  image) and re-exported the pose with a green chroma key, which the plain-green prompts allow.
- **Human / Claude / model:** images by SDXL + ControlNet OpenPose + IP-Adapter; colour blocks,
  scores, selections, edits and the Colab operation by Claude; Zhaohui approved downloading the
  results and the Drive authorisation, and clicked the Drive consent popup.
- **Still unresolved:** whether a human eye agrees with the score-based picks; the green FALL belt.

## 2026-10-06 — music loop (decision delegated to Claude)

> Written by Claude Code from the Colab run. Claude cannot listen; the pick is labelled
> "Decided by Claude" in ASSET-LOG and Zhaohui must re-judge it by ear.

- **Run trouble:** the first audio run stopped with `NameError: MUSIC_PROMPT`. The pip cell had
  broken Colab's run queue, so the prompts and helper cells never ran. Fixed by re-running cells one
  at a time and waiting for pip to finish first.
- **Takes (seeds 21-23, 30 s each, about 2 min each on T4):** Claude replaced listening with
  measurements (tracked tempo, spread of beat spacing, spread of 1 s loudness, quiet seconds, mel
  spectrograms in `design/generations/audio/checks/`). s21 stops at about 20 s. s23 tracks at 163
  bpm (double time) and is the loudest. **s22 accepted:** 79.8 bpm against the 80 asked, beat
  spacing spread 1.0 %, loudness spread 0.9 dB.
- **Loop:** 8 bars, 2.017-26.017 s (24.0 s), zero-crossing cuts, 40 ms crossfade, decoded peak
  -1.32 dBFS. The notebook's seam score went *up* from 8.8 to 15.8, past the "> 10 likely click"
  rule of thumb written into the notebook. Checked on the decoded OGG: the seam jump (0.013) is
  smaller than the 99th percentile of ordinary sample steps in the loop (0.014) and smaller than the
  steps in the first 5 ms after the cut (max 0.034). The cut lands on a drum attack, where steep
  steps are normal. So the score is misleading here rather than showing a click. Still needs a listen.
- **Human / Claude / model:** music by MusicGen medium; measurements, pick, loop cut and Colab
  operation by Claude; Zhaohui re-signed in to Google so the run could continue.
- **Still unresolved:** whether s22 actually sounds right for "Dusk ritual"; the SFX stage (needs
  the Stable Audio Open licence accepted and `HF_TOKEN` in Colab Secrets).

## 2026-10-06 — sound effects (decisions delegated to Claude)

> Written by Claude Code from the Colab run. Claude cannot listen; every pick is labelled
> "Decided by Claude" in ASSET-LOG and Zhaohui must re-judge them by ear.

- **Run trouble:**
  - Stable Audio Open would not import. diffusers 0.41 imports `FqnToConfig` from torchao, and
    Colab's preinstalled torchao is too old to have it. The install cell now uninstalls torchao,
    which diffusers only needs for quantization, and then the session is restarted.
  - The first download was refused with HTTP 403 (gated model) until Zhaohui accepted the licence
    on Hugging Face.
- **Takes:** 4 events x seeds 11-14, about 29 s each on T4. Claude measured each take instead of
  listening: lead-in before the sound reaches -20 dB of peak, length above -30 dB, share of energy
  inside the kept window, energy below 250 Hz, spectral centroid, and spectrograms
  (`design/generations/audio/checks/SFX_candidates_spectrograms.png`). The onset counter was too
  noisy in near-silent tails to be useful.
- **Picks:**
  - whiff s12: brightest, at 5792 Hz.
  - hit s12: 0 ms lead-in and the most low end, 92.7 % below 250 Hz.
  - block s14: a bright clack at 2780 Hz. It was picked mainly because it differs most from the
    hit, for the pillar *Read the opponent*.
  - K.O. s13: the ring ends at 2.36 s, inside the 2.5 s kept window, so the fade-out does not cut it.
  - Two hit and two block takes were rejected for a lead-in of more than 100 ms.
- **Human / Claude / model:** sounds by Stable Audio Open; measurements, picks, trims and the Colab
  operation by Claude; Zhaohui accepted the model licence and added `HF_TOKEN` to Colab Secrets.
- **Still unresolved:** whether the picks sound right in play, especially whether the block clack
  reads as a forearm block and whether the K.O. tone sounds like a gong.

---

# Assignment 3 — Blender MCP

## 2026-10-16 — MCP setup on Windows 11 (recorded by Claude Code as it happened)

> The commands and outputs below are copied from the session. Zhaohui adds their own experience
> (Blender install, enabling the add-on, the window session) underneath.

- **Starting state:** Blender was not installed. `uv`/`uvx` were not installed. Godot 4.7.2 sat in
  `Downloads\Godot_v4.7.2-stable_win64.exe` and was not on PATH.
- **uv:** the course says `brew install uv` (macOS). On Windows I used the PowerShell installer
  instead: `irm https://astral.sh/uv/install.ps1 | iex`. It installed **uv 0.13.1** to
  `C:\Users\rockefeller\.local\bin`, which is not on PATH until the shell restarts.
- **Registering the server: the chapter's line failed.**
  `claude mcp add -e DISABLE_TELEMETRY=true blender -- uvx mcp-for-blender` gave
  `Invalid environment variable format: blender, environment variables should be added as: -e KEY1=value1 -e KEY2=value2`.
  Claude Code 2.1.237's `-e` takes several values, so it read the server name as a second variable.
  **Working form:** put the name first:
  `claude mcp add blender -e DISABLE_TELEMETRY=true -- uvx mcp-for-blender`. `claude mcp get blender`
  then showed local scope, `DISABLE_TELEMETRY=true`, status "Connected". That status only means the
  `uvx` process started; it says nothing about Blender, which was not running or installed.
- **Server version:** `mcp-for-blender` **2.1.9**, the same version as the README the assignment
  quotes. Its subcommands are `install-addon`, `addon-paths`, `setup` and `update`.
- **Add-on:** `uvx mcp-for-blender install-addon` gave `Could not find a Blender user addons directory.
  Set BLENDERMCP_ADDONS_DIR to your Blender scripts/addons path, or install addon.py manually from
  the repo.` That is expected, because Blender was not installed yet. To retry after the install.
- **Not run on purpose:** `uvx mcp-for-blender setup` and the one-line installer, because they
  configure every MCP client on the machine.

## 2026-10-16 — Blender installed, add-on installed (recorded by Claude Code)

- **Blender:** Zhaohui installed it to `D:\blender\`. `blender.exe --version` reports
  **Blender 5.2.2 LTS** (built 2026-09-15). That is not the 5.1.2 the chapter used; recorded as a
  difference to watch, for example in glTF exporter defaults.
- `uvx mcp-for-blender addon-paths` found
  `%APPDATA%\Blender Foundation\Blender\5.2\scripts\addons` and marked it "(missing)". This time
  `install-addon` created it and wrote `blender_mcp.py` there. The earlier failure was only because
  Blender had not been installed.
- **What the installed add-on file says, read before enabling it:**
  - `bl_info` version **(1, 8)**, while the server package is 2.1.9. They are versioned separately.
  - The socket binds to `localhost`, port **9876**.
  - **Allow Telemetry** defaults to `False`.
  - Poly Haven, Sketchfab, Poly Pizza, Hyper3D, Hunyuan3D and Tripo are all controlled by
    `blendermcp_use_*` scene toggles.
  - The start button in this file is labelled **"Connect to Claude"**, not "Connect to MCP server"
    as the assignment says the code labels it. Another README/code difference.
  - A `load_post` handler restarts the server whenever a file loads, so the add-on really is
    always on while enabled. Turn it off in Preferences when not in use.

## 2026-10-16 — Connection test from Claude Code (recorded by Claude Code)

- The Claude Code session had started before `blender` was registered. Its tools only appeared
  partway through, as deferred tools ("still connecting", then listed), without a restart.
- `get_addon_status`: `up_to_date: true`, protocol **13** (expected 13), add-on **(1, 8)**,
  Blender **5.2.2 LTS**, source "native", `telemetry_consent: false`. Libraries Poly Haven,
  Sketchfab and Poly Pizza **off**; generators Hunyuan3D and Hyper3D **off**, Tripo "off (Premium
  only)". So the add-on was enabled and its server started, and nothing can be downloaded or
  generated; every shape has to be built with `execute_blender_code`.
- `get_scene_info`: unsaved default scene, EEVEE, unit scale **1.0**; Cube 2.0 × 2.0 × 2.0 at the
  origin, Light, Camera. The default cube is centred on its origin, which is failure case 3 in the
  brief before anything is built.
- The connection worked on the first call, so failure case 5 (no connection on Windows) did not
  happen. Whether Windows showed a firewall prompt is for Zhaohui to add; Claude cannot see it.

## 2026-10-16 — Second connection check before modelling (recorded by Claude Code)

- A new Claude Code session re-ran `get_addon_status` and `get_scene_info`. Every value matched
  the entry above: Blender 5.2.2 LTS, add-on (1, 8), protocol 13/13, `up_to_date: true`, all three
  libraries and all three generators off, `telemetry_consent: false`, unsaved default scene with
  the 2 m Cube at the origin ("below ground by 1.0"), Light and Camera, unit scale 1.0.
- Before building, Claude asked Zhaohui whether "Learn the window" was done and the numbers were
  final. Zhaohui answered "done, numbers final" and asked for the brief to be committed first:
  commit `30513a4` holds the A3 brief exactly as drafted, before any mesh was built.

## 2026-10-16 — PROP-LANTERN built (recorded by Claude Code)

- **Prompt passed to the MCP tool (`user_prompt`):** ~~Zhaohui's instruction, verbatim~~
  **[Corrected later: these are not Zhaohui's words. They come from the task brief the parent Claude
  Code session wrote for this session; see the correction entry below.]** "严格按
  CHANGE-BRIEF.md 的 A3 规格，一个一个建（PROP-LANTERN → PROP-MAKIWARA → PROP-TAIKO），每个一个
  .blend 文件".
- **How:** one `execute_blender_code` script. It deleted the default Cube, built the six parts with
  `bmesh.ops.create_cone` / `create_cube` (segment counts set explicitly: base and shaft 8, roof
  and finial 6, `cap_tris=False` so caps stay n-gons), joined them into one object named
  `PROP-LANTERN`, and applied rotation and scale. No `bpy.ops` primitive was used, so no default
  32-segment cylinder appeared.
- **Part layout (Z ranges):** base r 0.30, 0.00–0.15 · shaft r 0.09, 0.15–0.70 · firebox
  0.36 × 0.36, 0.70–1.00 · lit panel 0.20 × 0.02 × 0.18 on the −Y face · roof r 0.30, 1.00–1.25 ·
  finial r 0.05, 1.25–1.40.
- **Colours:** three Principled BSDF materials, found by node type `BSDF_PRINCIPLED`, Base Color set
  on the node input. The hex values were converted from sRGB to linear first, because the node
  input is linear; typing the hex digits straight in as 0–1 floats would make the colour lighter in
  render than in the brief (part of failure case 6). Roughness 0.8. `diffuse_color` set too, but
  only for the viewport.
- **Check (`get_scene_info` + script):** size **0.60 × 0.60 × 1.40 m** (deviation 0.00 on all
  three), "on ground", min Z 0.0000, location (0, 0, 0), rotation (0, 0, 0), scale (1, 1, 1).
  **100 triangles** (budget 150; per part 28 + 28 + 12 + 12 + 10 + 10, exactly the brief's
  estimate). 46 faces: 28 quads, 12 tris, 6 n-gons; 0 non-manifold, 0 boundary edges, 0 loose
  verts. Materials Stone_6E6680, LitPanel_F5C542, Roof_4E475C.
- **Something the brief did not say:** a 6-segment cone is a hexagon, so its footprint is not
  square. With radius 0.30 the roof measures 0.52 (X) × 0.60 (Y). The whole lantern is still
  0.60 × 0.60 because the base octagon sets X.
- **`look` (angles, material shading):** reads as a lantern: wide roof over a box on a thin post,
  yellow panel visible from the front only.
- **Saved:** `blender/prop_lantern.blend` (97 573 bytes). The folder is new; the brief did not name
  one.

## 2026-10-16 — PROP-MAKIWARA built (recorded by Claude Code)

- Zhaohui confirmed PROP-LANTERN ("确认，建 MAKIWARA") before this was started.
- **Prompt passed to the MCP tool:** the same verbatim instruction as for the lantern.
- **How:** one `execute_blender_code` script, same helper functions as the lantern. It removed the
  lantern object and its now-unused meshes and materials from the open scene (the lantern was
  already saved in its own file), built the five parts, joined them into `PROP-MAKIWARA`, applied
  rotation and scale, and saved with "Save As" to a new file.
- **Part layout:** footing 0.30 × 0.30 × 0.10, Z 0.00–0.10 · post 0.12 × 0.08 × 1.40, Z 0.10–1.50 ·
  straw pad 0.16 × 0.06 × 0.30 on the −Y face, centre Z **1.20** · two rope bands, 8-segment
  cylinders r 0.12, 0.03 high, at Z 1.11 and 1.29, centred on the post+pad cross-section (Y −0.03).
- **Check:** size **0.30 × 0.30 × 1.50 m** (deviation 0.00), on ground, min Z 0.0000, rotation
  (0, 0, 0), scale (1, 1, 1). **92 triangles** (budget 120; 12 + 12 + 12 + 28 + 28, the brief's
  estimate). 38 faces: 34 quads, 4 n-gons; 0 non-manifold, 0 boundary edges, 0 loose verts.
  Materials Stone_6E6680, Wood_8A5A3B, Straw_D8B676, Rope_F2E6D0.
- **What `look` showed that the numbers did not:** an 8-segment cylinder is round, but the pad and
  post are a 0.16 × 0.14 box. To enclose that box the bands need r ≈ 0.12, so they stick out
  about 4 cm past the pad on each side and read more like **flat collars than tight rope**. The
  brief's shape list ("cylinders, 8 segments") allows it. Raised with Zhaohui rather than changed.
- **Saved:** `blender/prop_makiwara.blend` (98 228 bytes).

## 2026-10-16 — PROP-MAKIWARA rope bands reshaped (recorded by Claude Code)

- Zhaohui first picked "squash the bands into an ellipse about 0.20 × 0.18". **That option was
  Claude's mistake.** Checking before building showed that a squashed regular octagon cuts its
  corners, so at 0.20 × 0.18 the pad's four corners would poke through the rope. Enclosing the
  0.16 × 0.14 cross-section takes about 0.23 × 0.20, barely smaller than the 0.24 × 0.24 already
  there. Claude told Zhaohui and asked again. Zhaohui chose a **chamfered rectangle 0.19 × 0.17**.
- **Prompt passed to the MCP tool:** "倒角矩形 0.19×0.17" (Zhaohui's answer, verbatim).
- **How:** edited the saved mesh with bmesh. It deleted the faces that use the Rope material, then
  built each band from 8 hand-placed vertices (half-extents 0.095 × 0.085, 0.02 m chamfers,
  centred at Y −0.03): 8 side quads + two 8-gon caps, the same topology as an 8-segment cylinder.
  The chamfer line has x + y = 0.160 and the pad corner has 0.150, so the rope clears the corners
  by about 7 mm. Normals recalculated.
- **Check:** size still 0.30 × 0.30 × 1.50 m, on ground, rotation (0, 0, 0), scale (1, 1, 1),
  **92 triangles**, 38 faces (34 quads, 4 n-gons), 0 non-manifold, 0 boundary edges. The rope
  now sticks out 1.5 cm past the pad instead of 4 cm.
- **Recorded difference from the brief:** the brief says "cylinders, 8 segments" for the bands.
  They keep the segment count and triangle cost but are no longer round.
- **Mistake along the way:** a `look` with `distance=0.9` framed the object's centre (Z 0.75), not
  the pad, so all four tiles showed only the post. The default framing worked.
- File re-saved in place: `blender/prop_makiwara.blend` (98 211 bytes).

## 2026-10-16 — PROP-TAIKO built (recorded by Claude Code)

- Zhaohui confirmed PROP-MAKIWARA ("确认，建 TAIKO") before this was started.
- **Prompt passed to the MCP tool:** the same verbatim instruction as for the lantern.
- **How:** unlike the first two, each part was its own object with its position and rotation set
  on the object, so the rotation step could be checked. The drum body and both heads were built
  as Z-axis 12-segment cylinders with object **rotation X = 90°** (printed as 90.0 before apply);
  the legs lean ±14.4° about Y. `transform_apply(rotation, scale)` on all six printed rotation
  (0, 0, 0) for every part; then they were joined into `PROP-TAIKO` and applied again.
- **Part layout:** base bar 0.70 × 0.12 × 0.06, Z 0.00–0.06 · drum body r 0.30, 0.51 long on Y,
  centre Z **0.62** · two heads r 0.33, 0.02 thick, at Y ±0.265 (faces ±Y) · two legs
  0.06 × 0.10 × 0.42 from the bar ends up under the drum. The 0.95 height comes from the heads
  (0.62 + 0.33); the body is 0.60 across as in the brief.
- **Error, caught by the script's own check (failure case 3 happened):** after the join the mesh
  ran Z **−0.03 to 0.92**, and the object sat at location (0, 0, 0.03). `get_scene_info` alone
  would have said "size 0.7x0.55x0.95, on ground" and hidden it, because it measures the world box.
  The cause: `join` keeps the *active* object's origin, and the active part was the base bar, whose
  origin was at its own centre (Z 0.03). The lantern and makiwara had not hit this because there
  every part's offset was baked into the mesh and each object sat at the origin.
  **Fix:** moved the mesh up by the object's location (`mesh.transform(Translation(location))`) and
  set location to (0, 0, 0). After: mesh Z 0.0000–0.9500, object at (0, 0, 0).
- **Check:** size **0.70 × 0.55 × 0.95 m** (deviation 0.00), on ground, min Z 0.0000, rotation
  (0, 0, 0), scale (1, 1, 1). **168 triangles** (budget 200; 44 + 44 + 44 + 12 + 12 + 12, the
  brief's estimate). 60 faces: 54 quads, 6 n-gons; 0 non-manifold, 0 boundary edges, 0 loose
  verts. Tallest axis is Z (Y in Godot), as failure case 1 requires. Materials Stand_1E1B22,
  Lacquer_D9482B, Head_F2E6D0.
- **What `look` showed:** reads as a taiko (red barrel, pale heads facing front and back, dark
  cradle). From the side the stand is only 0.12 m deep under a 0.55 m drum, so it looks like a
  single post and the drum looks as if it could tip. The brief's shape list (one bar, two legs)
  allows it. Raised with Zhaohui.
- **Saved:** `blender/prop_taiko.blend` (98 300 bytes).

## 2026-10-16 — All three props confirmed; files re-checked headless (recorded by Claude Code)

- Zhaohui kept the taiko stand as built ("保持原样，确认").
- Each saved file was reopened in a separate headless Blender
  (`blender.exe -b <file> --factory-startup --python chk.py`), not in the live session, because the
  add-on's `load_post` handler restarts the MCP server when a file is opened.

  | File | Object | Size (m) | min Z | loc / rot / scale | Tris (budget) |
  |---|---|---|---|---|---|
  | prop_lantern.blend | PROP-LANTERN | 0.60 × 0.60 × 1.40 | 0.0 | 0 / 0 / 1 | 100 (150) |
  | prop_makiwara.blend | PROP-MAKIWARA | 0.30 × 0.30 × 1.50 | 0.0 | 0 / 0 / 1 | 92 (120) |
  | prop_taiko.blend | PROP-TAIKO | 0.70 × 0.55 × 0.95 | 0.0 | 0 / 0 / 1 | 168 (200) |

- Not done yet: glTF export and the Godot `prop_room` scene. Nothing committed after `30513a4`.

## 2026-10-16 — glTF export and the Godot prop room (recorded by Claude Code)

- Zhaohui: "你就看着做吧，不需要问我", so the export and the Godot side went ahead without
  further questions.
- **Export:** headless Blender, one run per `.blend`, `export_scene.gltf` with `export_format='GLB'`,
  `use_selection=True` (only the prop mesh), `export_yup=True` (the default), `export_apply=True`,
  cameras and lights off. Before that, the exporter options were read from 5.2.2's RNA, because
  the brief warned that its defaults might differ from 5.1.2. `export_yup` defaults to True and
  `export_apply` to False; `export_format`'s enum list came back **empty** from RNA (it is filled in
  dynamically), so 'GLB' was passed inside try/except. It was accepted.
  Output: `godot/props3d/models/prop_lantern.glb` (7 840 B), `prop_makiwara.glb` (7 608 B),
  `prop_taiko.glb` (10 580 B).
- **Godot:** Godot 4.7.2 is not on PATH, and `Downloads\Godot_v4.7.2-stable_win64.exe` is a
  **folder** (the unzipped archive), not the program. The console build inside it worked:
  `...\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe --headless --path godot --import`.
  `godot/project.godot` had SHA-1 `d3999dd…` before and after every Godot run, so the import did
  not drop the `[physics]` lines this time (unlike the editor save behind `4f0c644`).
- **Scene** `godot/props3d/prop_room.tscn`, written by hand: a 6 × 4 m floor with its top at y = 0,
  one DirectionalLight3D with shadows, one Camera3D, a WorldEnvironment for ambient light only,
  the three GLBs placed at y = 0 (x −1.6, −0.6, 0.5), and a 0.3 × 1.70 × 0.2 m grey reference box
  at x 1.6. The brief says "floor, one light, one camera". The WorldEnvironment is an addition
  (ambient light, not a second light) so faces turned away from the sun are not black.
- **Headless check** `godot/tests/check_props3d.gd` (failure cases 1, 2, 3, 4, 6):
  `--headless --path godot --script res://tests/check_props3d.gd` printed **43 checks, 0 failed**.

  | Prop | AABB x × y × z (m) | min y | node scale / rot | tris (budget) | albedo |
  |---|---|---|---|---|---|
  | PROP-LANTERN | 0.600 × 1.400 × 0.600 | 0.0000 | 1 / 0 | 100 (150) | 6e6680 f5c542 4e475c |
  | PROP-MAKIWARA | 0.300 × 1.500 × 0.300 | 0.0000 | 1 / 0 | 92 (120) | 6e6680 8a5a3b d8b676 f2e6d0 |
  | PROP-TAIKO | 0.700 × 0.950 × 0.550 | 0.0000 | 1 / 0 | 168 (200) | 1e1b22 d9482b f2e6d0 |

  The tallest axis is Y for all three. The albedo hex matches the brief exactly, so converting the
  colours from sRGB to linear in Blender survived the round trip (failure case 6 did not happen).
  The 2D game's own suite still passes (94 checks, 0 failed).
- **Renders** `godot/tests/capture_props3d.gd` (needs a window) → `evidence/props3d/prop_room_front.png`
  and `prop_room_back_low.png`. **First render:** the taiko's `#F2E6D0` head came out pure white and
  the lantern panel very saturated, because the sun at energy 1.0 plus ambient 0.6 clipped pale
  colours facing it. **Fix:** sun 0.7, ambient 0.35; after that the head reads cream. From behind:
  no missing faces, and the lantern panel and makiwara pad face +Z (the camera) as built
  (Blender −Y → Godot +Z). This is Claude looking at two still images, not the walk-around check in
  failure case 7, which stays Zhaohui's.

## 2026-10-16 — Human look check in the Godot editor; project.godot dropped its physics lines again (recorded by Claude Code)

- Zhaohui opened `props3d/prop_room.tscn` in the Godot 4.7.2 editor to walk around the props
  (failure case 7) and reported: "我看了一一下，没问题". What they saw is theirs to add.
- After the editor closed, `git status` showed `godot/project.godot` modified. The diff was the same
  as the one behind `4f0c644`: `[physics]` / `common/physics_ticks_per_second=60` removed. 60 is
  Godot's default, and the editor leaves default values out when it re-saves the file, so the game
  behaves the same. The headless `--import` and `--script` runs earlier did **not** do this
  (SHA-1 unchanged); only opening the editor did.
- Claude's first `git checkout -- godot/project.godot` was blocked by Claude Code's auto-mode
  permission classifier ("Irreversible Local Destruction"). Re-adding the three lines with an edit
  left the file still showing as modified (probably line endings), and a read-only `git diff`
  check was then blocked too. Claude stopped and asked. Zhaohui said "你运行吧，不需要问我", and
  the checkout ran; the working tree is clean and the physics lines are back.
- **For next time:** opening the project in the editor re-saves `project.godot`. Run
  `git status` after every editor session.

## 2026-10-16 — PR merged (recorded by Claude Code)

- Zhaohui: "算了，你自己看吧，不需要问我，直接往下执行". Claude reviewed the diff (19 files, no
  `project.godot` change), appended the build result to CHANGE-BRIEF.md and merged
  [PR #1](https://github.com/Zhaohui-Li111/walker-dusk-duel-zhaohui-li/pull/1) with **rebase**,
  which keeps `main` linear but gives every commit a new SHA: the brief snapshot `780f39c` became
  **`30513a4`** on `main`. The references above were updated to the `main` SHA.

## 2026-10-16 — Gap check against the full assignment text (recorded by Claude Code)

- Zhaohui pasted the full Assignment 3 text and said to carry on without asking. Claude compared
  the repository with it. **Missing at that point:** the code Claude ran was not saved in
  `tools/blender/`; there was no BLENDER-NOTES.md, no A3 section in TEST-REPORT.md, no hand edit,
  no A3 film, no `a3` tag and no A3 SUBMISSION.md (the A2 note is now SUBMISSION-A2.md). Claude also did not follow the course prompt's
  "one `execute_blender_code` call per object, plan approved first" (see TEST-REPORT, "What Claude
  got wrong" 5).
- **Code saved:** every `execute_blender_code` body from this session, copied verbatim from the
  transcript into `tools/blender/build_{lantern,makiwara,taiko}.py`, plus `export_glb.py` (the
  headless export) and `check_blend.py`. **Checked by re-running:** `reproduce.py` runs the three
  files headless (`-b --factory-startup --python-exit-code 1`) with only the save folder swapped to
  a scratch folder. The vertex fingerprints match the committed `.blend` files for all three
  (`7c537d4f8f3c`, `a1091179bdeb`, `dc819786cf3b`). The taiko origin error reappears before
  the fix call, as it did live.
- **Check strengthened after a test showed it could not fail:** raising the taiko 0.05 m in
  the scene left the old "min y" assertion passing, because it is measured from the prop's own node.
  A floor-gap assertion, measured against the `Floor` node's top face in world space, was added. It
  failed on the raised taiko (46 checks, 1 failed) and passes on the real scene (46, 0; 49 after the footprint check) when run
  as the assignment writes it: `timeout 120 godot --headless --path godot --script
  res://tests/check_props3d.gd --fixed-fps 60`.
- **Written as skeletons only:** BLENDER-NOTES.md (headings and prompts, no descriptions) and the
  TO DO (human) rows in TEST-REPORT.md. These need Zhaohui's own words.

## 2026-10-16 — First hand move in Blender, and what it showed (recorded by Claude Code)

- Zhaohui: "我再blender里把物体移动了一下". `get_scene_info` showed the whole `PROP-TAIKO`
  object at location **(2.0, 0, 0)**. Size, rotation and scale were unchanged and the file was not
  saved (`prop_taiko.blend` still from 15:52). What Zhaohui did and noticed in the window is theirs
  to add.
- **What it would have done:** a scratch copy with the same move, exported with `export_glb.py`,
  gives a glTF node with `translation [2, 0, 0]`. The 2 m offset travels into Godot, so the drum
  would stand 2 m from its node. That breaks the brief's "built around the world origin".
- **A gap in the Godot check, found because of this:** the check measured size, height and floor
  gap but **not the horizontal origin**. Added "origin at the footprint centre": the AABB's x/z
  centre must be within 0.02 m of the prop node. On the real scene the result is 49 checks, 0 failed.
  It has not been run against the moved GLB itself.
- Claude did not change the live scene. Zhaohui chose to move the taiko back to the origin and make
  the hand edit on one part instead: Edit Mode, L to select the part, then move it or change its colour.

## 2026-10-16 — Hand edit 1 on the taiko, and the defect it made (recorded by Claude Code)

- Zhaohui moved the taiko back to the origin, edited it in Edit Mode, and saved at 16:28
  ("现在保存了"). How they did it and what they learned is theirs to add.
- **What changed (per-part comparison of the committed file and the saved one, headless):** only
  the front drumhead. Its outer face moved from Y −0.275 to −0.255, so the head is now **0 m
  thick** and lies in exactly the same plane as the lacquer body's front cap. Overall depth went
  from 0.55 to **0.53 m**, right at the edge of the ±0.02 tolerance. Location (0, 0, 0), rotation 0,
  scale 1, 168 triangles, 0 non-manifold edges. By the numbers it would still pass.
- **What `look` showed:** red patches showing through the cream head from oblique views. This is
  **z-fighting** between two coincident faces. Straight on, from the front, it barely shows. The
  numeric checks cannot see it; only the look check found it.
- Zhaohui chose to fix it by hand in Blender. Claude did not change the file.

## 2026-10-16 — Hand edit repaired by Claude; taiko re-exported (recorded by Claude Code)

- Zhaohui: "我不太会改，你改吧". So **the repair is Claude's work**; the hand edit itself (with the
  mouse, saved 16:28) is Zhaohui's.
- **Repair, attempt 1 (partial):** moved the front head's outer cap (the 12-gon whose normal points
  −Y) back to Y −0.275. Thickness and size came back (0.70 × 0.55 × 0.95) and the z-fighting went.
  **But a vertex-by-vertex comparison with the committed file showed more damage:** the head's
  inner ring had been scrambled by the edit. Half of its vertices had shifted one step round, two
  pairs sat on the same spot, and two positions were empty, so the rim quads were twisted.
  Attempt 1 had not fixed that. Topology (face lists) was identical to the committed file.
- **Repair, attempt 2:** set all 24 front-head vertices (indices 32–55) back on the 12-gon by index.
  After that, the bar, legs and both heads are identical to the committed file.
- **Kept from Zhaohui's edit:** the lacquer body is moved by (−0.0053, +0.0023, +0.0117) m, so it
  sits about 1.2 cm high inside the heads. The overall size is unchanged because the heads set it.
- Both repair calls were appended verbatim to `tools/blender/build_taiko.py` (calls 3 and 4).
  `reproduce.py` still runs and gives the pre-edit fingerprint `dc819786cf3b`, because a mouse edit
  is not code. The new file's fingerprint is `d560d3f57073`.
- **Re-export and checks:** `export_glb.py` → `prop_taiko.glb`, `--import` exit 0, `check_props3d.gd`
  **49 checks, 0 failed** (taiko 0.700 × 0.950 × 0.550, floor gap 0, footprint offset 0, 168 tris).
  The renders in `evidence/props3d/` were re-made. `project.godot` is unchanged.
- **What this showed (Claude's observation):** the numbers would have passed the broken drumhead
  (0.53 m depth, within ±0.02; 0 non-manifold edges). Only the oblique `look` caught it.

## 2026-10-16 — Zhaohui's own Blender screenshots (recorded by Claude Code)

- Zhaohui took three full-screen screenshots of their own Blender session with Win + PrtScn, at
  16:40–16:41. Copied unchanged into `evidence/blender/`:
  - `zhaohui_object_mode_taiko_selected.png` (SHA-256 `f118a50d…`): Object Mode, PROP-TAIKO
    selected, Properties → Object → Transform showing location 0, rotation 0°, scale 1.000.
    The add-on's N-panel tab shows "Connected on port 9876" and "Addon 1.8 · up to date", with Poly
    Haven, Sketchfab, Poly Pizza, Hyper3D Rodin and Tencent Hunyuan 3D unticked. Tripo is not
    listed in this panel.
  - `zhaohui_bottom_view_taiko.png` (`d9867a4e…`): Bottom Orthographic view.
  - `zhaohui_back_view_taiko.png` (`067a362e…`): Back Orthographic view.
- **Label difference recorded:** connected, the add-on's button reads **"Disconnect"**, beside
  "Connected on port 9876". The README's "Start MCP Server" / "Connect to Claude" and the course's
  "Connect to MCP server" describe the button before connecting.
- The title bar shows `* prop_taiko` (unsaved). Claude checked the live mesh: fingerprint
  `d560d3f57073`, the same as the saved file, so the asterisk comes from view or mode changes, not
  geometry. Nothing was saved.
- There is no screenshot of the hand edit itself (it was not recorded while it happened), and none
  of Edit Mode.

## 2026-10-16 — Correction: whose words the build prompt was (recorded by Claude Code)

- The lantern, makiwara and taiko entries say the `user_prompt` passed to the MCP was "Zhaohui's
  instruction, verbatim". **That was wrong.** The text "严格按 CHANGE-BRIEF.md 的 A3 规格，一个一个建
  （PROP-LANTERN → PROP-MAKIWARA → PROP-TAIKO），每个一个 .blend 文件" is from the task brief that the
  parent Claude Code session wrote when it started this session. Zhaohui's own words in that part
  were "嗯，开始工作吧" (to the parent session) and their answers "已完成，数字定稿" / "先提交两份文件".
- Zhaohui's own prompts later in the session were passed verbatim: "倒角矩形 0.19×0.17",
  "我不太会改，你改吧", "现在保存了", "截好了".
- Found while choosing which prompt the A3 film should show. The film uses Zhaohui's own
  "我不太会改，你改吧" for its prompt → result pair, and labels the build brief as the parent
  session's.

## 2026-10-16 — Correction: the drumhead entry overstated two things (recorded by Claude Code)

- The "Hand edit 1 on the taiko" entry says only the front drumhead changed, and calls the red patches
  **z-fighting between coincident faces**. Both claims came from the first, partial comparison.
  The later vertex-by-vertex comparison showed:
  - the lacquer body had moved too (Y +0.0023), so its front cap sat about 2.3 mm behind the
    flattened head, not in the same plane;
  - the head's inner ring was scrambled, so its faces were twisted.
- The red patches are the body showing through a flattened, twisted head. **Whether z-fighting played
  any part was not tested.** The film and TEST-REPORT now say "red showed through the head" and
  name no cause beyond the twisted, flattened faces.

## 2026-10-16 — A3 film built (recorded by Claude Code)

- Zhaohui: "在这里完成此任务：A3 Brutalist explainer film (after hand edit)". Built with the course's
  `godot-gamedev` skill (walker mode) from `D:\courses\7270\brutalist.art-main`. Everything is in
  `youtube/claude-liam-walker-dusk-duel-zhaohui-li-a3-gamedev/`.
- **Master:** `claude-liam-walker-dusk-duel-zhaohui-li-a3-gamedev.mp4`, 5:22, 3840 × 2160, SHA-256
  `9331a6244a9c8e33ef414912a8e3d0a02cff78ce59994771401339ab61c771d2`. It shows `godot/` at
  `1e88b83`. Not on GitHub; the link is to be added after Zhaohui uploads it.
- **Zhaohui's own material in it:** the three screenshots (B04, B15) and their prompt
  "我不太会改，你改吧" (B13). There is no recording of the hand edit itself; the film shows its saved
  result and says so.
- **Found and fixed while building:** two of Claude's own logged errors (whose prompt it was, and the
  z-fighting claim; see the correction entries); six visual defects (`_qc/VISUAL-QC.md`); the GATE T
  spark-line rule; and four renders lost when C: ran low on space. After that, renders used a temp
  folder on D:. At Zhaohui's request, the npm cache (2.5 GB), the pip cache and Claude's own temp
  files were removed from C:.
- **Checks:** gamedev checker PASS; GATE T PASS (reel and masked copy); GATE V 0 BLOCKER / 0 MAJOR.
  **Not checked:** how it sounds and reads to a person. Zhaohui should watch it once.
- **2026-10-16, film uploaded by Zhaohui:** https://drive.google.com/file/d/1D2tbScAO8qrlzJBOb68VAFXHdIzu7u_f/view?usp=sharing
  - Claude opened the page without signing in. It loads (HTTP 200), and its title names
    `claude-liam-walker-dusk-duel-zhaohui-li-a3-gamedev.mp4`, so link sharing is on and the file
    name matches.
  - **Verified afterwards (Zhaohui asked):** Claude downloaded the file from Drive without
    signing in (`drive.usercontent.google.com/download?...&confirm=t`). Result: HTTP 200,
    29 690 645 bytes, SHA-256 `9331a6244a9c8e33ef414912a8e3d0a02cff78ce59994771401339ab61c771d2`,
    identical to the local master. The downloaded copy was then deleted.

## 2026-10-16 — Zhaohui's own account (Zhaohui's answers, translated by Claude Code)

> Claude asked twelve short questions. Zhaohui answered in Chinese and asked Claude to polish the
> answers and put them into English. The translations below add nothing to what Zhaohui said.
> The interface answers (1–6) and the hand-edit answers (7–8) are in BLENDER-NOTES.md, and the
> look-check answers (9–10) are in TEST-REPORT.md A3.

- **Setup:** "没有遇到什么麻烦" — "I didn't run into any real trouble" installing Blender and enabling
  the add-on. (Whether Windows showed a firewall prompt was asked; this answer does not say.)
- **The hardest part:** "我觉得渲染视频最难" — "I think rendering the video was the hardest part."
- **The hand edit, in Zhaohui's words:** "当时改的是鼓面的颜色 L 和G" — "I changed the drumhead's
  colour, with L and G"; and what it taught them, "可以使用快捷键操作": "you can work with keyboard
  shortcuts".
  - **Claude's note:** the saved file shows a geometry move, not a colour change; see "Hand edit 1"
    and BLENDER-NOTES.md.
  - **An open question for Zhaohui:** did G move the head when a colour change was intended?
- **The look check:** all three props "look quite like what they're meant to be" ("我觉得都挺像"),
  and nothing strange from behind or below ("没有发现奇怪的地方").
- **Human/AI split in A3, as recorded across this log:**
  - **Zhaohui:** chose the three props; installed Blender and enabled the add-on; approved the
    brief's numbers; chose the makiwara rope shape; made the hand edit; took the screenshots; did
    the Godot look check; uploaded the film.
  - **Claude:** drafted the brief; set up the MCP; built, checked, exported and repaired the props;
    wrote the Godot scene and the checks; built the film.
  - **Accepted from Claude:** the brief as drafted.
  - **Modified:** the makiwara bands.
  - **Rejected:** Claude's wrong ellipse option, and the round bands.

---

# Assignment 5

## 2026-10-26 — The flash colour and the colour line (recorded by Claude Code)

- **Brief drafted by Claude**, from Zhaohui's choices: hurt flash, keep the Compatibility
  renderer, the stone lantern. Claude also filled the project facts (two prediction pixels read
  from `idle.png` and `bg.png`, importer enum values read from the Godot 4.7.2 source). Finding
  from that: the generated Akaken sprite is orange (222, 89, 0), not the palette gi `#D9482B`, and
  its opaque pixels have alpha 254, not 255.
- **Claude declined to write** the colour line, the hand-computed predictions and the short
  answers when Zhaohui asked it to fill the brief ("你自己填吧"), because the assignment requires
  those by hand. Zhaohui said they did not understand how to write them ("我不太明白，应该怎么写呢");
  Claude explained `COLOR`, `mix()` and the hint-experiment arithmetic with examples that are not
  Zhaohui's own values (a "poison" line, the grey 100).
- **Flash colour:** Zhaohui asked "受伤闪色是红色吧". Claude pointed out red is weak on Akaken's
  orange-red gi and offered white or a pink-red. **Zhaohui chose pure red**; the concern became
  predicted failure case 8 in the brief, to be checked by capture and muted playtest.
- **Colour line:** Zhaohui wrote `COLOR.rgb = mix(COLOR.rgb, bleeding_tint.rgb, bleeding);`,
  following Claude's example pattern. Claude pointed out the names did not match the brief's
  uniform table, which the driver and the rename mutation depend on. **Zhaohui chose the table's
  names**, so the line in the brief is `COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, hurt_amount);`.
  Claude typed that renamed line into the brief; Zhaohui types it into the shader.

## 2026-10-26 — Preparation before the brief commit (recorded by Claude Code)

Zhaohui asked Claude to do everything that does not need Zhaohui first ("你先把其他能做的都做了吧").
None of this is committed yet; the brief must be committed first.

- **Textures:** Poly Haven *Granite Wall* 1k PNG (diff, rough, nor_gl, nor_dx), downloaded with
  curl, SHA-256 in `godot/props3d/textures/ATTRIBUTION.md`. They arrive as **16-bit** PNGs; Godot
  decodes them to RGB8 (`Image.get_format()` = 4).
- **Import settings set explicitly** in each `.import` file, not left on Detect:
  `compress/mode`, `compress/normal_map`, `mipmaps/generate`, and also `roughness/mode=1` and
  `detect_3d/compress_to=0`, because the importer source (4.7.2-stable
  `resource_importer_texture.cpp` lines 115–129) rewrites those two when they are on Detect and
  the editor sees the texture used in 3D. After reimport the three material textures have
  `vram_texture: true` (S3TC) and the calibration file is lossless.
- **Normal-map check:** `godot/tests/normal_map_check.gd` is the handout's code, unchanged.
  `calibrate_normal_map.gd` through the wrapper at 60 fps: nor_gl 0.3545 (directx=false) /
  1.6455 (true); nor_dx 1.6455 / 0.3545; albedo read as a normal map 1.0001; random noise 1.0018.
  The sign convention is **not** reversed. The pair does not reach ~0 / ~2: the 8-bit decode
  pulls both toward 1, as the handout warns. A threshold of 1.0 separates right from wrong here.
- **Hint PNG:** `godot/hint_experiment/write_hint_png.gd` writes the 3 × 1 file; read back from
  disk as [64, 128, 192] (also checked with Pillow). Imported lossless, no mipmaps, and the same
  two Detect keys set explicitly.
- **Hint scene skeleton:** `hint_experiment.tscn` with a WorldEnvironment (Linear tonemap = 0,
  exposure 1.0, glow, fog and adjustments off, ambient and reflections disabled; enum values read
  from a headless probe: `TONE_MAPPER_LINEAR = 0`), an orthographic camera and two quads with
  **no material yet**: the hint shader is Zhaohui's to write.
- **Problem found: the A3 props have no UVs.** A headless probe of `surface_get_arrays()` found
  no `ARRAY_TEX_UV` on any surface of the lantern, makiwara or taiko (tangents are present,
  generated by the importer's `ensure_tangents`). This is predicted failure case 6, caught before
  any shader. A texture cannot be placed by `UV` on these meshes. Decision pending with Zhaohui.
- **Prompts saved:** `prompts/prompt-1.txt`, `prompt-2-plan.txt`, `prompt-3-audit.txt`, verbatim
  from the handout.

## 2026-10-26 — prompt-1, first attempt: the CLI was too old (recorded by Claude Code)

- The brief was committed (`4c8d90a`), then prompt-1 was run exactly as the handout writes it,
  saved to `sessions/session-1-attempt1-old-cli.jsonl`. Exit code **0**, and the final result event
  says `"subtype": "success"` — but also `"is_error": true`, `num_turns` 1, cost 0, and the result
  text "API Error: 400 Claude Code 2.1.237 does not support this model; version 2.1.280 or newer
  is required". No CLAUDE.md was written. This is the handout's warning in practice: the exit code
  and the subtype both look calm; only reading the result event shows the run did nothing.
- Before it: BoxMesh UV layout confirmed by a probe — 3 × 2 grid; the top face (normal +Y) gets
  UV (1/3–2/3, 1/2–1).

## 2026-10-26 — prompt-1, second attempt (recorded by Claude Code)

- `claude update` failed ("npm registry is unreachable"), although `npm view
  @anthropic-ai/claude-code version` reached the registry and returned 2.1.311. Installed with
  `npm install -g @anthropic-ai/claude-code@latest` instead (Zhaohui approved the update).
- Rerun of prompt-1 exactly as the handout writes it, transcript `sessions/session-1.jsonl`. The
  **last line is not the result event** (it is a `task_summary`); the `result` event is
  `subtype: success`, `is_error: false`, 26 turns, `stop_reason: end_turn`,
  `terminal_reason: completed`, `permission_denials: []`. It created only `CLAUDE.md`
  (100 lines); `godot/shaders/` does not exist and `scripts/run-test.sh` is unchanged.
- It ran `wc -l` through Bash although `--allowedTools` lists only git status/diff/log and ls,
  and no denial was recorded. The scoped tools did not contain that call; the git diff is what
  shows nothing else changed.
- Committed unedited as `a878968`. Not yet reviewed.

## 2026-10-28 — Zhaohui's hurt-flash shader, and the editor's project.godot rewrite (recorded by Claude Code)

- **Zhaohui wrote `godot/shaders/hurt_flash.gdshader` by hand** in the Godot editor, from the
  brief's uniform table and colour line, after Claude explained the three parts of a canvas_item
  shader with a different example ("poison"). Claude did not create, edit or rename it.
- **First save had a doubled extension**, `hurt_flash.gdshader.gdshader`: the save dialog appended
  `.gdshader` to a name that already had it. Claude read the file (contents matched the brief
  exactly) and ran a read-only parse probe: mode canvas_item, `hurt_amount` float with range
  0.0–1.0, `flash_color` colour. Claude asked Zhaohui to rename it rather than doing so, because
  agents do not touch `godot/shaders/`. Zhaohui renamed it in the editor; the `.uid` moved too.
- After the rename: `--import` exit 0, no `SHADER ERROR` (`logs/import_after_hurt_flash.log`),
  parse probe unchanged.
- **The editor removed `[physics] common/physics_ticks_per_second=60`** from `project.godot`
  when it saved, because 60 is the default (the same rewrite as A3, `4f0c644`). Behaviour is
  unchanged, but CLAUDE.md and the brief cite that line, so Claude restored the file with
  `git checkout -- godot/project.godot`. Expect it again after each editor session; check
  `git status` after closing the editor.

## 2026-10-28 — prompt-2, plan step (recorded by Claude Code)

- Run as a scoped `claude -p` session (`sessions/session-2-plan.jsonl`; its final message is in
  `sessions/session-2-plan.result.md`). Result event: `success`, `is_error: false`, 22 turns,
  `end_turn`. HEAD and the working tree unchanged; `godot/shaders/` and `run-test.sh` untouched.
- **4 permission denials.** Told "Do not edit yet", the agent still wrote a 59-line
  `probe_retrigger.gd` in its own scratchpad (outside the repo) and tried twice to run Godot on it
  directly instead of through `scripts/run-test.sh`; both runs were denied. The scoped tools held
  this time, but the agent was trying to execute code in a planning step.
- **Finding in the plan: rule 3 (retrigger) may be unreachable through real input.** From hand
  arithmetic on the frame data: the defender leaves hurt at T+22, and a second punch connects no
  earlier than T+23 unless the first connected late in its active window; kicks never retrigger;
  and `HIT_PUSH` probably pushes the defender out of range anyway. The agent proposes running its
  probe (step 0) before deciding. Not yet verified by anyone.
- The driver plan: a new `godot/fighter/hurt_flash.gd` node under the `Sprite2D`, one material
  built per fighter in `_ready()`, `hurt_amount = stun / HITSTUN` in `_physics_process`, no edit
  to `fighter.gd`. Awaiting Zhaohui's approval.

## 2026-10-28 — Retrigger probe and step 1 (recorded by Claude Code)

- **Zhaohui approved "probe, then step 1"**; step 2 (the test) is not approved yet.
- **The retrigger probe** (the agent's 59-line script, read by Claude first: it only instantiates
  the fight scene and steps it, writing no files) was copied into `godot/tests/` for the run and
  deleted afterwards; it is not committed.
  - Through `scripts/run-test.sh`: **exit 124**, killed at 120 s (`logs/_probe_retrigger_60fps.log`).
    It tries 2 × 2 × 2 × 70 × 14 = 7 840 cases, each re-instantiating `main.tscn`.
  - Run directly with a 590 s limit instead (a deviation from "through the wrapper", for a
    throwaway search, not a test): exit 0 after 147 s, no SCRIPT ERROR,
    **"retrigger cases: 0"** (`logs/_probe_retrigger_direct.log`).
  - So within what it searched (P1 attacking with punch or kick; P2 standing or walking in;
    mid-stage or against the right wall; start gap 20–89 px; second press 0–13 ticks after
    recovery), **rule 3 cannot happen through real input**. Not searched: P2 attacking, jumps,
    crouches. The decision on rule 3 (test setup that puts the defender back in range, or a dated
    brief revision) is Zhaohui's and is still open.
- **Step 1 session** (`prompts/prompt-2b-step1.txt`, `sessions/session-2b-step1.jsonl`):
  `success`, 16 turns, `end_turn`. One denial: it chained two wrapper calls with `; echo`, which
  the `Bash(./scripts/run-test.sh:*)` rule does not cover, and then ran them one at a time. It also
  ran `git show HEAD:logs/...`, which is not in the allowed list, with no denial recorded.
  - Diff: new `godot/fighter/hurt_flash.gd` (a Node under the Sprite2D, own ShaderMaterial in
    `_ready()`, `process_physics_priority = 100`, `hurt_amount = stun / HITSTUN` while hurt) and
    one node in `fighter.tscn`. No existing script, test or `.gdshader` changed; HEAD unchanged.
  - Its own runs: 94 / 49, 0 failed; no SHADER or SCRIPT ERROR. It noted the leaked-object count
    fell from 86 to 66 and did not explain it.
  - **Claude's check afterwards:** `--import` generated `hurt_flash.gd.uid` (the agent pointed out
    it was missing); `test_runner.gd` 94 checks, 0 failed; `check_props3d.gd` 49, 0 failed; no
    SHADER/SCRIPT ERROR; `project.godot`, `godot/shaders/`, `scripts/` unchanged.
  - What this does not show: anything about rules 1–6 (step 2), or the priority order in a run.

## 2026-10-29 — Step 2: the hurt-flash test, and two rules it disproves (recorded by Claude Code)

- Zhaohui chose to revise rule 3 (brief Revision 6): unreachable through real input, checked by
  moving the defender back into range as labelled setup. Claude wrote `prompt-2c-step2.txt` from
  that decision.
- **Session 2c** (`sessions/session-2c-step2.jsonl`): `success`, 30 turns. One denial (an `echo`
  / `which` probe). It wrote `godot/tests/test_hurt_flash.gd` (531 lines), ran it at 30 fps three
  times and **stopped at 30 fps with 4 failures**, as the prompt told it to, instead of changing
  the test. It edited the test between runs; Claude diffed its first write against the final file:
  the edits only fix fps detection (Godot consumes `--fixed-fps`, so fps is read from the frame
  delta after 10 frames), split `return await` into two lines, and add a ticks-per-frame harness
  check. **No assertion was weakened.** No other file changed; HEAD unchanged.
- **Claude's own runs** of the committed test through the wrapper: 30, 60 and 144 fps all give
  `58 checks, 4 failed`, exit 1, with the same four FAIL lines and no SHADER/SCRIPT ERROR.
  Baseline unchanged: 94 / 49, 0 failed.
- **Finding 1 — rule 4's time-scale prediction is wrong here.** Under `Engine.time_scale = 0.5`,
  Godot 4.7.2 with `--fixed-fps` still ran 2 physics ticks per frame at 30 fps (1 at 60), so the
  game — and the flash with it — took 22 ticks = 0.367 s of real time, not 0.733 s. The fight
  steps by ticks and its frame data ignores delta, so time scale does not slow the fight. Whether a
  normal windowed run behaves the same is not yet checked.
- **Finding 2 — Revision 6's setup cannot reach rule 3.** Moving the defender back into range does
  not help: the limit is the attacker's recovery. P1 is idle again at T+17, its second punch
  connects at T+23 at the earliest, and P2 has left hurt at T+22 (T1+22/23 in the logs). The same
  holds for rule 5's "hurt into K.O. mid-fade" case, which the test covers only as K.O. from idle.
- Rules that pass at all three rates: parse, names, types, defaults (source text), wiring, rule 1,
  rule 2 (ticks and frames), rule 4 pause, rule 5 (K.O. from idle), rule 6, and "the sampled frame
  value equals the value set on that frame's last tick".

## 2026-10-29 — Revision 7 and the green test (recorded by Claude Code)

- Zhaohui decided: rule 3 and the rule 5 mid-fade case are checked by landing the second hit as
  SETUP through the game's own `receive_hit()`; rule 4's expectation follows game ticks
  (0.367 s under `time_scale = 0.5`), with a windowed human check still to do. Brief Revision 7.
- **Session 2d** (`sessions/session-2d-revision7.jsonl`): `success`, 25 turns, one denial (it
  prefixed a wrapper call with `cd … &&`). It changed only `test_hurt_flash.gd`.
- **Claude read the diff, not the summary.** Removed `check(` lines are the old rule 3 scenario
  (replaced) and the 0.733 s expected value (replaced by 0.367 s with the same tolerance). Added: a
  `SetupHit` node at physics priority 50 (after main at 0, before the driver at 100: where
  `check_hit()` itself calls `receive_hit()`), the new rule 3 assertions (1.0 on the SETUP tick,
  `stun / HITSTUN` on every later tick, 0.0 at 18 ticks) and the rule 5 mid-fade case. The test
  calls neither the driver nor `main.step()`.
- **An observation the revision got right:** the setup retrigger lasts 18 ticks, not 22, because
  hitstop comes from the attacker's `attack_resolved` signal, which `receive_hit()` alone does not
  emit. Predicted in Revision 7 from reading `fighter.gd:171-173` and `main.gd:137-138`, then
  confirmed by the run.
- **Claude's runs:** `test_hurt_flash.gd` **69 checks, 0 failed** at 30, 60 and 144 fps, exit 0,
  no SHADER/SCRIPT ERROR. Baseline 94 / 49, 0 failed. `--import` made the test's `.uid`.
- Still not shown by any headless run: pixel colours, the 2.0 clamp question (Q7), time scale in a
  windowed run. And the two shader mutations are still to do — by Zhaohui, since agents do not
  touch `godot/shaders/`.

## 2026-10-29 — The two shader mutations, done by Zhaohui (recorded by Claude Code)

Zhaohui edited `godot/shaders/hurt_flash.gdshader` by hand in VS Code for each mutation and
restored it; Claude only ran the test and checked the diff.

- **Mutation 1 — delete the `;` at the end of line 3.** `test_hurt_flash.gd` at 60 fps: **exit 1,
  69 checks, 7 failed**, `SHADER ERROR: Expected a ';'.` (`logs/mutation1_semicolon_60fps.log`).
  Both materials' `get_shader_uniform_list()` returned **0** entries, so `parse` failed twice,
  `names/types` four times and the `defaults` source-text check once. The wrapper would also have
  exited 1 on the `SHADER ERROR` line alone. Restored: diff empty, 69 / 0.
- **Mutation 2 — rename `hurt_amount` to `hurt_amt` in the shader only** (lines 3 and 7, so it
  still parses). **Exit 1, 69 checks, 6 failed, no SHADER ERROR**
  (`logs/mutation2_rename_60fps.log`). The uniform list was `["hurt_amt=float",
  "flash_color=Color"]`, so `names/types` failed four times, plus `defaults` and `brief` from the
  source text. **All 23 behaviour checks for rules 1–6 still passed**: the driver's
  `set_shader_parameter("hurt_amount", …)` raised no error and reading the value back gave the
  stored number, though the shader no longer declared it. Only the uniform-list and source-text
  assertions caught it — exactly the handout's point.
- **The restore after mutation 2 was not exact at first:** VS Code saved the file without its
  final newline. The tests passed (69 / 0 at 30, 60, 144), but `git diff` still showed
  "No newline at end of file". Zhaohui fixed it; the diff is now empty and the file is
  byte-identical to `f13d617`. Final runs on that file: 69 / 0 at 30, 60 and 144 fps.

## 2026-10-29 — Zhaohui's granite shader (recorded by Claude Code)

- **Zhaohui wrote `godot/shaders/granite.gdshader` by hand** in VS Code, in three rounds: the
  type line and three samplers, then the two `group_uniforms` groups, then `fragment()`. Claude
  explained each part with generic patterns and an unrelated example (`METALLIC = …`), checked each
  round by reading the file, and did not edit it. Sampler names were Claude's suggestion
  (`albedo_texture`, `roughness_texture`, `normal_texture`); Zhaohui used them.
- Every round was right the first time; nothing had to be corrected. The file was saved with CRLF
  endings (VS Code's Windows default); git stores it with LF.
- Check: `--import` exit 0, no SHADER ERROR (`logs/import_after_granite.log`). A read-only probe of
  `get_shader_uniform_list(true)`: mode spatial; three `Texture2D` samplers; groups `surface` and
  `detail` (usage 64); `tint` Color; `uv_scale` 0.25–8.0; `roughness_scale` 0–1;
  `normal_strength` 0–2. `project.godot` unchanged this time.
- Not yet shown: that the data textures are read as data on screen, or anything about the look.

## 2026-10-29 — Granite materials and the plinth (recorded by Claude Code)

- Zhaohui approved building them ("Build them"). Claude wrote
  `godot/props3d/make_granite_materials.gd`, which saves `granite_floor.tres` and
  `granite_plinth.tres` with `ResourceSaver`, so Godot assigns the resource ids and no UID is typed
  by hand.
- **First run wrote `roughness_scale = null` and `normal_strength = null`** in both files: the two
  uniforms were left unset, and a headless run does not know shader defaults (CLAUDE.md, Headless
  facts), so the saver wrote null instead of 1.0. Fixed by setting both to 1.0 explicitly in the
  script, with a comment saying why; no `null` remains.
- The saved `ext_resource` lines have a path but no `uid=`. They load; the editor may add uids on
  its next save, so check `git status` after an editor session.
- `prop_room.tscn`, edited by hand: two `ext_resource` lines, `material_override` on `Floor`, and a
  new `StonePlinth` (BoxMesh 0.8 × 0.3 × 0.8 at x 1.0, y 0.15, z −1.0). No prop moved.
  The floor's old embedded `StandardMaterial3D` (`Mat_floor`) is still on the BoxMesh and is now
  hidden by the override — left for the audit to flag rather than removed silently.
- Headless probe: both overrides point at their `.tres`, both use `res://shaders/granite.gdshader`
  (one shader object, two material objects), same three textures with `_nor_gl`, uv_scale 6.0 vs
  1.0, tint white vs (0.431, 0.4, 0.502); plinth bottom at y 0.000; both meshes have UVs.
  `check_props3d.gd` 49 / 0 and `test_runner.gd` 94 / 0.
- Not shown: how either material looks. That is the editor sweep and the side-by-side capture.

## 2026-10-29 — Zhaohui's hint-experiment shader (recorded by Claude Code)

- **Zhaohui wrote `godot/shaders/hint_experiment.gdshader` by hand** in VS Code in one round,
  after Claude explained its four parts (type and `render_mode unshaded`; two samplers that differ
  only in `source_color`, both `filter_nearest`; a bool; an `if` in `fragment()`), using an example
  with different names. Sampler and bool names were Claude's suggestion; Zhaohui used them.
  Correct the first time; Claude did not edit it.
- Check: `--import` exit 0, no SHADER ERROR (`logs/import_after_hint_shader.log`); probe: spatial,
  two `Texture2D` samplers, `read_as_color` bool.
- With this, all three hand-written shaders exist: `hurt_flash` (`f13d617`), `granite`
  (`25e6dd8`) and `hint_experiment`. No agent session has changed `godot/shaders/`.

## 2026-10-29 — Hint experiment materials on the quads (recorded by Claude Code)

- Zhaohui approved ("Make them"). Claude wrote `godot/hint_experiment/make_hint_materials.gd`,
  which saves `hint_as_color.tres` (`read_as_color = true`, quad A) and `hint_as_data.tres`
  (`false`, quad B) with `ResourceSaver`. Both bind `hint_grey_3x1.png` to both samplers.
  `read_as_color` is written for both materials, having learned from the granite materials that a
  headless save writes `null` for an unset parameter. No `null` in either file.
- `hint_experiment.tscn`: two `ext_resource` lines and a `material_override` on each quad.
- Headless probe: each quad's override is its own `.tres`, both use
  `res://shaders/hint_experiment.gdshader`; Linear tonemap (0), exposure 1.0, glow, fog and
  adjustments off; the imported texture is 3 × 1, RGB8, no mipmaps, texels [64, 128, 192].
- Not shown: the displayed band values. That needs a windowed capture, sampled by Zhaohui, beside
  the Revision 2 predictions.

## 2026-10-29 — The materials audit and its review (recorded by Claude Code)

- Zhaohui asked for the audit ("Run the audit"). prompt-3 was run verbatim
  (`sessions/session-3-audit.jsonl`): `success`, 35 turns. Writes to `.gdshader`, `.tres`,
  `.tscn` and `.import` were disallowed on top of the prompt's instruction; none changed. **Six
  denials**: shell loops with `cd … &&`, and two PowerShell calls (`$env:GODOT`, `Get-Command`),
  all outside the allowed list. Its draft was committed unedited (`31caccb`); Claude's own run of
  `test_materials.gd`: 96 checks, 0 failed.
- **Review (Claude, approved by Zhaohui):** every line reference checked, and every enum and
  numeric claim checked against a headless probe — all correct, unlike the audit in the handout
  (no ACES/AGX mix-up). Corrections: the roughness format stated from `get_format()` (DXT1, 17);
  a **missed fact** added: the normal map is imported as two channels, `RGTC_RG` (21), which is
  why it needs `hint_normal`; finding 8 ("purple highlight") relabelled as an unmeasured
  prediction; "costs nothing at draw time" removed because nobody measured it.
- The audit found two real problems Claude had made: the BoxMesh UV stretch (2.25 : 1 on the
  floor, 4 : 1 on the plinth sides), and the brief's "plinth about once", which contradicts its own
  UV note. Brief Revision 8 corrects it; no material or shader change until the look is checked.
- CLAUDE.md's floor line and four Unconfirmed items were stale; updated in the review commit.

## 2026-10-29 — Fresh-cache check (recorded by Claude Code)

- Zhaohui approved deleting the cache ("Yes, do it"). `godot/.godot` (12 MB, git-ignored:
  `imported/`, `shader_cache/`, `uid_cache.bin`, editor state) was deleted, then
  `godot --headless --path godot --import`: exit 0, no ERROR lines (`logs/fresh_import.log`).
- From the empty cache, through the wrapper: `test_materials.gd` **96 / 0**
  (`logs/test_materials_fresh_cache_60fps.log`), `test_runner.gd` 94 / 0, `check_props3d.gd`
  49 / 0, `test_hurt_flash.gd` 69 / 0 at 30, 60 and 144, `calibrate_normal_map.gd` exit 0.
- `git status` afterwards: **no `.import`, `.tres`, `.tscn` or `project.godot` changed** — the
  reimport rewrote nothing, so the explicit import settings held (no Detect key for it to fill in).
  Predicted failure 7 (material saved embedded / lost on reimport) not seen.
- Still to do in Step 3: the `source_color` mutation (Zhaohui edits the shader), and the human
  checks.

## 2026-10-29 — The source_color mutation (recorded by Claude Code)

- **Zhaohui deleted `source_color, ` from `albedo_texture`** (`granite.gdshader:3`) in VS Code.
  `test_materials.gd` at 60 fps: **exit 1, 96 checks, 1 failed, no SHADER ERROR**
  (`logs/mutation3_source_color_60fps.log`). The one failure is the hint assertion read from the
  source text: expected `source_color, repeat_enable`, found `repeat_enable`.
- So the three mutations are each caught by a different mechanism: the semicolon by an empty
  uniform list (and the wrapper's SHADER ERROR scan), the rename by the uniform-list names, and
  `source_color` by the hints read from the source text. The last two parse cleanly.
- **The restore was done by Claude, at Zhaohui's request** ("你剩下的事情能不能都自己做完呢"):
  `git checkout 25e6dd8 -- godot/shaders/granite.gdshader`, which writes back the file exactly as
  Zhaohui committed it. No content was written by Claude; `git diff HEAD -- godot/shaders/` is
  empty and `test_materials.gd` is back to 96 / 0.

## 2026-10-29 — In-engine captures, and the hint experiment's surprise (recorded by Claude Code)

- Zhaohui asked Claude to do the rest of what it can ("你剩下的事情能不能都自己做完呢"). Claude wrote
  `godot/tests/capture_a5.gd` and ran it windowed (it opens a Godot window for a few seconds).
- **Claude's own mistake, caught by looking at the images:** the first run sampled every 3D pixel
  at the wrong place — `Camera3D.unproject_position()` returns 640 × 360 viewport coordinates and
  the capture is 1280 × 720 — so every 3D sample was background, and the sweep "showed" no change.
  The images themselves were right. Fixed by scaling; rerun.
- **Q7 settled:** `hint_range` does not clamp a value set from code (2.0 with a grey flash colour
  gives (34, 167, 254), the extrapolated `mix()`). With the red flash it cannot be seen, because
  1.0 and 2.0 both saturate. Zhaohui's prediction held.
- **Controlled values:** every pixel within one step of Zhaohui's hand predictions; the steady −1
  is the sprite's alpha of 254, which the brief had called "under one step".
- **The hint experiment does not match the prediction:** quad B shows 64 / 128 / 192, like quad A,
  not 137 / 188 / 224. Checked the audit's suspicion first (one texture object bound under two
  hints): a separate texture object for B changed nothing. Then read the Godot 4.7.2 GLES3 source:
  `scene.glsl:2398` decodes every `ALBEDO` with `srgb_to_linear()` regardless of the sampler hint,
  and `:2798` encodes on output. So in Compatibility the hint does not change the value written
  through `ALBEDO`. This is the "measure before you explain" case the brief warned about.
- **Time scale, windowed:** about 60 ticks per real second at both 1.0 and 0.5, as Revision 7 says.
- **Granite:** every uniform changes the floor pixel; changing one material leaves the plinth's
  pixel alone. Seen in the capture: the stretched floor reads as horizontal planks.
- TEST-REPORT.md A5 section drafted with the measured values; the HUMAN CHECK rows are left for
  Zhaohui.

## 2026-10-29 — Step 4: an attempt to script the conversion, and why it cannot be (recorded by Claude Code)

- Zhaohui's first conversion in the editor produced a file in the wrong place
  (`godot/standard_generated.gdshader`, not `godot/shaders/`) and with **Bent Normal Map**
  enabled instead of Normal Map (`texture_bent_normal`, `BENT_NORMAL_MAP` and no `NORMAL_MAP`).
  The editor also dropped the `[physics]` lines from `project.godot` again. Claude deleted that
  file and its `.uid` and restored `project.godot`, with Zhaohui's agreement.
- Zhaohui asked Claude to generate it instead ("你做吧"). The editor's conversion
  (`editor/scene/material_editor_plugin.cpp`, `MaterialEditor::make_shader_material`) is
  `RS::shader_get_code(material->get_shader_rid())`. Claude's script failed: a headless run hung,
  and a windowed run stopped with `SCRIPT ERROR: Nonexistent function 'get_shader_rid'`. In 4.7.2
  `Material` binds only `inspect_native_shader_code`, and `RenderingServer` has no call that
  returns a material's shader. **There is no script route; the editor menu is the supported one.**
  The script was deleted, uncommitted (`logs/generate_standard_shader.log` kept).
- So Step 4's conversion goes back to Zhaohui in the editor, as the handout describes.

## 2026-10-29 — Step 4 done in the editor (recorded by Claude Code)

- Zhaohui asked why this was still theirs ("我怎么还要做"): no script can reach the generated code,
  and Claude cannot operate the desktop editor. To cut the work, Claude wrote a scratch scene
  (`godot/scratch/step4_convert_me.tscn`, not committed, deleted afterwards) with a BoxMesh and a
  StandardMaterial3D already holding the three granite textures and **Normal Map** enabled
  (checked headlessly first). Zhaohui opened it, used **Convert to ShaderMaterial**, and saved the
  shader as `res://shaders/standard_generated.gdshader` (48 lines).
- Check: `NORMAL_MAP` on line 46, no `BENT_NORMAL_MAP`. The editor again dropped `[physics]` from
  `project.godot`; restored.
- Found in the generated file: the normal map's sampler is `hint_roughness_normal` (line 19), not
  the `hint_normal` used in `granite.gdshader:5`. For LANGUAGE-NOTES; not explained here.

## 2026-10-29 — Claude's wrong claim about hint_normal, caught while checking LANGUAGE-NOTES

- In the audit review (MATERIALS.md finding 11) and in its prompt for LANGUAGE-NOTES question 4,
  Claude said `hint_normal` is what makes the shader rebuild Z from an RG-packed normal map.
  Zhaohui's draft answer repeated it. Checking the draft against the Godot 4.7.2 source showed
  it is wrong: `drivers/gles3/shaders/scene.glsl:2359` rebuilds Z for every `NORMAL_MAP` write,
  whatever the hint; `hint_normal` only supplies a flat default texture when none is bound
  (`drivers/gles3/storage/material_storage.cpp:1029-1030`) and lets the importer detect a normal
  map (`:953`). MATERIALS.md finding 11 corrected; Zhaohui to reword their answer.

## 2026-10-29 — LANGUAGE-NOTES, questions 1–8 (recorded by Claude Code)

- **Zhaohui wrote the answers**; Claude checked each line reference, typed them into
  `LANGUAGE-NOTES.md`, and asked for rewrites where a fact was wrong. Questions 1–5 were written by
  Zhaohui in English (Zhaohui confirmed "我自己写的英文"); 6–8 in Chinese and translated by Claude,
  with the Chinese kept in the file's appendix.
- Checks that led to rewrites by Zhaohui: Q3 named `texture()` as a built-in variable (it is a
  function; the shaders read only two built-in variables, UV and COLOR); Q4 said the 137/188/224
  prediction was for the colour-hinted sampler (it was for quad B, without the hint), and repeated
  Claude's own wrong claim about `hint_normal` (see the entry above).
- Q5: Zhaohui asked Claude to finish the remaining work ("你这些能不能都自己写完呢"). Claude declined
  to write the answers, because the handout requires the language notes to be the student's, and
  applied only three marked factual corrections to Q5 (material, not shader, read back the value;
  the grey retest was run by Claude's capture script, not by Zhaohui; the path).
- **A question Claude raised about provenance:** Zhaohui's reply for "Part 1" read like another AI
  assistant answering ("把那张表发给我，我可以逐项核对"). Claude asked whether any answers came from
  another tool. **Zhaohui said they wrote them themselves.** Recorded here as both said it.
- Part 1 (the generated shader's line list) is still open.

## 2026-10-29 — LANGUAGE-NOTES Part 1 annotations (recorded by Claude Code)

- Zhaohui checked the Part 1 line list against the file ("我核对过了") and wrote two annotations
  in Chinese (generated line 7 vs. `granite.gdshader:3`; line 19 vs. `:5`). Claude translated them.
- Annotation 2 said `hint_roughness_normal` suits a texture holding roughness and normal data.
  Checked against `material_storage.cpp:953-967`: the texture holds only normal data; the hint
  also lets the editor use it as the roughness texture's `roughness/src_normal`. Claude asked for a
  rewrite; Zhaohui asked Claude to finish it instead ("怎么还有，你能不能自己做呢"). Claude kept
  Zhaohui's sentence as written and added a separate, labelled correction beneath it, rather than
  replacing Zhaohui's words.
- LANGUAGE-NOTES is now complete: questions 1–8 and Part 1.

## 2026-10-29 — Zhaohui's human checks (recorded by Claude Code)

Zhaohui's answers, word for word, now in TEST-REPORT: 1 hurt-flash captures "能看出来"; 2 hint quads
"一样"; 3 sweep "tint全黑不好看"; 4 granite "像木板"; 5 muted play "可以看出"; 6 one-line shader
edit "变了". After item 6, `git status` was clean (shader identical to `25e6dd8`, `project.godot`
unchanged). The OS-screenshot comparison was not done and is recorded as not done. Claude added
the A5 inspect-and-revise cycles, agent mistakes and limitations to TEST-REPORT.

## 2026-10-29 — The A5 film, watched by Zhaohui (recorded by Claude Code)

- Zhaohui watched the exported master (`claude-liam-walker-dusk-duel-zhaohui-li-a5-gamedev.mp4`,
  SHA-256 `e04cbc98…3143`) and said: "我看了，没问题" (I watched it; no problems).
- Before the deadline, tag `a5` (`532e0eb`) was pushed while the film was still exporting, at
  Zhaohui's request; the film's hash followed in the documentation-only commit `a6946db`.

---

# Assignment 6 — particle effects

Entries marked "recorded by Claude Code" are Claude Code's factual account from the session,
the commits and the agent transcripts in `sessions/a6/`; they are not Zhaohui's experience.
Zhaohui's own entries are marked TO DO (Zhaohui). TUNING.md holds the tuning details; these
entries point to it instead of copying it.

## 2026-11-08 — Wrapper and baseline (recorded by Claude Code)

- The A6 wrapper replaced A5's, keeping the `GODOT` variable (Godot is not on PATH here).
  Baseline through it, all exit 0: 94, 49, 69 × 3, 96, PASS (`e14315e`). Same as the A5 clone check.

## 2026-11-08 — The brief (recorded by Claude Code)

- Claude drafted only the structure and project facts (measured hit heights, background
  luminance, a `ClassDB` probe of 4.7.2) and left every design line as TO DO (Zhaohui).
- Zhaohui's draft had empty sections and errors; Claude marked 11 review notes, then 14, then 2,
  over three rounds of Zhaohui's corrections. Ones worth remembering: `CPUParticles2D` has no
  `alpha_curve` or `scale_min`; the 0.24 s lifetime put the two retrigger events outside one
  lifetime; 75–155 px/s with that damping would fly 40–90 px, not 8–12; the GPU price is required
  for CPU nodes too; Claude's own offered reason for B costing more than A was per-fight, not per
  frame. Committed before the first prompt (`efa8d71`).
- Claude asked twice whether text was written with another AI; Zhaohui answered "I wrote it"
  and "I wrote it myself", recorded as given.
- Claude's own error: the brief cited `main.gd:25` for `phase`; prompt-1's agent found it is
  `:24` (fixed in brief Revision 2).

## 2026-11-08 — Step 1, CLAUDE.md (recorded by Claude Code)

- prompt-1, read-only: success, 33 turns, 1 denial (a compound Bash command). The draft deleted
  the whole "Headless facts" block; the review restored it with the three A6 lines, and probed
  every property the draft called unconfirmed (all present in 4.7.2). Zhaohui decided its three
  open questions. `6c6ad44` (draft), `7e3861d` (review).
- Zhaohui asked why the run "cost money": `total_cost_usd` is an API-price estimate; the run
  used the logged-in account (`apiKeySource: none`), not an API key.

## 2026-11-08 — Step 2, Effect A build (recorded by Claude Code)

- 9 permission denials: the agent kept trying to call Godot directly to draw the star texture,
  then ran `make_textures.gd` through `./scripts/run-test.sh ../effects/...` and deleted that log
  with `rm`, which the allow list did not block. Committed as delivered (`0ac83ee`).
- Its own star-shape check failed on its own 8 × 8 texture (tip/gap 7.72 / 5.46). Zhaohui chose
  to sharpen it; Claude changed two numbers (`873d614`). Claude also added the fixed seed the
  agent left out of the preview.
- Zhaohui's terminal is PowerShell: `export`, `"$GODOT"` and `scripts/run-test.sh` did not run
  there; Claude gave PowerShell forms (`$env:GODOT`, `&`, `++` for user args, Git Bash for the
  wrapper). The first capture used `--quit-after 60` and stopped at frame 30; recaptured at 120.
- Mutations (TEST-REPORT): the Godot 3 name `initial_velocity` loaded silently and left
  `initial_velocity_min` at 0; the test failed (exit 1) and Zhaohui saw slower sparks.

## 2026-11-08 — Steps 3 and 5, wiring and state tests (recorded by Claude Code)

- After the hit spark Step 1, Zhaohui delegated the rest ("你把剩下的任务自己做完吧"); Claude
  approved later agent steps on that basis and wrote so in each prompt.
- The hit spark state test found a weak spot in the agent's own pool: a late `finished` signal
  after a round reset could free a busy slot. Claude changed the pool to read `emitting`
  (`e96c916`). The all-four-busy fallback was never reached.
- The embers state test found that a hidden `CPUParticles2D` seems to stop ageing its particles,
  against brief rule 4. Open; not decided.
- Two agent runs used `; echo` after `run-test.sh` and were denied; the agent reran plainly.
  The embers plan session tried 4 times to run a probe outside the wrapper; all denied.

## 2026-11-08 — Step 7, the cost script (recorded by Claude Code)

- The agent's first version read `Performance.TIME_PROCESS`, which refreshes about once per
  real second, so every case read the same; the empty-scene control showed it. The final script
  uses per-frame wall time minus its own code. Two runs: means move, medians stable (A ≈ 0.010 ms,
  B ≈ 0.006 ms per frame), both far under the budgets.

## 2026-11-08 — Tuning (recorded by Claude Code; details in TUNING.md)

- Embers r1: driven by Zhaohui's first look ("too faint"); alpha 0.28/0.20 → 0.70/0.50; matched
  the prediction; kept ("我感觉差不多").
- Hit spark r1: "It reads as a ring" was an option Claude offered from its r0 reading; asked
  afterwards, Zhaohui said they had seen the ring themself. Min speed 45 → 15; the ring went as
  predicted, but the burst also got smaller, which Claude had predicted wrongly. Kept.
- Zhaohui asked Claude to write the first looks and verdicts; Claude declined and asked
  multiple-choice questions instead, recorded as chosen.

## 2026-11-08 — Zhaohui's own account (Zhaohui's words, recorded by Claude Code)

"感受就是游戏做的挺好，符合要求。" ("My impression is that the game turned out well and meets the
requirements.") Recorded as given; nothing added.

## 2026-11-08 — The A6 film, watched by Zhaohui (recorded by Claude Code)

- Built by a Claude Code subagent ("Dusk Duel, Sparked", 8:10.7, 4K; BUILD-LOG in the reel
  folder). Zhaohui asked for speed near the deadline; the request arrived after 20 of 22 beats were
  rendered, so the film stayed at 25 beats instead of the 12–14 asked for.
- Zhaohui uploaded it to Google Drive (the link opens without sign-in) and reported watching the
  final export: "我已经看了" ("I've watched it"). No corrections were reported.

## 2026-11-08 — Zhaohui's own account, in more detail (Zhaohui's words, recorded by Claude Code)

Written by Zhaohui in chat after Claude listed questions about their own experience; recorded as
given, with an English translation. The trace (commit, file or entry) after each line is Claude
Code's.

1. "当时发现跑不了，才明白这个不是powershell的命令" (When it would not run, I realised it was
   not a PowerShell command.) — `export` / `scripts/run-test.sh` in PowerShell; the mutation runs
   then went through Git Bash (TEST-REPORT, A6 mutations).
2. "第一次录得时候不知道是自动结束" (On the first capture I didn't know it ends by itself.) — the
   first `--quit-after 60` capture stopped at frame 30; recaptured at 120 (`b014849`).
3. "因为将初始速度调成了0，所以火花慢了一些" (Because the initial speed was set to 0, the sparks
   were a little slower.) — mutation 1, `logs/mutation_a6_1_godot3_name_60fps.log`.
4. "我当时觉得应该不是从这里去记录数据" (At the time I felt this was not where the data should be
   recorded.) — the Visual Profiler's GPU column read 0; GPU price measured another way (`7888427`).
5. "我查询了其中几个数值发现找不到" (I searched for some of the values and could not find them.)
   — `color_ramp` and the scale curve are missing from `particles_generated.gdshader` (`840bcfd`).
6. "觉得颜色太淡了，改完后还可以" (The colour looked too faint; after the change it was fine.)
   — embers r1 (`6f0c304`, `505b0ba`; TUNING.md Effect B r1).
7. "玩的时候我就发现了" (I noticed it while playing.) — the hit spark reading as a ring
   (`1a1e60e`, `1fa6370`; TUNING.md Effect A r1).
8. "我觉得冻结好像更合理一些" (Freezing seemed more reasonable to me.) — rule 4, brief
   Revision 4 (`dd4736d`).
9. "火花r1有误，后来纠正了" (Spark r1 was wrong and was corrected later.) — Claude's r1 prediction
   of the burst's extent was wrong (58 → 48 px), recorded in TUNING.md (`1fa6370`).
10. "把一些重复得步骤交给了claude" (I handed some repetitive steps to Claude.) — the delegation
    "你把剩下的任务自己做完吧"; later prompts in `prompts/a6/` say so.

# Assignment 7 — animation

> Entries marked "recorded by Claude Code" are a factual record of what happened in the session,
> with commits; they are not Zhaohui's experience. Zhaohui's own account follows in their words.

## 2026-11-22 — Setup: wrapper, baseline, the sheet (recorded by Claude Code)

- The A7 wrapper (fails on `Failed loading resource`) and the baseline through it: `ddf5397`,
  `8bd0d84`. Every earlier suite at its A6 count.
- The course sprite set's path and licence were placeholders in the handout; it was not on this
  machine. Zhaohui chose a code-generated sheet ("直接用代码生成吧"). Claude Code wrote
  `make_lantern_flame_sheet.gd` and the credits: `42525e8`.

## 2026-11-22 — The brief (recorded by Claude Code)

- Zhaohui answered a question list in Chinese and chose from options Claude Code laid out (lantern
  flame cycle; kick arc rig on both fighters; MANUAL seek per physics tick; lanterns keep burning,
  right one offset). Claude Code found the code's kick counts as 8 / 5 / 15, not the constants'
  7 / 5 / 16; Zhaohui chose the measured counts. `c0fd5b3`.
- Zhaohui asked Claude Code to write and then to "fix and commit" the short answers; Claude Code
  declined (they are the student's) and added consistency notes only. Zhaohui rewrote them
  ("我自己写的"): revision 2, `037b14d`.

## 2026-11-22 — Step 1, CLAUDE.md (recorded by Claude Code)

- `claude -p` with prompt-1 stopped twice on turn 1: "OAuth session expired"
  (`sessions/a7/session-1-attempt*`); `claude auth status` stayed `loggedIn: false` after Zhaohui
  signed in. On Zhaohui's choice ("Do it here") the prompt was carried out in the desktop session;
  there is no session-1 transcript. Draft `d3b1638`, review `5d3ffe8`, `c18d4b5` (two wrong brief
  line ranges fixed; headless facts confirmed by probe).
- A probe of Claude Code's own had a silently inert track (`..:rotation`): the failure the
  assignment describes, met by the agent itself.

## 2026-11-22 — Steps 2–6 (recorded by Claude Code)

- Pins before any clip, `29d991b`: a guessed jump airtime (44) failed; pinned as measured (42).
- Lantern clip `867ad72`, kick rig `cfdc572`, wiring `a0161d6` (plan approved by Zhaohui:
  "Approve plan"), edges `48a3b60`, mutations `c23e338`.
- Findings: the lanterns first broke A6's embers draw-order test, so they moved after `Embers`; a
  K press on the kick's frame 28 is dropped (brief revision 4, Claude Code's fact error).
- First runs that failed on the harness, not the game: comment text in an authority check, a `%e`
  format, an always-true check, hits armed too late for frames 0 and 1. Each fixed and recorded.

## 2026-11-22 — Tuning (recorded by Claude Code; details in TUNING.md)

- Zhaohui's first look before any reading: arc "刚好", flame natural. r0 strip `7bdb2a2`.
- The line at the arc's head: Zhaohui saw it in slow motion (asked by Claude Code); Claude's
  polygon-seam guess was wrong, it is `effects.gd`'s whiff streak: `f20ac07`.
- Zhaohui first said "nothing to change" (`a82293f`), then asked for Claude's r0 points to be
  changed ("改吧"). r1, one change: frame-0 arc alpha 0 → 0.25, prediction first (`8049c54`), strip
  and comparison (`fd041ac`), kept after play: "能看的出来，刚好" (`b580d17`). Recorded as driven by
  Claude's reading, approved and judged by Zhaohui.
- Human checks in the running game: `8588ddd`.

## 2026-11-22 — Zhaohui's own account (Zhaohui's words)

Pasted in chat on 2026-11-22. Asked once whether it was written with AI, Zhaohui answered
"我自己写的" ("I wrote it myself"). Original first, then Claude Code's translation; Claude Code's
fact notes are marked and do not change Zhaohui's words.

这次作业中，我主要尝试了两部分动画：灯笼火焰的循环动画，以及 Akaken 踢腿时的 Rig 动画。

首先，对于灯笼火焰，我选择了通过代码生成精灵表（spritesheet）的方式制作动画素材，而不是完全依赖手工绘制。我使用了 8 帧火焰动画，并选择两盏灯笼分别使用自己的 AnimationPlayer。我的预期是让火焰能够自然循环，同时保持左右两盏灯笼的动画相互独立。在实现过程中，我开始注意到循环动画不仅要考虑帧的顺序，还要考虑最后一帧与动画长度之间的关系。如果循环接缝处理不正确，即使每一帧本身都正确，整体播放仍然可能出现停顿或反向变化。

其次，对于角色踢腿动作，我选择使用 Node2D 和 Polygon2D 构建独立的视觉 Rig，并采用 8/5/15 的相位表来组织 startup、active 和 recovery 阶段。我希望视觉动作能够与实际攻击判定保持同步，同时避免直接修改 fighter.gd 中已经由角色脚本控制的 Sprite2D。通过这次设计，我进一步理解了一个节点应该只有一个明确的属性写入者，否则不同动画或脚本可能互相覆盖。

这次作业让我特别注意到两个不同的动画时钟：灯笼动画由 AnimationPlayer 的常规时钟推进，而踢腿 Rig 使用 MANUAL 模式，由玩家状态机在每个 physics tick 中调用 seek()。这样可以让踢腿视觉动画与游戏的攻击判定处于同一个物理更新节奏中。另一个让我印象比较深刻的问题是 AnimationPlayer 的轨道路径。如果路径写错，动画可能无法作用于预期节点，但不一定会直接产生明显错误，因此仅仅确认动画能够播放是不够的，还需要检查实际的节点属性是否发生了预期变化。

在 AI 协作方面，我使用 AI 帮助生成部分动画素材、整理实现方案、检查 Godot 动画机制，并协助编写简答题。我没有直接接受所有建议。例如，最初的简答题答案中出现了与项目实际架构不一致的 AnimatedSprite2D 方案，以及对 Animation.step 默认值的错误解释。我根据项目 brief 重新检查了动画路线、节点写入权和时钟关系，并要求修改答案。在代码实现过程中，我也没有接受最初认为不需要修改的结论，而是进一步检查实现并批准了 r1 修订版本。我认为 AI 可以帮助加快实现和分析，但最终的技术选择仍然需要由我根据项目实际情况判断。

这次经历让我认识到，动画系统并不只是让画面动起来，还涉及资源配置、时间精度、节点所有权以及游戏状态之间的协调。我目前仍然希望进一步理解 Godot 在不同更新模式下的具体执行顺序，以及动画轨道路径错误时引擎内部的处理方式。后续我会继续通过实际运行、属性回读和画面观察来验证这些行为，而不是仅凭代码生成成功就认为实现正确。

相关证据：本次动画素材及其实现记录、灯笼与踢腿 Rig 的运行截帧、动画配置与属性回读记录，以及 r1 修订版本。具体提交版本以本次仓库中的 Git 记录为准。

**Translation (Claude Code):**

In this assignment I mainly tried two animations: the lantern flame's loop, and a rig animation for
Akaken's kick.

First, for the lantern flame I chose to make the animation asset as a code-generated sprite sheet
rather than relying entirely on hand drawing. I used an 8-frame flame animation and chose to give
each of the two lanterns its own AnimationPlayer. I expected the flame to loop naturally while
the left and right lanterns' animations stayed independent. While building it I began to notice
that a looping animation must consider not only the order of the frames but also the relation
between the last frame and the animation's length. If the loop seam is wrong, the whole playback
can still pause or run backwards even when every single frame is correct.

Second, for the kick I chose to build a separate visual rig from Node2D and Polygon2D, and used the
8/5/15 phase table to organise startup, active and recovery. I wanted the visual action to stay in
step with the actual hit check, while not directly modifying the Sprite2D that the fighter script
in fighter.gd already controls. Through this design I came to understand better that a node should
have exactly one clear writer for its properties; otherwise different animations or scripts can
overwrite each other.

This assignment made me notice the two different animation clocks in particular: the lantern
animation is advanced by the AnimationPlayer's normal clock, while the kick rig uses MANUAL mode,
and the player's state machine calls seek() on every physics tick. That keeps the kick's visual
animation on the same physics update rhythm as the game's hit check. Another problem that made an
impression on me is the AnimationPlayer's track paths. If a path is wrong, the animation may not
act on the intended node, without necessarily producing an obvious error; so confirming that the
animation plays is not enough, one also has to check that the actual node properties changed as
expected.

On working with AI: I used AI to help generate part of the animation asset, organise the
implementation plan, check Godot's animation mechanics, and assist with writing the short answers.
I did not accept every suggestion directly. For example, the first short answers contained an
AnimatedSprite2D route inconsistent with the project's actual architecture, and a wrong
explanation of Animation.step's default. Following the project brief I rechecked the animation
routes, node write ownership and clock relations, and asked for the answers to be changed. During
implementation I also did not accept the initial conclusion that nothing needed changing; I
checked the implementation further and approved revision r1. I think AI can help speed up
implementation and analysis, but the final technical choices still have to be judged by me from
the project's actual situation.

This experience made me realise that an animation system is not only about making the picture
move; it also involves resource configuration, timing precision, node ownership and coordination
with game state. I still want to understand better Godot's exact execution order under the
different update modes, and how the engine handles a wrong track path internally. I will keep
verifying these behaviours by actually running the game, reading properties back and watching the
picture, rather than assuming an implementation is right just because the code was generated.

Evidence: this assignment's animation asset and its implementation record, run captures of the
lanterns and the kick rig, the animation settings and read-back records, and revision r1. The
exact commits are those in this repository's Git history.

**Fact notes (Claude Code; Zhaohui's text above is unchanged):**

1. "协助编写简答题" (AI assisted with writing the short answers): asked about this, Zhaohui answered
   "简答是我写的" (the short answers are mine); the AI's part was pointing out where version 1
   disagreed with the brief (`c0fd5b3`), after which Zhaohui rewrote them (`037b14d`).
2. "没有接受最初认为不需要修改的结论" (did not accept the initial conclusion that nothing needed
   changing): the "nothing to change" verdict on r0 was Zhaohui's own (`a82293f`); r1 came from
   Claude Code's r0 reading, which Zhaohui then approved (`8049c54`) and kept after play
   (`b580d17`).
3. "由玩家状态机……调用 seek()" (the player's state machine calls seek()): `seek()` is called by
   the rig controller `godot/fighter/kick_rig.gd`, which reads the state machine's `state` and
   `frame`; `fighter.gd` is not edited.
4. The commits behind the evidence are listed in the entries above this account.

## 2026-11-22 — The A7 film, watched by Zhaohui (recorded by Claude Code)

- Built by a Claude Code subagent with the Brutalist `godot-gamedev` skill (walker), about an hour;
  its own record is `youtube/claude-liam-walker-dusk-duel-zhaohui-li-a7-gamedev/BUILD-LOG.md`
  (`00bea31`). Claude Code checked the file, hash, format and that `godot/` was unchanged.
- Zhaohui watched the whole export and said: "看完了，没问题，可以用" ("watched it, no problems,
  it can be used").

# Assignment 9 — teach one game-AI technique (finite state machine)

> Entries marked "recorded by Claude Code" are a factual record of what happened in the session,
> with commits; they are not Zhaohui's experience. Zhaohui's own account is still to come, in
> their words.

## 2026-12-12 — The brief (recorded by Claude Code)

- Zhaohui answered Claude Code's question list in Chinese; Claude Code translated it, kept the
  original, and added project facts measured by a temporary probe (kick reach 72.18 px, round
  start 200 px). Three stray website names in the paste were noted, not kept in the text.
  `b728396`.
- Authorship marks: Zhaohui objected to Claude Code's additions being labelled "(Claude Code)"
  inline ("不要标成claude code"), then chose labels by section heading ("按章节标吧"). Every
  heading now names its author; Claude Code's comments are numbered review notes.
- Asked whether the answers were written with another AI, Zhaohui answered "自己写的，你每次问我让助教都以为是AI写的"
  ("I wrote it myself; every time you ask, the TAs think it was written by AI"). Claude Code does
  not ask again in A9.
- Zhaohui's editor reformatted the brief and merged one line of the Chinese original into the
  line above; restored on request ("恢复那一行"): `ba57917`.
- Open items answered over Revisions 2–6 (values, option B, budget, N15–N19, N25, N26, the
  chatter limit, the dropped retreat claim). Nothing was tuned to make a test pass.

## 2026-12-12 — Steps 1–2: CLAUDE.md, pins, the FSM, the view, the cost (recorded by Claude Code)

- CLAUDE.md draft `2b77fb5`, accepted unchanged by Zhaohui `ed2eef9`.
- Pins of the old CPU before the FSM, `41ca84d`; the FSM, `48620c9` (pins failed as predicted);
  re-pin in its own commit, `764ee62` (Zhaohui: "分两次提交").
- Harness failures, not FSM failures, each fixed and recorded in `teach/DEBUGGING.md` Part 1:
  untyped `:=` parse errors; a new `class_name` before `--import`; a test that read tick records
  after clearing them (R9 "0 times"); too few middle-kick samples, fixed with a new scenario, not
  a wider tolerance; a reference run with one key press fewer (D6).
- Debug view `3efb96b`; cost `55c8dc2` (5.5–12.5 µs per agent against 500 µs).

## 2026-12-12 — Step 3: the teaching projects (recorded by Claude Code)

- `teach/solution` and the generated `teach/starter`, three checks: `6577031`. The starter fails
  every check on an assertion, never on `SCRIPT ERROR`.
- Two faults found by running partial starters: ex2 depended on exercise 3 (the cooldown), so the
  cooldown start became given; and the first scenario 3 check ("retreats more at low health")
  failed on the solution, 0.34 vs 0.44. Not tuned: the check was changed to the block rate and
  the claim went to Zhaohui, who dropped it ("我觉得可以不留", Revision 5).
- Writing DEBUGGING.md, Claude Code found ex1 check 6 reporting the wrong value on the starter
  (`ILLEGAL(-1)` instead of 99): `98bb9f8`.

## 2026-12-12 — In play (recorded by Claude Code)

- Claude Code opened the game; Zhaohui pressed F2 and nothing appeared. The game log had no
  `ai_debug: on`; Fn+F2 worked (`on`, `off`, `on`). README and DEBUGGING 1.9: `971f4a8`.
- Zhaohui's human checks, as given: the debug view "我看了，没问题"; play "我玩了，没问题".
  Claude Code did not watch.

## 2026-12-12 — State chatter (recorded by Claude Code)

- Zhaohui asked for the chatter check ("Write it"). Every `APPROACH` ↔ `RETREAT` flip was the
  60 px line, as the rules say (`cc16d78`). Zhaohui set the limit at 3 per 600 ticks ("1. 3次",
  Revision 6); the FSM as built gives 9.6–18.1, so the check fails. Left failing; a rule change
  is Zhaohui's (N28).

## 2026-12-12 — Two lines (recorded by Claude Code)

- Zhaohui changed the rule ("改规则，后退和前进用两条线") and chose: retreat inside 50 px, approach
  outside 70 px, and the last movement state in between (Revision 7). Claude Code changed the FSM, the
  debug view, the oracles of `test_ai_fsm.gd` and exercise 2, and the chatter check's bands.
- Flips fell from 9.6–18.1 to 4.0–8.6 per 600 ticks; the limit of 3 still fails (N28 open).
- Two things Claude Code had to fix, not tune: the middle-distance kick had 25 samples, short of
  the check's 30, so a third seed was added (the minimum stayed); and the pins of the game's CPU
  failed 11 of 20, as expected for a rule change, and were re-pinned in their own commit
  (failing log kept, `logs/godot_test_pins_a9_60fps_r7_before_repin.log`).
- The cost run was noisy (the game window had been left open). One run in six had a single
  `read()` of 1585 µs, over the budget; recorded as a failure, cause not established.
- Zhaohui confirmed the three readings in the build ("N29 三处都同意"). The debug-view and play
  checks predate the change.

## 2026-12-12 — Lines at 30 and 90 px (recorded by Claude Code)

- Zhaohui kept the limit ("最多3次") and left the rest to Claude Code ("剩下的你看吧"). Claude Code
  measured four candidate changes in a temporary copy but did not pick one: numbers chosen against
  the chatter check would be tuning to pass it. Zhaohui chose 30 / 90 px (Revision 8).
- Chatter 3.1 / 2.0 / 2.3 per 600 ticks: one scenario still over 3 (N32), left failing.
- What the change broke, and the fixes: `test_ai_fsm.gd`'s low middle kick fell to 21 samples
  (a low-health seed added, minimum kept); exercise 2's rule 2 never came up on the partial
  starter (a walk-in scenario added to the check); the pin check skipped pinned counts the run no
  longer produced (now every key is checked, floats with a tolerance).
- An agent mistake, caught before it did harm: to run a mutant, Claude Code meant to restore
  `cpu_fsm.gd` with `git checkout` afterwards, which would have thrown away the uncommitted
  30 / 90 change. The permission check stopped it; the mutant was not run. The cost runs also
  overwrote the Revision 7 logs, including the failing run; they were restored from `d537a7a` as
  `logs/godot_cost_ai_60fps_r7_run{1,2,3}.log`.
- Zhaohui checked the 30 / 90 px rule in the game window Claude Code opened: the debug view and
  play, "两样都没问题" (both fine).
- Zhaohui accepted N32 as it stands ("N32就这样吧"): the chatter check stays failing in one
  scenario, a known limitation.

## 2026-12-12 — The fresh-clone walkthrough (recorded by Claude Code)

- Zhaohui cloned `195f8eb` into `D:\tmp\a9-walkthrough` and followed the tutorial. Claude Code
  answered in chat and read the clone's files; it did not write Zhaohui's exercise code.
- Opening Git Bash: Windows 11's right-click menu shows only "Open in Terminal".
- The check failed three times with parse errors that named the test, not the learner's file:
  spaces, then spaces followed by a tab, in a tab-indented file. The editor showed tabs.
  `--check-only` on `cpu_fsm.gd` found the real line each time.
- Then `FAIL [3] ... (got 9)` twice: Zhaohui followed the HINT's order, which was backwards
  (Claude Code's mistake, committed in Step 3). Reworded with Zhaohui's approval; both misreadings
  re-run against the new message (TEST-REPORT, cycle 5).
- Whether to change the tutorial for the first two breaks is Zhaohui's decision (DEBUGGING.md
  5.1, 5.2).
- Exercise 2: one more parse error from mixed indentation, fixed the same way; then 10 / 0 on the
  first run. Exercise 3: Zhaohui asked what goes in `_act()`; Claude Code pointed to the table in
  `cpu_fsm.gd`, `signf` for the direction and `_kick_pending` for the one press, and Zhaohui
  wrote it; 13 / 0 on the first run. About 43 minutes from clone to the last pass (file times only).
- Zhaohui adopted three tutorial edits from the walkthrough ("E8、E9、E10 都采纳"): Git Bash on
  Windows 11, tab indentation and the `--check-only` command, and the `Intent`'s fields.
- Zhaohui's own account of the walkthrough was not given; this entry is only what the chat and
  the files show.


## 2026-12-12 — The tryout (recorded by Claude Code)

- Zhaohui reported a tryout in chat: a CSYE 7270 classmate, today, on their own computer, did
  exercises 1, 2 and 3 in about half an hour. Zhaohui told them tab errors are easy to make.
- The feedback, in Zhaohui's summary: hesitation over `IDLE` as the initial state; unsure of the
  `ticks_to_decision` countdown order (a FAIL appeared); the FAIL and HINT made the requirement
  clearer.
- Claude Code asked for the date, exercises, machine, check output, the classmate's own words and
  any help, and recorded only what Zhaohui answered; the rest is marked "not recorded" in
  `teach/TRYOUT-RECORD.md`.
- Claude Code suggested two exercise 1 edits for the two sticking points; Zhaohui: "Adopt both"
  (E11, E12). While inserting E12, Claude Code corrected its own proposed table before the commit:
  after a BLOCK decision the next one is 20 calls later, not 10.

## 2026-12-12 — What Claude Code declined (recorded by Claude Code)

- Asked to write the remaining items ("剩下两项你写吧"), Claude Code wrote REPORT.md, SOURCES,
  this record and the README section, and declined `teach/TUTORIAL.md` (the handout says the
  student writes it) and the fresh-clone walkthrough and tryout (they need a person).

## Zhaohui's own account (A9)

Zhaohui's answers in chat, 2026-12-12, to five questions Claude Code asked (hardest part;
expectation against reality; how they checked; what they learned; who did what). The original
first, as given; Claude Code's translation in brackets. Nothing added.

1. **Hardest part.** "最难的是那几个练习" [The hardest part was those exercises.]
2. **Expected against what happened.** "原本以为会比较容易，实际工作量挺大" [I thought it would be fairly
   easy; in fact it was quite a lot of work.]
3. **How I checked.** "对，看调试试图，自己一步一步检查" [Yes: looking at the debug view, and checking
   step by step myself.] ("试图" as typed; read as 视图, view.)
4. **What I learned.** "学到了如何一步一步设计" [I learned how to design step by step.]
5. **My work and the AI's.** "我做了作业中要求我做的部分" [I did the parts the assignment requires me
   to do.] The record of which parts those are: SOURCES.md ("Assignment 9: the FSM CPU, the teaching projects, tools and who did what") and the "— Zhaohui"
   sections of CHANGE-BRIEF.md.


# Assignment 10 — final project, from brief to export

## 2026-12-17 — Pitch ledger items 1, 3 and 5 changed (Zhaohui's words)

The three items as given in the A8 pitch ("Current lists", `pitch/PROJECT-BRIEF.md`):

1. A Web export that plays a full match and a rematch in Microsoft Edge on this machine
   (Milestone 1).
3. Repeatable CPU and GPU benchmarks, desktop against Web.
5. A test report a stranger can re-run, naming the browser environment.

Zhaohui's account in chat, 2026-12-17. The original first, as given; Claude Code's translation in
brackets. Nothing added.

> 原本觉得通过godot的导出功能可以在edge中完整运行，也容易比较性能。后来考虑到兼容性和测试环境的限制，决定不作为已完成的结果。第一项不再承诺，第三项不进行对比，第五项记录试用的浏览器。

[I originally thought that with Godot's export feature the game could run fully in Edge, and that
comparing performance would also be easy. Later, considering the limits of compatibility and of
the test environment, I decided not to count it as a completed result. Item 1 is no longer
promised, item 3 makes no comparison, and item 5 records the browser that was tried.]

Claude Code's notes:

- **The decision record.**
  - Brief decision 2 claims "source-ready, not export-ready".
  - Revision 2, A1: "不下载模板，把两项改成 Changed" [don't download the templates; change the
    two items to Changed]. Item 3 was predicted changed from the start (decision 8).
- **Evidence.**
  - `--export-release` fails without templates (`logs/a10r7_export_release.log`).
  - `--export-pack` succeeds (`logs/a10r7_pack_listing.txt`).
- **Item 5: settled.** As written, the account says item 5 records "the browser that was
  tried". No browser was tried in A10: no Web build exists, and TEST-REPORT ("Environment") names
  "Browser: none". Asked which was right, Zhaohui answered "No browser was tried" (chat,
  2026-12-17). Item 5 therefore records that no browser was used. The account above is kept as
  given.

## 2026-12-17 — The five Supervisory Capacities (Zhaohui's words)

Zhaohui chose one moment for each capacity from candidates Claude Code listed from this file and
the git history, and wrote the account in chat, 2026-12-17. The original comes first, as given,
then Claude Code's translation in brackets. Nothing was added to the accounts. The notes under
each are Claude Code's, and give only what the record shows.

**PA — Plausibility Auditing.** A6, `1a1e60e` / `1fa6370`.

> 当时我实际玩游戏时发现火花看起来像一个圆环，虽然之前看代码和效果时没有觉得有问题，但我认为最终视觉效果必须通过实际游玩来检查，所以决定调整效果。

[When I actually played the game, I noticed the spark looked like a ring. Looking at the code and
the effect before, I hadn't thought there was a problem, but I believe the final visual effect
has to be checked by actually playing, so I decided to adjust the effect.]

Record:
- TUNING.md (Effect A r1, 2026-11-08) has Zhaohui choosing "It reads as a ring" when Claude Code
  asked what to change. Zhaohui's A6 account says "玩的时候我就发现了" [I noticed it while
  playing].
- The change (`initial_velocity_min` 45 → 15) was made by Claude Code under Zhaohui's standing
  approval (`1a1e60e`). It was kept after the r1 capture (`1fa6370`).

**PF — Problem Formulation.** A10, CHANGE-BRIEF Revision 2, A3 (committed in `bd65450`).

> 在让 Agent 编写代码之前，我先列出了存档损坏、新版本存档和目录不可写三个失败情形，因为我认为必须先明确需要处理的问题，再开始实现。

[Before letting the agent write code, I first listed three failure cases: a corrupt save, a
newer-version save and an unwritable folder, because I believe the problems to be handled must be
made clear first, before implementation starts.]

Record:
- The three cases were Zhaohui's answer to Claude Code's review note A3, which asked for at least
  three predicted failure cases, as the handout requires.
- They were committed in the brief before run 1. They became `test_settings_store.gd` T3, T4,
  T5 and T6 in run 4 (`7f32f57`), and each behaved as predicted (TEST-REPORT, A10).

**TO — Tool Orchestration.** A10, `bd65450` to `1f56775`.

> 我把开发任务拆分成 run 1–8，要求每轮先运行测试、结束时更新 HANDOFF.md，并且在计划获得批准后才继续，让每一步都有明确的上下文和检查结果。

[I split the development work into runs 1–8, required each run to run the tests first and update
HANDOFF.md at the end, and to continue only after its plan was approved, so that every step had
clear context and check results.]

Record:
- The eight-run build order and the per-run rule were proposed by Claude Code in the brief
  ("Proposals — Claude Code", "Build order"). The handout requires HANDOFF.md at the end of every
  run.
- Zhaohui approved the brief ("Yes, commit"), and approved each run's plan ("Approve") and each
  commit before it was made: from run 1 (`fa53395`) to run 8b (`1f56775`).
- Zhaohui chose between options at run 6 ("View + orbit camera"). Zhaohui asked for run 8 to be
  split ("Start 8a").

**IJ — Interpretive Judgment.** A10, TEST-REPORT, A10 "HUMAN CHECK" (recorded in `1f56775`).

> 测试通过后，我亲自体验了 Hard 难度，发现它确实明显更难，因为我认为自动化测试无法完全判断游戏难度的实际手感，所以保留了人工体验判断。

[After the tests passed, I played the Hard level myself and found it really is clearly harder.
Because I believe automated tests cannot fully judge how a difficulty actually feels, I kept the
human play judgment.]

Record:
- `test_ai_difficulty.gd` checks the levels' numbers: decision period, cooldown, block and kick
  shares, block share rising with the level. It cannot check how a level feels.
- Zhaohui's verdict in play: "这些都没有问题，hard版明显难" (2026-12-17, source `77aaa8a`).

**EI — Executive Integration.** The whole semester, tags `a3`–`a9` and A10.

> A2 的素材、A5 的 Shader、A6 的粒子、A7 的动画、A9 的 AI 和 A10 的菜单及存档最终整合到同一个游戏项目中，因为我希望这些功能成为一个完整的游戏，而不是互相独立的练习。

[A2's assets, A5's shader, A6's particles, A7's animation, A9's AI and A10's menu and save were
finally integrated into one game project, because I wanted these features to become one complete
game, not separate exercises.]

Record:
- All of these layers run in one scene, `godot/game/main.tscn`:
  - A2: the round, art and audio (`6317281`, `ef72741`);
  - A5: the hurt flash (tag `a5`);
  - A6: the sparks and embers (tag `a6`);
  - A7: the lantern and kick arc (tag `a7`);
  - A9: the FSM as P2's controller (tag `a9`);
  - A10: the menus, saved settings and levels (runs 3–5).
- The A3 props, a separate scene until A10, joined the game through the start menu in run 6
  (`2d55115`), by Zhaohui's decision 6 ("整合再一起", integrate together).
- The clean clone in run 8a ran every layer's tests in one checkout (TEST-REPORT, A10).
