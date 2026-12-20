# Game Design Document — Dusk Duel

> Version 1 · 2026-10-22 · Zhaohui Li · CSYE 7270
> This GDD covers the game I am building in this class (`walker-dusk-duel`). Each section says
> what is **built** in the current Godot slice and what is **planned** for the full game.
> Built numbers are copied from the code (`godot/fighter/fighter.gd`, `cpu_controller.gd`,
> `game/main.gd`).
>
> **A10 status (2026-12-17, Claude Code):** every feature below is labelled *proposed*,
> *implemented*, *tested* or *human decision pending* in
> [Appendix A — A10 feature status](#appendix-a--a10-feature-status). Sections 1–10 are kept as
> written in version 1. Where the built game has moved on since then, the appendix says so
> ([A.4](#a4-where-version-1-no-longer-matches-the-build)) rather than rewriting the text.

![Gameplay: Akaken's kick lands on Aotake](evidence/flow/04_hit.png)

---

## 1. Name of the Game

**Dusk Duel**

## 2. Concept

A one-on-one 2D cartoon martial-arts fighting game set at dusk in a stone temple courtyard.
You play **Akaken**, a stocky brawler in a red gi with huge wrapped fists. You face
**Aotake**, a tall kicker in a straw hat. You win by reading your opponent and deciding, moment
by moment, whether to step in and strike, block, or back off. Button mashing does not win.

| | |
|---|---|
| **Genre** | 2D side-view fighting game (one-on-one duel) |
| **Platform** | PC (Windows), keyboard or gamepad |
| **Players** | 1 player vs CPU (planned: local 2-player versus) |
| **Session length** | One round takes about 30–90 s; a full ladder run (planned) takes about 15 min |
| **Audience** | Casual players who like short, readable fights, in the spirit of classic arcade fighting games but with far fewer buttons |

**Design pillars** (from [CONCEPT.md](CONCEPT.md)):

| Pillar | What it means in play |
|---|---|
| **Every hit is felt** | Contact gets a hurt pose, a white spark, a 4-frame hitstop, a health drop and a dry impact sound, all together |
| **Read the opponent** | Two silhouettes that can't be confused; whiff, block and hit each look and sound different |
| **Dusk ritual** | A calm, ceremonial duel. No blood. The music stops at K.O. |
| **One more round** | A rematch is one key press away, with no menu in between |

**Core loop:** step in → choose punch / kick / block / back off → see and hear the result → reset spacing → repeat.

## 3. Game Flow

```
 ┌────────┐ Enter ┌───────────────────┐ 1 s ┌────────┐ health 0 ┌───────┐ 1.5 s ┌──────────────┐
 │ TITLE  │──────▶│ ROUND n - FIGHT   │────▶│ FIGHT  │─────────▶│ K.O.  │──────▶│ RESULT       │
 │ music  │       │ (input locked)    │     │        │          │ music │       │ "X WINS"     │
 │ starts │       └───────────────────┘     └───┬────┘          │ stops │       └──┬────────┬──┘
 └────────┘                ▲                Esc/P│▲Esc/P        └───────┘    Enter │        │ Esc
                           │                     ▼│                                │        ▼
                           │                ┌────────┐                             │      QUIT
                           │                │ PAUSED │ music ducks −12 dB          │
                           │                └────────┘ + low-pass                  │
                           └───────────────── rematch: full health, music restarts ┘
```

The built flow, captured from the running game ([evidence/flow/](evidence/flow/)):

![Game flow, title to rematch](evidence/flow_contact.png)

**Planned flow for the full game:** Title → Mode select (Ladder / Versus / Practice) →
best-of-3 rounds per opponent → next stage → final boss → ending scene and credits.

## 4. Game Elements / Assets

| Type | Asset | Status |
|---|---|---|
| Characters | Akaken: 11 state images (idle, walk, crouch, rise, fall, punch, kick, block, hurt, K.O., win) | Built (generated, SDXL + ControlNet) |
| Characters | Aotake: 5 state images (idle, kick, block, hurt, K.O.) | Built |
| Environment | Temple courtyard at dusk background, 640×360 | Built |
| UI / HUD | Two health bars, name tags, round call, K.O. / win / pause text, mute indicator, control hints | Built |
| Effects | Hit spark (white), block flash (pale blue bars), whiff streak (faint) | Built (drawn in code) |
| Audio | 4 SFX (whiff, hit, block, K.O.) + 1 music loop | Built (Stable Audio Open, MusicGen) |
| 3D props | Stone lantern, makiwara striking post, taiko drum | Built in Blender (A3), not yet in the 2D game |
| Planned | 3 more opponents, 3 more stages, Ki meter UI, special-move effects, menu screens | Planned |

Full list of generations: [ASSET-LOG.md](ASSET-LOG.md) · sources and licences: [SOURCES.md](SOURCES.md).

## 5. Main Character(s)

| | **Akaken** (player) | **Aotake** (CPU rival) |
|---|---|---|
| Look | Short, stocky, about 5 heads tall; sleeveless red-orange gi, yellow belt, cream hand wraps and headband, topknot | Tall and lean; teal robe, navy sash, wide straw hat, long braid |
| Height on screen | 112 px | 124 px |
| Style | Close-range brawler: fast jab and a strong kick | Long-legged kicker who keeps you at the edge of the kick's reach |
| Personality | Hot-headed, eager, the young challenger | Calm, patient, the temple's guardian |
| Key colours | Gi `#D9482B`, wraps `#F2E6D0`, belt `#F5C542` | Robe `#2FA3B0`, hat `#D8B676`, sash `#17324D` |

![Silhouette test: both fighters solid black at game size](design/character/silhouette.png)

The silhouettes are built to read at 112 px: topknot and headband tails against hat brim and long
legs, warm colours against cool. Each fighter's 11 states are drawn from one fixed skeleton, so the
limbs stay the same length in every pose:

![Akaken's 11 states in game, with hurtboxes (green) and hitboxes (red)](evidence/states_contact.png)

**Planned roster (full game):**

- **Kuromori**: a heavy monk in black who fights with slow, armoured strikes (stage 3).
- **Shirokaze**: a fast masked fighter in white, the final boss, who can use Ki moves (stage 4).

Full details: [CHARACTER-SHEET.md](CHARACTER-SHEET.md).

## 6. Story

Every autumn, on the evening of the last harvest moon, the mountain temple of **Yūhi-ji**
holds the Dusk Duel. Any fighter who climbs the thousand steps may challenge the temple's
guardians. Whoever wins a duel before the last lantern burns out earns the right to ring the great
taiko drum.

Akaken is a village kid who trained by punching a makiwara post behind the family rice mill.
Akaken has never beaten anyone who wasn't a fence post. The first guardian at the gate is Aotake,
who has turned away every challenger for ten years by never letting them get close.

The story is told with very little text: a short card before each stage, the fighters' poses,
and the sky growing darker from stage to stage. If you beat the final guardian, you ring the
taiko as night falls and the courtyard lanterns light up one by one. If you lose, the challenger
walks back down the steps, and the rematch prompt is already waiting.

## 7. Gameplay

### 7.1 Goal: why is the player playing?

- **Short term:** bring the opponent's health from 100 to 0 before they do it to you.
- **Long term (planned):** climb the temple ladder by beating four guardians and ring the drum.
- **What the player gets out of it:** the satisfaction of *reading* someone. You see a kick coming,
  block it, and punish it. Every round is short, so a loss feels like a lesson, not a punishment.

### 7.2 Game Mechanics: what actions does the player take?

| Action | Keyboard | Gamepad | What it does (built values, 60 fps) |
|---|---|---|---|
| Walk | A / D or ← / → | D-pad / stick | Forward 90 px/s, backward 70 px/s; you always face the opponent |
| Jump | W / ↑ | D-pad up | Jump speed 330 px/s, gravity 900 px/s²; you can jump over the opponent |
| Crouch | S / ↓ | D-pad down | Smaller hurtbox, so high attacks pass over you |
| **Punch** | J | X | Startup 4 · active 4 · recovery 10 frames · **8 damage** |
| **Kick** | K | A | Startup 7 · active 5 · recovery 16 frames · **14 damage**, longer reach |
| **Block** | L (hold) | RB | Stops all damage from the front; 10 frames of blockstun and a small push back |
| Pause / mute | Esc or P / M, N | Start | Pause the fight; mute music or effects |

**Rules that make the decisions matter:**

- **Risk and reward:** the kick does almost twice the damage of the punch but takes almost twice as
  long. If it whiffs, you are open for 16 frames.
- **Hitstun:** a clean hit freezes both fighters for 4 frames (hitstop), then the victim is stunned
  for 18 frames and pushed away.
- **Interrupts:** if you get hit during your own attack's startup, your attack is cancelled.
- **Fair collision:** only the body core can be hit. Fists, hat brim and headband tails are
  cosmetic and cannot be hit. Hitboxes cover the forearm (punch) or shin (kick), and only during
  active frames. Press F1 to see the boxes.

**CPU opponent (built):** Aotake re-decides every 10 frames, so it reacts late, like a person.
It blocks your attacks 55 % of the time when close, walks in when out of range, backs off when
too close, and kicks 50 % of the time when in range (40-frame cooldown).

### 7.3 Abilities and Power-ups

The current slice has **no power-ups**; it uses only the basic moves above. The full game adds
(planned):

| Ability / power-up | How you get it | Effect |
|---|---|---|
| **Ki meter** | Fills when you land hits (+) and block hits (++). Blocking fills it most, which rewards good reads | Shown under the health bar, 3 segments |
| **Iron Fist** (Akaken special) | Down, forward + Punch, costs 1 Ki segment | A heavy charging punch, 18 damage, armoured through one hit |
| **Guard Break** | Forward + Kick, costs 1 Ki segment | Breaks a block; stops a CPU that only blocks |
| **Counter** | Block in the last 4 frames before a hit lands, costs nothing | "Perfect block": no blockstun, so you can punish at once |
| **Lantern blessing** | One per stage: a lantern glows at the arena edge; touch it | Restores 15 health, then the lantern goes dark (tests whether you spend time to heal) |
| **Taiko rhythm** (final stage) | The temple drum beats every 2 s | Attacks timed on the beat do +25 % damage |

### 7.4 Levels and Challenges

Each stage is a best-of-3 duel at a different spot on the temple grounds. The sky gets darker
from stage to stage.

| # | Stage | Opponent | New challenge | Status |
|---|---|---|---|---|
| 0 | Training yard (practice) | Makiwara post (does not fight back) | Learn spacing and the timing of punch and kick | Planned (makiwara model built in A3) |
| 1 | **Temple courtyard** | **Aotake** | Get past a long-range kicker; learn to block and punish | **Built (one round)** |
| 2 | Lantern bridge | Aotake, rematch | Narrow arena (less room to back off); CPU blocks more often | Planned |
| 3 | Bell tower | Kuromori | Armoured slow hits; you must use Guard Break and spacing | Planned |
| 4 | Drum hall (night) | Shirokaze | Fast boss who uses Ki moves; taiko rhythm bonus | Planned |

Difficulty rises through the CPU's settings, which are already constants in `cpu_controller.gd`:
shorter reaction time, higher block chance, shorter kick cooldown.

### 7.5 Losing or Restarting

- **Lose a round:** your health reaches 0 → K.O. → music stops → input locked for 1.5 s →
  the opponent wins and poses.
- **Double K.O.:** if both fighters hit 0 on the same frame, the round is a draw ("DOUBLE K.O.").
- **Restart:** press Enter on the result screen. The rematch starts at once with full health,
  start positions and the music from the top. Esc quits.
- **Planned:** lose 2 rounds out of 3 and you lose the stage; **Continue** restarts that stage
  (not the whole ladder), so the "one more round" pillar holds.

### 7.6 Player Skills: what would a good player be good at?

1. **Spacing:** standing just outside the opponent's kick reach and stepping in only when it's safe.
2. **Reading:** spotting the start of an attack and blocking in time (the CPU reacts every
   10 frames; a good player reacts faster).
3. **Punishing:** striking right after a blocked or whiffed attack, while the opponent is still
   recovering.
4. **Choosing the right move:** a fast punch when there's little time, a kick when the opponent is
   committed.
5. **Patience:** not mashing. A whiffed kick costs 28 frames in total.
6. **Planned:** managing the Ki meter, and timing perfect blocks and taiko-beat attacks.

## 8. Graphics and Styling

**Style:** flat cel-shaded cartoon, about 5 heads tall, thick dark outline, 3–5 flat colours per
fighter, no texture. Bright fighters stand in front of a darker dusk-purple courtyard, so the
action stays readable (contrast checked with WCAG luminance, see CHARACTER-SHEET).

| Element | Example |
|---|---|
| Arena background: purple sky, red lanterns, temple roof, grey stone | ![Background](godot/art/env/bg.png) |
| Colour-block design sheet used to steer the image model | ![Colour blocks](design/character/colorblock_sheet.png) |
| Storyboard: wide, eye-level gameplay camera | ![Storyboard panel 4](design/storyboard/04-clean-hit.png) |
| Storyboard: Dutch-tilt K.O. close-up | ![Storyboard panel 6](design/storyboard/06-ko-closeup.png) |
| 3D props for future stages (lantern, makiwara, taiko) | ![3D props](evidence/props3d/prop_room_front.png) |

**Palette**

| Role | Hex |
|---|---|
| Dusk sky | `#5A4766` |
| Wall band (behind the fighters) | `#3A3347` |
| Floor stone | `#2B2733` |
| Akaken gi / wraps / belt | `#D9482B` / `#F2E6D0` / `#F5C542` |
| Aotake robe / hat / sash | `#2FA3B0` / `#D8B676` / `#17324D` |
| Outline | `#1E1B22` |

**Camera:** one fixed side view at eye level that shows the whole 640×360 arena (scaled 2× to
1280×720). The fighters never leave the screen. Storyboard: [STORYBOARD.md](STORYBOARD.md).

**Readability rules:** each fighter state is a single static image; the hurt pose always leans
*away* from the attacker; every event also has a visual signal, so the game can be played with the
sound off.

## 9. Music and Sound Effects

| Sound | When it plays | Character |
|---|---|---|
| **MUS-LOOP** | Starts on the title screen and loops during the fight | Sparse taiko pulse and wooden flute: calm focus that tightens |
| **SFX-WHIFF** | An attack's active frames end without contact | Light air swish |
| **SFX-HIT** | A clean hit | Short, dry, bass-heavy impact with no reverb tail |
| **SFX-BLOCK** | A hit lands on a block | Hard wooden clack, clearly different from a hit |
| **SFX-KO** | Health reaches 0 | The heaviest impact; then silence |

**Audio rules (built in `AudioDirector`):**

- Each event sound plays **exactly once** per event. The director only listens to game signals
  and never decides anything itself.
- **Pause:** music ducks −12 dB behind a low-pass filter, a muffled "held breath".
- **K.O.:** music stops at once, so the silence marks the ending.
- **Rematch:** music restarts from the beginning of the loop.
- **M / N** mute music / effects separately, with an on-screen indicator.

**Planned:** one music variation per stage (more drums as the night goes on), a crowd murmur, a
lantern-blessing chime, and the great taiko hit for the ending.

Tools: Stable Audio Open 1.0 (SFX), MusicGen medium (music), run in
`notebooks/generate_audio.ipynb`.

## 10. Technical Description

| | |
|---|---|
| **Engine** | Godot 4.7.2 stable, GL Compatibility renderer |
| **Language** | GDScript |
| **Resolution** | 640×360 viewport, shown at 2× (1280×720) |
| **Target** | Windows 11 PC, keyboard and gamepad |
| **Timing** | Fixed 60 Hz physics tick. All gameplay is counted in frames, which makes it deterministic |

**Architecture**

```
main.gd (round flow: title → intro → fight → ko → result)
 ├── Fighter P1  ◀── PlayerController (reads input → Intent)
 ├── Fighter P2  ◀── CpuController    (seeded RNG → Intent)
 │     fighter.gd: state machine (idle, walk, crouch, jump, punch, kick, block, hurt, ko, win)
 │     fighter_art.gd: one texture + hurtbox/hitbox per state, from data/poses.json
 ├── Effects      (spark / flash / streak, listens to attack_resolved)
 ├── HUD          (health bars, messages)
 └── AudioDirector (listens to signals only; Music and SFX buses)
```

- **Custom kinematics, not the physics engine:** main.gd steps both fighters, *then* checks hits,
  *then* pushes grounded fighters apart. Each attack resolves exactly once as `hit`, `blocked`,
  `whiff` or `interrupted`.
- **Controllers produce an `Intent`** (move, jump, crouch, attack, block), so the player, the CPU
  and scripted tests drive a fighter in the same way. Local 2-player versus only needs a second
  PlayerController.
- **Testing:** a headless test runner (`godot --headless --path godot --script res://tests/test_runner.gd`)
  scripts whole fights frame by frame and checks hits, blocks, K.O. and the sound once-per-event rule.
  `check_props3d.gd` runs 49 checks on the 3D props.
- **Asset pipeline:** pose skeletons and colour blocks (Python, `tools/`) → SDXL + OpenPose
  ControlNet + IP-Adapter on Google Colab → one PNG per state; audio from Stable Audio Open and
  MusicGen; 3D props built in Blender 5.2.2 through the Blender MCP → glTF → Godot.
- **Known limits:** Aotake has only 5 poses (walk and jump reuse other images); the CPU was tuned by
  tests, not yet by playtesting; the generated audio is licensed for non-commercial use only.

**How to run**

```bash
godot --path godot
```

---

## Appendix A — A10 feature status

Added by Claude Code in A10 run 8b, 2026-12-17, at source `77aaa8a`, following the course prompt
*Zelda — Godot design partner for Walker* (`prompts/zelda-gdd.md` in the public Walker repository,
pasted by Zhaohui). The prompt asks to keep five things apart: what a source shows, what is
proposed, what is approved, what is implemented, and what is verified. The A10 handout's four
labels are used here:

| Label | Meaning here |
|---|---|
| **proposed** | Written in this GDD or a brief; not in the game. |
| **implemented** | In the game's code and scenes and reachable in play; no automated test checks the behaviour. |
| **tested** | Implemented, and an automated check exercises it. The check is named, with its latest result. The latest run of all checks is run 8b (`logs/a10_run8b_summary.txt`); every count matches the clean clone in run 8a. |
| **human decision pending** | Something only a person can settle: whether it feels fair, reads clearly or is fun, or a choice Zhaohui has not yet made. Automated checks cannot close it (prompt, "Design and approval boundaries"). |

A tested feature can still carry a pending human decision; both labels are then given. A
**human check** names a verdict Zhaohui gave in play, quoted as given (TEST-REPORT, A10 "HUMAN
CHECK", 2026-12-17, source `77aaa8a`). No result is prefilled, and no automated check counts as a
playtest.

### A.1 Features

IDs are stable from this revision on: G = flow and rules, C = combat, A = CPU, P = presentation,
S = settings and system, X = planned content.

| ID | Feature (GDD section) | Label | Evidence |
|---|---|---|---|
| G-01 | Round flow: title → round call → fight → K.O. → result → rematch on Enter, full health, music from the top (§3, §7.5) | **tested** | `test_runner.gd` `test_ko_once_then_result_and_rematch`, `test_music_follows_the_round` (94 / 0) |
| G-02 | Double K.O. draw message (§7.5) | **implemented** | `main.gd:100` ("DOUBLE K.O."); no test makes both fighters reach 0 on one tick |
| G-03 | Pause with Esc / P, the fight frozen (§3, §7.2) | **tested** | `test_runner.gd` `test_pause_freezes_the_fight`; `audit_pause_fsm.gd` (8 cases, 40 / 0) |
| G-04 | A rematch with no menu in between (pillar "One more round", §2) | **tested** | `test_runner.gd` (rematch on Enter from the result screen); still true with the A10 menus: the start menu appears only at the title (`test_menu.gd`, 26 / 0) |
| G-05 | Fixed 60 Hz tick, deterministic frame-counted gameplay (§10) | **tested** | `test_runner.gd` `test_cpu_is_deterministic_and_attacks`; `test_ai_difficulty.gd` L7 (same seed, same input, same decisions); behaviour tests at 30 / 60 / 144 fps and realtime |
| C-01 | Walk 90 / 70 px/s, always facing the opponent (§7.2) | **tested** | `test_runner.gd` `test_walk_and_facing`, `test_cross_over_flips_facing` |
| C-02 | Jump 330 px/s, gravity 900 px/s², over the opponent (§7.2) | **tested** | `test_runner.gd` `test_jump_arc_and_states`, `test_cross_over_flips_facing` |
| C-03 | Crouch: a smaller hurtbox, so high attacks pass over (§7.2) | **implemented** | crouch art and hurtbox present (`test_runner.gd` `test_every_state_has_art`); no test checks that an attack passes over a crouch |
| C-04 | Punch 4 / 4 / 10 frames, 8 damage; kick 7 / 5 / 16 (§7.2) | **tested**, with a version-1 mismatch | `test_runner.gd` `test_punch_hits_once`, `test_point_blank_attacks_connect`; the kick is measured as frames 0–7 startup, 8–12 active and 13–27 recovery (`test_kick_readback.gd`, `test_anim_states.gd`, `test_kick_edges.gd`), which differs from §7.2 (A.4) |
| C-05 | Block stops frontal damage, with blockstun and push back (§7.2) | **tested** (no damage); **implemented** (blockstun length) | `test_runner.gd` `test_block_takes_no_damage`; the 10-frame blockstun has no check of its own |
| C-06 | Each attack resolves once as hit / blocked / whiff / interrupted; startup is interrupted by a hit (§7.2, §10) | **tested** | `test_runner.gd` `test_every_attack_resolves_exactly_once` (hit 17, blocked 5, whiff 2, interrupted 9), `test_held_attack_starts_once` |
| C-07 | Hitstop 4 frames on a clean hit; hurt pushes away from the attacker (§7.2) | **tested** | `test_runner.gd` `test_hurt_pushes_away_from_attacker`; the hitstop hold is measured in `test_hit_spark_state.gd` (36-tick lifetime + the hitstop ticks) |
| C-08 | Fair collision: only the body core can be hit, hitboxes only on active frames; F1 shows the boxes (§7.2) | **tested** (boxes); **implemented** (F1 view) | `test_runner.gd` `test_out_of_range_whiffs`, the hurtbox checks, `test_every_state_has_art` |
| A-01 | CPU FSM: five states, decisions on a fixed period, lines at 30 / 90 px with a buffer, BLOCK held 20 ticks (§7.2, replacing `CpuController`) | **tested**; one **known limitation** | `test_ai_fsm.gd` 32 / 0, `test_pins_a9.gd` 21 / 0; `test_ai_chatter.gd` C3 fails in the P1-still scenario (3.1 flips per 600 ticks against 3; A9 N32, accepted by Zhaohui) |
| A-02 | Read-only `current_state` for tests (A10 brief, A4) | **tested** | `test_fsm_current_state.gd` 5 / 0 |
| A-03 | Difficulty easy / normal / hard: block, kick, cooldown and decision period per level; low health +0.2 block / −0.2 kick; default normal (§7.4 "difficulty rises through the CPU's settings"; A10 brief Revisions 2-3) | **tested**; human check given | `test_ai_difficulty.gd` 25 / 0; human check: "hard版明显难" ("hard is clearly harder") |
| A-04 | F2 AI debug view (A9) | **tested** | `test_ai_debug.gd` 10 / 0 |
| A-05 | The CPU as an opponent: fair, readable, fun to play against (pillar "Read the opponent") | **human decision pending** | No automated check can show it (A10 handout, technique table). Zhaohui's verdict "这些都没有问题" covered the flow, the settings, the looks and the levels; it did not name fairness or fun. |
| P-01 | One static image per state, facing the opponent (§5, §8) | **tested** | `test_runner.gd` `test_every_state_has_art`; `fighter.gd` `_update_sprite()` |
| P-02 | Hit feedback: the A5 hurt flash, the A6 hit sparks and embers, the A7 lantern flame and kick arc (version 1 said "drawn in code", §4) | **tested** | `test_hurt_flash.gd` 69 / 0 at 30 / 60 / 144; `test_materials.gd` 96 / 0; `test_hit_spark_config` / `_state`, `test_embers_config` / `_state`; `test_lantern_readback`, `test_kick_readback`, `test_anim_states`, `test_kick_edges`, `test_pins_a7` |
| P-03 | Sound: one sound per event, the final hit plays hit then K.O. (§9) | **tested** | `test_runner.gd` `test_one_sound_per_event`, `test_final_hit_sounds_hit_then_ko` |
| P-04 | Music: ducks −12 dB with a low-pass on pause, stops at K.O., restarts on rematch (§9) | **tested** | `test_runner.gd` `test_music_follows_the_round` |
| P-05 | Mute M / N with an on-screen indicator; muting never changes the fight (§9) | **tested** (fight unchanged); **implemented** (indicator) | `test_runner.gd` `test_mute_never_changes_the_fight`; the indicator is drawn by `hud.gd`, with no check of its own |
| P-06 | Whether hits, blocks and whiffs read and sound distinct (pillars "Every hit is felt", "Read the opponent") | **human decision pending** | Audio picks were made by measurement (TEST-REPORT A2); a headless run draws nothing and plays nothing |
| S-01 | Settings persist across a restart: music mute, effects mute, difficulty (A10 brief, decision 3, Revision 3) | **tested**; human check given | `test_settings_store.gd` T1–T8, 40 / 0 at 30 / 60 / 144 / realtime; human check: settings kept across a relaunch ("对，和之前一样") |
| S-02 | The save rules: missing, corrupt, newer-version and unwritable files (A10 brief "Save rules", A13) | **tested** | `test_settings_store.gd` T2–T6; mutation (a newer-version file allowed to be overwritten) fails T4 |
| S-03 | Start menu (Start / Difficulty / Prop Room / Quit) and pause menu (Resume / Quit to Title / Quit), keyboard only, focus on Start, accessible names; Quit hidden on Web (§4 "menu screens", planned in version 1) | **tested**; human check given | `test_menu.gd` M1–M8, 26 / 0; human check: "没有问题" |
| S-04 | 3D props in the game: the A3 prop room opened from the start menu, orbit camera, Esc back; view-only (§4 "not yet in the 2D game") | **tested**; human check given | `test_prop_room.gd` R1–R6, 18 / 0; `check_props3d.gd` 49 / 0. No 3D collision: A4 specified none (A10 brief R6-1) |
| S-05 | Gamepad controls (§2, §7.2) | **implemented** | input map built in `godot/game/controls.gd` (joypad buttons and stick); no test presses a joypad event, and no gamepad was used in the human check |
| S-06 | Web export, Compatibility renderer, GDScript only (A10 decisions 1-2) | **implemented** (preset, pack); **proposed** (a playable Web build) | `godot/export_presets.cfg`; `--export-pack` gives 173 files (`logs/a10r7_pack_listing.txt`); `--export-release` fails without templates (`logs/a10r7_export_release.log`). Claimed state: source-ready, not export-ready |
| S-07 | Local 2-player versus (§2, §10) | **proposed** | the `Intent` controller design allows it (§10); no second `PlayerController` is in the game |
| X-01 | Mode select (Ladder / Versus / Practice), best-of-3 rounds, Continue (§3, §7.5) | **proposed** | not built |
| X-02 | Stages 0, 2, 3, 4: training yard, lantern bridge, bell tower, drum hall (§7.4) | **proposed** | not built; the makiwara model exists (A3) and is shown only in the prop room |
| X-03 | Kuromori and Shirokaze (§5) | **proposed** | not built |
| X-04 | Ki meter, Iron Fist, Guard Break, Counter, Lantern blessing, Taiko rhythm (§7.3) | **proposed** | not built |
| X-05 | Story cards before each stage; the taiko ending (§6) | **proposed** | not built |
| X-06 | Per-stage music, crowd murmur, lantern chime, the great taiko hit (§9) | **proposed** | not built |

Totals: 37 features, each counted once by its first label. 24 are *tested* (on all or part of
the feature), 4 are *implemented* (G-02, C-03, S-05, S-06), 7 are *proposed* (S-07, X-01 to
X-06), and 2 are *human decision pending* only (A-05, P-06).

### A.2 Human gates (prompt, "Design and approval boundaries")

The prompt names four human gates: vision, systems, world, scope. Each gate record names the
person, the date and the revision reviewed. This repository has no such record for the GDD.
Zhaohui's design decisions are recorded in the briefs (A9 and A10, "— Zhaohui" sections), which
are decisions, not GDD gate sign-offs. **All four gates: human decision pending.** No agent signs
a gate.

### A.3 The prompt's eighteen sections, against this GDD

This GDD keeps the A4 course template (sections 1–10). It was not restructured, because the
prompt says to preserve existing human edits. Where each of the eighteen sections lives:

| Prompt section | Here |
|---|---|
| metadata | header block |
| vision, pillars, core loop | §2 |
| characters | §5 |
| narrative, world | §6 (story and setting) |
| mechanics, progression | §7.2, §7.3, §7.4 |
| art direction | §8 |
| sound and music | §9 |
| technical | §10 |
| features | §4 and A.1 above |
| player-experience goals | §7.1 and §7.6 as written; no goal has an ID of its own |
| systems | §10 (architecture) as written |
| out of scope | **missing**; the nearest is the "Planned" rows, which are proposed, not out of scope |
| risks | **missing** in the GDD; the briefs and TEST-REPORT "Honest limitations" hold them |
| open questions | **missing**; the A10 brief's **[OPEN]** items stand in for them (F2, the `make_starter.sh` guard) |

Writing the missing sections is design work, and the prompt leaves it to the human designer:
**human decision pending**.

**Art direction provenance**, which the prompt asks for. Images in §8 and elsewhere:

| Image | Kind | Source, licence |
|---|---|---|
| `evidence/flow/04_hit.png`, `evidence/flow_contact.png`, `evidence/states_contact.png` | in-engine capture | the game; the art inside is generated (below) |
| `godot/art/env/bg.png` | generated asset, used in the game | SDXL base 1.0 (CreativeML Open RAIL++-M), SOURCES.md |
| fighter state images | generated assets, used in the game | SDXL + OpenPose ControlNet + IP-Adapter, SOURCES.md, ASSET-LOG.md |
| `design/character/colorblock_sheet.png`, `design/character/silhouette.png` | mock-up (design input, drawn by `tools/`, not generated) | Claude Code's scripts, SOURCES.md |
| `design/storyboard/*.png` | mock-up | `tools/make_storyboard.py`, SOURCES.md |
| `evidence/props3d/prop_room_front.png` | in-engine capture | the A3 props, built in Blender through the Blender MCP; SOURCES.md, Assignment 3 |
| Music and the four sound effects | generated assets | MusicGen medium (CC-BY-NC 4.0 weights), Stable Audio Open 1.0 (Stability AI Community License); non-commercial |

### A.4 Where version 1 no longer matches the build

These differences are reported here, not edited into §1–10 (prompt step 8). Which text is right
for the GDD is Zhaohui's decision.

| Version 1 says | The build now | Since |
|---|---|---|
| §7.2: kick startup 7, active 5, recovery 16 (28 frames) | frames 0–7 startup, 8–12 active, 13–27 recovery: 8 / 5 / 15, also 28 frames in total | A7 brief (from the code) |
| §7.2: the CPU blocks 55 %, kicks 50 %, has a 40-frame cooldown, decides every 10 frames (`CpuController`) | `CpuFsm`. At the default level, normal: block 45 %, kick 55 %, cooldown 12, decision 10 (easy and hard in A-03) | A9 (FSM), A10 Revisions 2-3 (levels) |
| §7.4: difficulty from constants in `cpu_controller.gd` | three levels in `cpu_fsm.gd`, chosen on the start menu and saved | A10 |
| §3, §7.5: Enter starts from the title; Esc quits from the result | a start menu with keyboard focus; on Web, Esc on the result returns to the title (no quit in a browser) | A10 |
| §4: menu screens planned | start and pause menus built (S-03) | A10 |
| §4, §8: 3D props not yet in the 2D game | in the game through the Prop Room entry, view-only (S-04) | A10 |
| §4: effects drawn in code | A6 particle sparks and embers, A5 hurt flash shader, A7 clips (P-02) | A5–A7 |
| §2, §10: target Windows PC | A10 target Web (Compatibility); source-ready, not export-ready (S-06). Desktop runs as before | A10 |
| §10: architecture lists `CpuController` and the test command `godot --headless --path godot --script res://tests/test_runner.gd` | P2 runs on `CpuFsm`; checks run through `scripts/run-test.sh` (README) | A9 |
| §10 "Known limits": the CPU was tuned by tests, not yet by playtesting | Zhaohui played all three levels in A10 (human check); the design values were never tuned to pass a test | A10 |

### A.5 Scope

The prompt's CORE > 40 % warning needs features tagged CORE, and this GDD has no CORE tags, so
the ratio is not computed. Of the 37 features above, 7 are *proposed* only, all of them planned
content for the full game (X-01 to X-06, S-07). Whether they stay in scope is Zhaohui's
decision: **human decision pending**.
