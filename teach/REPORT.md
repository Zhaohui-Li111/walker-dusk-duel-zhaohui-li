# REPORT — teaching a finite state machine for a fighting-game CPU

> **Author: Claude Code** (2026-12-12), for Zhaohui's review. Sources: `CHANGE-BRIEF.md` (the
> learner, objectives, exercise plan and predictions are Zhaohui's, quoted and attributed here,
> not rewritten), `TEST-REPORT.md` (Assignment 9) and the logs it cites. **One tryout was held
> (2026-12-12, a CSYE 7270 classmate, `teach/TRYOUT-RECORD.md`)**, reported to Claude Code by Zhaohui
> in summary; statements about learners beyond that one report are predictions, labelled as such.

## 1. The learner, the objectives, and the progression

**Learner** (Zhaohui, brief "The learner"): a Godot learner with beginner game-development
experience who knows GDScript basics, nodes and scenes, basic character control and simple
game-state management, can read the existing CPU controller, but cannot yet design a
well-structured FSM alone.

**Objectives** (Zhaohui, brief "Learning objectives", verbatim): after the tutorial, the learner can

1. understand the basic concept of a finite state machine, and identify the states, events and
   transition conditions in a game AI;
2. refactor traditional if/elif decision logic into a clearly structured FSM;
3. design sensible transition rules from the opponent's distance, attack behaviour and the
   character's state;
4. implement repeatable AI decision logic in Godot and GDScript;
5. verify the AI's state transitions, behaviour correctness and determinism with automated tests.

**Context** (Zhaohui, design advice 3): A9 is the first implementation stage of the A8 pitch's
AI-opponent feature. The FSM the learner builds is the CPU the game ships (`godot/fighter/cpu_fsm.gd`
is byte-identical to `teach/solution/ai/cpu_fsm.gd`; `teach/tools/make_starter.sh` refuses to
build a starter otherwise).

**Progression.** Zhaohui mapped objectives to exercises (brief, Revision 2, answer 11):
objectives 1–2 → exercise 1, 3 → exercise 2, 4–5 → exercise 3. How the starter realises it:

| Exercise | The learner writes (region in `ai/cpu_fsm.gd`) | Given | Its check | Why this order |
|---|---|---|---|---|
| 1 State structure | `EXERCISE 1a` the starting state; `1b` `read()`, the update function: count reads and cooldown, reject an illegal state, decide every 10 reads, return the state's action | the `State` enum, constants, the `_decide`/`_enter`/`_act` stubs | `ex1_state_structure.gd`, 9 checks | a machine that is always in one known state and only changes on its clock comes before any rule; without it, nothing else can be observed |
| 2 Transitions | `EXERCISE 2` `_decide()`: the rules, in priority order, entering exactly one state | `dist`, the opponent, `rng`, and `_enter()` (which starts the kick cooldown, so rule 2 is testable) | `ex2_transitions.gd`, 10 checks | the rules are the technique's core and can be judged by *which state was chosen* before any state does anything |
| 3 Decisions | `EXERCISE 3` `_enter()` (BLOCK held 20 reads, one kick press pending) and `_act()` (each state's `Intent`) | the working machine and rules; three scenario scenes; fixed seeds | `ex3_actions.gd`, 13 checks | the separation of *deciding* from *acting* (learner challenge 3) is made visible last, when deciding already works; determinism is checked on the finished whole |

Each check runs the scenario scenes in the real loop and never calls the learner's functions; P1
is driven by key events. Each fails only on its own exercise: run on partial starters, ex2 and
ex3 pass or fail exactly as their exercise is solved or not (TEST-REPORT, "Exercise checks").

## 2. Implementation analysis

### Architecture

```mermaid
flowchart LR
    M["main.gd / arena.gd<br/>physics tick, 60 Hz"] -->|"step()"| F["Fighter (P2)"]
    F -->|"read(f), every tick"| C["CpuFsm"]
    C -->|"every 10th read: _decide()"| R["rules 1, 2, 3<br/>priority order"]
    R -->|"_enter(state)"| C
    C -->|"_act(): Intent"| F
    C -.->|"history, state, reason<br/>(read only)"| V["AiDebug (F2)"]
```

- **One controller, one writer.** `CpuFsm` (`RefCounted`) replaces the if/elif `CpuController`
  as P2's controller (`main.gd:37`, `:94`; two lines). It reads both fighters and returns an
  `Intent`; it writes nothing else (R12 scans the source). The old `CpuController` and its tests
  are unchanged (option B).
- **Five states** (`IDLE`, `APPROACH`, `RETREAT`, `BLOCK`, `KICK`), one current state, one
  decision every 10 reads (`BLOCK` held 20). Between decisions `read()` only counts down and
  repeats the state's action, so a decision is an event on a clock, not a per-frame re-evaluation.
- **Rules in Zhaohui's priority** (opponent attacking → low health → distance → cooldown), each
  chance rolled once, only where a rule calls for it, on the FSM's own seeded generator: same
  seed and same input → same fight (R10, pin 3, ex3 check 5). Distance has two lines since brief
  Revisions 7-8: retreat inside 30 px, approach outside 90 px, keep the last movement in between.
- **Illegal state:** back to `IDLE` at once, counted, `push_error()`, empty `Intent` (R11, ex1
  check 6).
- **Debug view** (`godot/game/ai_debug.gd`, F2 / Fn+F2): state, rule, next decision, cooldown,
  `LOW HP`, the 30 / 90 / 150 px lines. It only reads: a mutant that let it write the cooldown changed
  the fight and was caught (D6).
- **Teaching projects.** `teach/solution` and `teach/starter` are standalone greybox Godot
  projects (rectangles, the engine's default font; no art or sound), with the game's `Fighter`
  states and frame data, three scenario scenes (far opening, close exchange, low health) and the
  old if/elif CPU beside the FSM for comparison (`arena.gd`'s `use_if_else`). The starter is
  generated, never edited by hand.

### Measured cost

Budget (Zhaohui): 0.5 ms (500 µs) per agent per frame at the most agents (2). Measured with the
A6 cost-script method, three fresh processes (TEST-REPORT, "Price"):

| | Per agent per frame | Of the budget |
|---|---|---|
| Frame-time difference, 2 agents vs none (median), before Revision 7 | 5.5–12.5 µs | 1.1–2.5 % |
| The same, after Revision 7 (slowed machine; TEST-REPORT) | 2.5–30 µs | 0.5–6 % |
| `read()` alone, mean / slowest, before Revision 7 | about 3 µs / 32 µs | 0.6 % / 6.4 % |
| The same, after Revision 7 | 8–16 µs / 54–193 µs, **once 1585 µs** | 1.6–3.2 % / 11–39 %, **once 317 %** |
| Frame-time difference per agent, Revision 8 (lines 30 / 90) | 5.5–6.5 µs | 1.1–1.3 % |
| `read()` alone, mean / slowest, Revision 8 | 3.0–3.3 µs / 14–25 µs | 0.6–0.7 % / 2.8–5 % |

Cost is not a limit for this technique at this scale: a decision is a handful of comparisons six
times a second. One exception is recorded, not explained away: after Revision 7, one cost run in six
had a single `read()` of 1585 µs, over the 500 µs budget, and that run failed its budget check
(`logs/godot_cost_ai_60fps_r7_run1.log`). The old FSM, run under the same conditions, never went
above 38 µs. It did not recur at Revision 8, with the machine back to its earlier speed; the cause is
not established.

### Limits

- **State chatter (predicted failure 2) happened, and still does in one scenario.** With one
  60 px line, every `APPROACH` ↔ `RETREAT` flip was that line (near and no kick → retreat;
  middle → approach): 9.6–18.1 flips per 600 ticks against Zhaohui's limit of 3 (brief N28).
  Zhaohui changed the rule to two lines with the last movement kept between them: 50 / 70 px
  (Revision 7) gave 4.0–8.6, then 30 / 90 px (Revision 8, chosen from four measured
  candidates) gives 3.1 / 2.0 / 2.3. P1 standing still still sees 3 flips in 589 ticks, 3.1 per
  600, so the chatter check fails in that scenario (brief N32). Nothing was tuned;
  Zhaohui accepted it as a known limitation ("N32就这样吧").
- **Kicks that cannot land.** A `KICK` chosen at middle distance against a blocking opponent
  misses from 73 to 150 px (Aotake's kick reaches 72.18 px; brief N16). Allowed by the rules,
  kept as written.
- **Probability checks are coarse.** A margin of at least ± 0.12 avoids false failures, so
  0.55 → 0.25 is caught but small drifts are not.
- **Behaviour against the old CPU** (one 900-tick scripted segment, `test_pins_a9.gd`): the old
  CPU kicks 9 times, blocks 2, walks 5 and wins unhurt; the FSM at Revision 8 kicks 11, blocks 2
  (6 before Revision 8), walks 14 and wins at 84 HP. A design difference under option B; not tuned.
- **Headless is not play.** Whether the CPU reads as a fair, natural opponent was judged by
  Zhaohui in play: "我玩了，没问题" before Revision 7, and on the 30 / 90 px rule, debug view and
  play, "两样都没问题" (Revision 8). Not by a learner.

## 3. Predicted learner challenges, beside the evidence

One tryout (section 3a below). Apart from it and the fresh-clone walkthrough (Zhaohui, the tutorial's
author, not a learner; noted in the column), the right-hand column is what the starter and the checks were built
to show, measured on the generated starter and partial starters; it is **not** evidence about
learners.

| Predicted challenge (Zhaohui) | How the material addresses it | Evidence so far |
|---|---|---|
| 1 Confusing states with transition conditions; not knowing when the state should change | states are an enum given in the starter; *when* is one place, `read()`'s 10-read clock (exercise 1) | ex1 checks 3 and 5 name the clock: `FAIL [3] the first decision is on read 10, counted from 0 (got no decision in 200 reads)` (starter). In Zhaohui's fresh-clone walkthrough the old HINT for check 3 was misread twice (decrement first, then decide): reworded, see TEST-REPORT. Zhaohui then passed ex1 9 / 0 |
| 2 Not knowing how to set priority when several conditions hold | exercise 2 alone; each failure prints the situation and the states the rules allow | `first: read 20, 50 px, P1 kick (attacking), P2 100 HP, cooldown 0, last move APPROACH: chose IDLE; allowed ["BLOCK", "APPROACH"]` (partial starter). In the walkthrough Zhaohui passed ex2 on the first run once the file parsed: the priority messages were not read |
| 3 Mixing decisions with the fighter's actions | deciding (`_decide`) and acting (`_act`) are separate exercises; the FSM writes only an `Intent` | ex2 passes with `_act()` still a stub (partial starter, 10 / 0); the debug-view mutant shows what a second writer does |
| 4 Not seeing why a fixed seed is needed | ex3 check 5 runs the same scene and seed twice and compares every read | passes on the solution; its hint names the global generator and the clock. No learner has yet met it failing; in the walkthrough ex3 passed 13 / 0 on the first run |

**Not predicted, seen in the walkthrough** (`teach/DEBUGGING.md` Part 5): the environment, not
the technique, caused most of the breaks (not timed separately). Git Bash was hard to find on Windows 11 (→ tutorial E8), and
spaces in a tab-indented file broke the parse four times, with an error that named the test and
not the learner's file (→ E9). In exercise 3 the `Intent`'s fields were not in the tutorial (→ E10).

Predicted implementation failures (Zhaohui), against what happened:

| Predicted failure | What happened |
|---|---|
| 1 Behaviour regression | the FSM is measurably different from the old CPU (more blocks, more walking); recorded, not a pass condition under option B |
| 2 State chatter | **happened**: 9.6–18.1 flips per 600 ticks against a limit of 3; cause is the rules, not the code. Two lines: 4.0–8.6 at 50 / 70 px (Revision 7), 2.0–3.1 at 30 / 90 px (Revision 8), **still over the limit in one scenario** |
| 3 Lost determinism | did not happen: same seed and input gave identical decisions in every repeat (R10, pin 3, D6, ex3) |
| 4 Test regression | did not happen: all earlier suites kept their counts |
| 5 Cost | per frame, did not happen (about 1.2 % of the budget at Revision 8); at Revision 7, on a slowed machine, one run in six had a single `read()` of 1585 µs, over the budget; not seen at Revision 8, cause not established |

### 3a. The tryout (2026-12-12)

From `teach/TRYOUT-RECORD.md`, filled in from what Zhaohui told Claude Code in chat. A CSYE 7270
classmate, on their own computer, attempted exercises 1, 2 and 3 in about half an hour. Zhaohui
helped once, warning that tab-type indentation errors are easy to make. Whether the checks
finished at 0 failed, the classmate's own words, and the revision used were not recorded. The
feedback, as Zhaohui summarised it: hesitation over `IDLE` as the initial state; unsure of the
order of the `ticks_to_decision` countdown (a FAIL appeared); after reading the FAIL and HINT,
a clearer understanding of what the check required.

Against the predictions: challenge 1 (*when* the state changes) was seen, as it was in the
walkthrough; challenges 2–4 were not reported. One person, reported second-hand: weak evidence
that the exercise 1 check messages help, and that the decision clock is where exercise 1 is hard.

**Tutorial change in response:** E11 (why the AI starts in `IDLE`) and E12 (decide first, then count
down, with a table of calls and `ticks_to_decision`) in exercise 1, suggested by Claude Code and
adopted by Zhaohui (`teach/TRYOUT-RECORD.md` section 6). Whether they help is untested: no one has
used the tutorial since.
