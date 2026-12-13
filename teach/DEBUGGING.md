# DEBUGGING — the FSM tutorial

> **Author: Claude Code** (2026-12-12), from the A9 session record, the commit messages and the
> logs cited in each entry. For Zhaohui to review. Every entry is a failure that actually
> happened. Part 1: while the FSM and its checks were built (agent mistakes, caught).
> Part 2: deliberate bugs (mutants) and what the checks printed. Part 3: what each exercise check
> prints on unfinished code. Part 4: the tryout. Part 5: following the tutorial from a fresh
> clone.

Run a check from the repository root (Git Bash):

```bash
GODOT_PROJECT=teach/starter scripts/run-test.sh ex1_state_structure.gd 60
```

The log is `logs/starter_ex1_state_structure_60fps.log`. Read it from the top: one `PASS` or
`FAIL` line per assertion, a `HINT:` under each `FAIL`, and the last line `N checks, M failed`.
Exit code 0 = all passed, 1 = something failed.

**First, tell the two kinds of failure apart.**

| The log shows | Meaning | Where to look |
|---|---|---|
| `FAIL [...]` lines, then `N checks, M failed` | your FSM ran and did something the rules do not allow | the `HINT:` line, then the exercise region it names |
| `SCRIPT ERROR: Parse Error: ...` and **no** `PASS`/`FAIL` lines | the code did not compile, so nothing ran | the file and line after `at: GDScript::reload (...)` |
| `ERROR: CpuFsm: illegal state 99; back to IDLE` | expected: ex1 check 6 puts an illegal state in on purpose | nothing; it is `push_error()`, which prints `ERROR:`, not `SCRIPT ERROR` (probed 2026-12-12, brief N21) |

---

## Part 1 — failures that happened (agent mistakes caught while building; 1.9 in play)

### 1.1 "Cannot infer the type of … variable"

- **Symptom.** The run exits 1 with no `PASS`/`FAIL` lines at all.
- **Revealed by.** Nine variables in five files during this assignment, for example:
  ```
  SCRIPT ERROR: Parse Error: Cannot infer the type of "at" variable because the value doesn't have a set type.
     at: GDScript::reload (res://tests/ex1_state_structure.gd:61)
  ```
  Also `"keys"` (`godot/tests/test_pins_a9.gd`), `"walked_in"`, `"got"`, `"lines"`
  (`test_ai_fsm.gd`), `"low"`, `"x"`, `"ox"` (`godot/game/ai_debug.gd`) and `"active"`
  (`teach/solution/fighter/fighter.gd:237`).
- **Cause.** `:=` asks GDScript to infer a type. The value came from something without a fixed
  type: a `Dictionary` lookup (`a["startup"]`), an untyped variable (`var fsm = spy.fsm`), or
  an expression built on one. Godot then refuses to load the whole script, so no check runs.
- **Fix.** Name the type: `var at: int = fsm.reads`, `var active: bool = frame > a["startup"] ...`.
  In your FSM this happens most often with `var x := some_dict["key"]`.

### 1.2 "Identifier "CpuFsm" not declared in the current scope"

- **Symptom.** A new script with `class_name CpuFsm` exists, but every script that names
  `CpuFsm` fails to load.
- **Revealed by.**
  ```
  SCRIPT ERROR: Parse Error: Identifier "CpuFsm" not declared in the current scope.
  ERROR: Failed to load script "res://game/main.gd" with error "Parse error".
  ```
- **Cause.** Godot finds `class_name`s through a class cache in the project's `.godot/` folder.
  A headless run does not rebuild it.
- **Fix.** Import once after adding or renaming a `class_name`, and after cloning:
  `godot --headless --path teach/starter --import`.

### 1.3 A check that passed on nothing

- **Symptom.** A check meant to count decisions by state found none, and an assertion about
  ticks after a kick had nothing to test.
- **Revealed by.** `godot/tests/test_ai_fsm.gd`, first full run (Step 2b):
  ```
  FAIL [R9] KICK was decided where P2 could act (0 times)
  FAIL [R9] BLOCK was decided where P2 could act (0 times)
  FAIL [R9] APPROACH was decided where P2 could act (0 times)
  FAIL [R9] RETREAT was decided where P2 could act (0 times)
  ```
- **Cause.** A bug in the test, not the FSM. The per-tick log was cleared at the start of each
  round, so the records of earlier rounds had nothing to join with. The cooldown assertion that
  read the same log was passing on zero samples.
- **Fix.** Attach each round's tick records to that round's reads before the round ends
  (`_with_ticks`). The lesson the exercise checks keep: every count is asserted to be greater
  than zero (`seen.get(s, 0) > 0`, `n > 0`, `blocks > 0`). A check that passes on nothing proves
  nothing.

### 1.4 Too few samples to measure a chance

- **Symptom.** The kick chance at middle distance could not be checked.
- **Revealed by.** The same run:
  ```
  FAIL [R4] kick middle: at least 30 samples to measure chance 0.50 (got 11)
  FAIL [R7] kick middle low: at least 30 samples to measure chance 0.30 (got 9)
  ```
- **Cause.** The middle-distance kick needs P1 to be *blocking* at 60–150 px with the kick ready.
  P1's random actions rarely produce that.
- **Fix.** Add a scenario that produces the situation: P1 holds block (`block_wall_round`, seeds
  401 and 402). The rule's numbers (0.5 and 0.3) were not changed, and the 30-sample minimum and
  the tolerance were not widened. The exercise checks use the same scenario (`"block"` mode in
  `check_base.gd`).

### 1.5 Same seed, different decisions — because the input differed

- **Symptom.** A determinism check failed with the FSM unchanged.
- **Revealed by.** `godot/tests/test_ai_debug.gd`, first run (Step 2c), D6 ("identical decisions
  with the view on and off").
- **Cause.** The run with the view on pressed F2 once more than the reference run, and that key
  event shifted P1's scripted input by 4 ticks. Same seed, different input, different fight.
- **Fix.** The reference run presses F12 (bound to nothing) at the same moment, so both runs get
  the same input timing (commit `3efb96b`). For your FSM: *repeatable* means same seed **and**
  same inputs on the same ticks. If two runs differ, compare their inputs before suspecting the
  random generator.

### 1.6 An exercise check that depended on a later exercise

- **Symptom.** With exercises 1 and 2 solved and 3 still stubbed, ex2 failed on rule 2.
- **Revealed by.** A partial starter (Step 3):
  ```
  FAIL [2] low health, kick cooling down, near: RETREAT (0 decisions, 0 not allowed)
  ```
- **Cause.** Rule 2 needs the kick to be cooling down. The cooldown is started in `_enter()`,
  which was all of exercise 3, so it was never started and rule 2 never came up.
- **Fix.** Starting the cooldown is now given in the exercise 3 stub
  (`teach/tools/stubs/3.stub`). With ex1 and ex2 solved, ex2 passed 9 / 0; since the two-line
  rule (brief Revision 7) added the buffer check it passes 10 / 0
  (`logs/partial_ex12done_ex2_transitions_60fps.log`).
- **The same failure again (brief Revision 8).** With the retreat line moved to 30 px, the same
  line came back on the partial starter: with exercise 3 stubbed P2 stands still, and P1's random
  rounds no longer brought it within 30 px. The check now adds a low-health round where P1 holds
  walk toward P2 and stays in contact (`check_base.gd`, mode `press`); rule 2 then has 28 decisions
  on the partial starter and ex2 passes 10 / 0. Lesson for the check: a rule that needs a narrow
  situation needs a scenario that produces it on purpose, not by chance.

### 1.7 A design claim the measurement did not support

- **Symptom.** The first scenario 3 check, "below 25 HP, P2 retreats more", failed on the
  solution.
- **Revealed by.** `ex3_actions.gd`, first run on the solution (Step 3):
  ```
  FAIL [6 low] against a blocking P1, P2 retreats more below 25 HP: 0.34 of decisions vs 0.44 at full health
  ```
- **Cause.** Not a code bug. Against a blocking P1, a lower kick chance also means more
  *middle-distance* `APPROACH` (a failed kick roll there approaches), so the retreat share does
  not rise.
- **Fix.** The numbers were not tuned (brief, implementation note). The check now tests the rule
  itself, "blocks more often when attacked below 25 HP": 0.77 vs 0.64 on the solution
  (`logs/solution_ex3_actions_60fps.log`). The retreat shares are printed as a `NOTE`, not
  checked. Zhaohui then dropped the claim ("我觉得可以不留", brief Revision 5).

### 1.8 A check that reported the wrong value

- **Symptom.** On the starter, ex1 check 6 sets the state to 99 and should report what came back,
  but it reported `-1`, the starter's own starting value.
- **Revealed by.** `logs/starter_ex1_state_structure_60fps.log`, while this file was being
  written: `FAIL [6] the next read puts the FSM back in IDLE (got ILLEGAL(-1))`.
- **Cause.** A bug in the check. It found "the next read" with the FSM's own counter `reads`,
  which an unfinished `read()` never increases. It looked at read 0, not at the read after the
  change.
- **Fix.** The check counts the reads the game actually made (`spy.obs.size()`). It now prints
  `(got ILLEGAL(99))`. On the solution it is still 9 / 0. The lesson: a check must not measure
  the learner's code with the learner's own counters.

### 1.9 F2 did nothing in play

- **Symptom.** In the windowed game, Zhaohui pressed F2 and the debug view did not appear
  (2026-12-12, the first look at the view on screen).
- **Revealed by.** Zhaohui's eyes, and the game's console log: it never printed `ai_debug: on`,
  which the view prints on every toggle. So the key never reached the game. The headless test
  sends an F2 key event and passes (`test_ai_debug.gd`, D2), and nothing else in the game handles
  F2, so the code was not the cause.
- **Cause.** The laptop's top row sends media keys by default. F2 alone is not the F2 key.
- **Fix.** Press **Fn+F2**. Zhaohui did, the view appeared, and the same log then read
  `ai_debug: on`, `ai_debug: off`, `ai_debug: on`. No code change; the README's
  controls table now says so. A headless check cannot catch this: it sends the key event the
  keyboard failed to send.

---

## Part 2 — deliberate bugs (mutants) and what the checks printed

Each was put in by hand (in the game's CPU code or its debug view), run once, then restored. The logs are kept.

| Bug put in | Check | What it printed | Log |
|---|---|---|---|
| `KICK_CHANCE` 0.5 → 0.6 (the old CPU, before the FSM) | `test_pins_a9.gd` | `FAIL [pin 2] P2 kicks entered = 9 (got 10)` and 9 more; 10 of 19 failed | `logs/godot_mutation_a9_kick_chance_60fps.log` |
| `BLOCK_CHANCE` 0.55 → 0.25 | `test_ai_fsm.gd` | `FAIL [R6] block: chosen 21 of 66 = 0.32, brief 0.55 (tolerance 0.18)` | `logs/godot_mutation_a9_block_chance_60fps.log` |
| `DECISION_TICKS` 10 → 5 | `test_ai_fsm.gd` | `FAIL [R1] the first decision is on read 10 (got 5)`; `FAIL [R2] ... (2059 wrong)` | `logs/godot_mutation_a9_decision_ticks_60fps.log` |
| the debug view sets the FSM's cooldown to 0 while drawing | `test_ai_debug.gd` | `FAIL [D6] ... (55 vs 54)`, first difference at decision 9: `KICK` with the view on, `RETREAT` off | `logs/godot_mutation_a9_view_writes_60fps.log` |

The last row is the bug in learner challenge 3 (mixing decisions with what the character or the
view does). A view that *writes* to the AI changes the fight. The view must only read.

A small shift is not caught. The chance checks use wide margins (at least ± 0.12) so that a
correct FSM does not fail by bad luck. So 0.55 → 0.25 was caught, but a shift smaller than the
margin cannot be (by construction; no such mutant was run).

---

## Part 3 — what each check prints on unfinished code

These are real runs of the three checks on the generated starter and on two partial starters
(`teach/tools/make_starter.sh <dir> 2 3`: only exercise 1 solved; `... 3`: exercises 1 and 2
solved). Each check fails only on its own exercise, and never with `SCRIPT ERROR`.

| Project | ex1 | ex2 | ex3 |
|---|---|---|---|
| solution | 9 / 0 | 10 / 0 | 13 / 0 |
| starter (nothing solved) | 8 of 9 fail | 1 of 1 fails | 1 of 1 fails |
| exercise 1 solved | 9 / 0 | 10 of 10 fail | 10 of 13 fail |
| exercises 1 and 2 solved | 9 / 0 | 10 / 0 | 8 of 13 fail |

Logs: `logs/<solution|starter|partial_ex1done|partial_ex12done>_<check>_60fps.log`.

### Exercise 1 — `ex1_state_structure.gd`

Seen on the starter (`logs/starter_ex1_state_structure_60fps.log`):

| You see | It means | Fix |
|---|---|---|
| `FAIL [1] the FSM starts in IDLE (got ILLEGAL(-1))` | `state` starts outside the enum | EXERCISE 1a: start in `State.IDLE` |
| ``FAIL [2] read() counts its calls: the game called it 40 times, `reads` = 0`` | `read()` does not count its calls | add 1 to `reads` at the start of `read()` |
| `FAIL [3] the first decision is on read 10, counted from 0 (got no decision in 200 reads)` | `read()` never calls `_decide()` | decide first, then count down: if `ticks_to_decision` has reached 0, call `_decide(f)`; then count it down by one |
| `FAIL [6] the next read puts the FSM back in IDLE (got ILLEGAL(99))` | an unknown state is not caught | at the start of `read()`, if `State.values()` lacks `state`: back to IDLE, `errors += 1`, `push_error()`, return `Intent.new()` |

### Exercise 2 — `ex2_transitions.gd`

On the starter, the only line is `FAIL [0] the FSM made decisions in the scenarios (it made none)`:
exercise 1 comes first. With exercise 1 solved and `_decide()` still the stub
(`logs/partial_ex1done_ex2_transitions_60fps.log`), every rule fails and the `first:` line under
each shows the situation the wrong state was chosen in:

```
FAIL [3 far] farther than 150 px: APPROACH (27 decisions, 27 not allowed)
        first: read 10, 200 px, P1 idle, P2 100 HP, cooldown 0: chose IDLE; allowed ["APPROACH"]
FAIL [1] P1 attacking within 150 px: BLOCK, or on a failed roll the next rule (187 decisions, 187 not allowed)
        first: read 20, 50 px, P1 kick (attacking), P2 100 HP, cooldown 0: chose IDLE; allowed ["BLOCK", "RETREAT"]
FAIL [1] BLOCK when P1 attacks, P2 at full health: 0 of 69 = 0.00, rule 0.55 +/- 0.18
```

Read the `first:` line as a test case: the distance, P1's state, P2's health and the cooldown
are the inputs, and `allowed` is the answer the rules give. Find which branch of your `_decide()`
those inputs reach first.

### Exercise 3 — `ex3_actions.gd`

On the starter: `FAIL [0]`, as in exercise 2. With exercises 1 and 2 solved and exercise 3
still the stub (`logs/partial_ex12done_ex3_actions_60fps.log`):

| You see | It means | Fix |
|---|---|---|
| `FAIL [1 APPROACH] APPROACH: the action is right on 0 of 2720 reads`, then `first wrong: far, read 10 (decision): move 0.0, block false, attack ""` | `_act()` returns an empty Intent | set `it.move` toward P1 (`signf(opponent x - own x)`) |
| `FAIL [1 BLOCK] BLOCK: the action is right on 0 of 1324 reads` | BLOCK does nothing | `it.block = true` on every read of BLOCK |
| `FAIL [2] a KICK decision made while P2 was free (idle or walking) starts a kick that tick: 0 of 60` | the kick is never pressed | `_enter()` sets `_kick_pending`; `_act()` presses `"kick"` once and clears it |
| `FAIL [3] BLOCK is held 20 reads before the next decision (126 BLOCKs, 126 wrong)` | BLOCK lasts one decision period | in `_enter()`, `ticks_to_decision = BLOCK_TICKS` when entering BLOCK |
| `FAIL [6 far] far opening: P2 closes the distance, 200 -> 200 px in 240 reads` | P2 never moves | the same fix as `[1 APPROACH]` |

---

## Part 4 — the tryout

One tryout, 2026-12-12: a CSYE 7270 classmate, on their own computer, exercises 1–3, about half
an hour (`teach/TRYOUT-RECORD.md`). Reported to Claude Code by Zhaohui in summary; the classmate's
own words and the check output were not kept.

### 4.1 Unsure of the decision countdown's order (exercise 1)

- **Symptom.** The classmate was "对 `ticks_to_decision` 的倒计时顺序不太确定" [not quite sure of the
  order of the `ticks_to_decision` countdown], and hesitated over `IDLE` as the initial state.
- **Revealed by.** A FAIL appeared (Zhaohui: "出现了"); its text was not kept. On this point the
  failing check is check 3 (`FAIL [3] the first decision is on read 10, counted from 0 (got …)`).
- **Fix.** The classmate got past it with the FAIL and HINT ("看到 FAIL 和 HINT 后，能够更清楚地理解测试要求",
  Zhaohui's summary). The same order was misread twice in the walkthrough (5.3). Tutorial change
  in response: E11 (why `IDLE` first) and E12 (decide first, then count down; a table), exercise 1.

## Part 5 — following the tutorial from a fresh clone

**Done.** Zhaohui, 2026-12-12, a clone of `195f8eb` in `D:\tmp\a9-walkthrough`, following
`teach/TUTORIAL.md` through exercises 1, 2 and 3. Recorded by Claude Code from the output Zhaohui
pasted in chat and from the clone's files. Zhaohui's own account (time spent, what it felt like)
was not given ("剩下你都自己做了吧", "do the rest yourself"); nothing here stands in for it.

**Result.** The starter's three checks passed on Zhaohui's code: exercise 1 9 / 0, exercise 2
10 / 0, exercise 3 13 / 0 (`logs/walkthrough_zhaohui_ex{1_state_structure,2_transitions,3_actions}_60fps.log`,
copied from the clone's `logs/starter_*_60fps.log`).

**Timing, from file times in the clone only** (local time, 2026-12-12): clone 20:02:53 (`.git/HEAD`),
first import 20:08:21, exercise 1 passed 20:32:33, exercise 2 passed 20:37:19, last edit of
`cpu_fsm.gd` 20:44:57, exercise 3 passed 20:45:10: about 43 minutes from clone to the last pass.
This includes the time spent on 5.1–5.3 and on the HINT rewrite in this repository, and was not
timed by a person.

**Tutorial changes made in response** (Claude Code's suggestions, adopted by Zhaohui, "E8、E9、E10 都采纳";
`SOURCES.md`): E8 for 5.1, E9 for 5.2, E10 for 5.4; 5.3 was fixed in the check itself (commit `83776e3`).

### 5.1 Opening Git Bash on Windows 11

- **Symptom.** The tutorial says to use Git Bash; the folder's right-click menu showed only
  "Open in Terminal".
- **Revealed by.** Zhaohui: "右键只有open in terminal" ("right-click only has Open in Terminal").
- **Fix (for the learner).** "Show more options" (Shift+F10) → "Open Git Bash here", or Git Bash from
  the Start menu and `cd` to the folder. Tutorial change: E8, "Before the first check".

### 5.2 Spaces in a tab-indented file; the error names the test, not the file

- **Symptom.** Every run of the check printed only parse errors, none naming the learner's file:
  ```
  SCRIPT ERROR: Parse Error: Could not resolve class "res://tests/check_base.gd".
     at: GDScript::reload (res://tests/ex1_state_structure.gd:1)
  SCRIPT ERROR: Parse Error: Could not resolve class "CpuFsm", because of a parser error.
  ```
- **Revealed by.** `"$GODOT" --headless --path teach/starter --check-only --script res://ai/cpu_fsm.gd 2>&1`:
  `Parse Error: Used space character for indentation instead of tab as used before in the file.`
  (`res://ai/cpu_fsm.gd:76`, then `:77`, `:80`, `:86` as each line was fixed). The editor showed tabs;
  the bytes were four spaces, then four spaces followed by a tab (the editor auto-indented with
  spaces on Enter, and the Tab key added a tab). It happened three times.
- **Fix.** Indent with tabs only (`sed -i 's/^    \t/\t\t/' teach/starter/ai/cpu_fsm.gd` repaired
  the mixed lines; VS Code "Indent Using Tabs", or Godot's own script editor). This is a check
  failing for the wrong reason that no check can avoid: the learner's file does not parse, so the
  check cannot load. It happened once more in exercise 2. Tutorial change: E9, "Before the first
  check" (tabs only; the `--check-only` command that shows the real line).

### 5.3 The check 3 HINT, misread twice

- **Symptom.** `FAIL [3] the first decision is on read 10 (got 9)`, twice.
- **Revealed by.** The old HINT: "count `ticks_to_decision` down by one per read; when it reaches
  0, call _decide(f)". Zhaohui read it in that order: first `ticks_to_decision -= 1`, then
  `if ticks_to_decision <= 0: _decide(f)`; then `if ticks_to_decision <= 1: _decide(f) else:
  ticks_to_decision -= 1`. Both decide on read 9. The TODO and the tutorial (E1) give the order the
  other way round; the HINT reversed it, and its "read 10" counted from 0 while check 2's `reads`
  counts from 1 (`logs/walkthrough_zhaohui_ex1_old_hint_60fps.log`).
- **Fix.** The HINT now says "decide first, then count down", spells out the 11th call, and the
  FAIL line says "counted from 0" (Zhaohui: "改吧，按你写的改这条 HINT"). Both misreadings still fail
  check 3 under the new message (`logs/walkthrough_hint_misread_{A,B}_ex1_60fps.log`); the solution
  still passes 9 / 0 and the starter fails 8 of 9 on assertions.

### 5.4 Exercise 3: what goes in the `Intent`

- **Symptom.** Zhaohui pasted the `_act()` stub and asked how to fill it ("这里怎么改呢").
- **Revealed by.** The tutorial's exercise 3 section named `_enter()` and `_act()` but not the
  `Intent`'s fields (`teach/starter/fighter/intent.gd`), nor that `move` is a screen direction
  (-1 left, +1 right) rather than toward / away, nor that `attack` means "pressed this tick". The
  table at the top of `cpu_fsm.gd` says what each state does, but not how to write it.
- **Fix.** Claude Code pointed to the table, `signf(f.opponent.position.x - f.position.x)` for the
  direction, and `_kick_pending` for the single press; Zhaohui wrote `_act()`. Tutorial change: E10,
  exercise 3 section.

### 5.5 What did not break

- Once the indentation was fixed, exercise 2 passed on its first run, and exercise 3 on its
  first run. So the FAIL messages and HINTs of exercises 2 and 3 were not read by a person in this
  walkthrough. The tryout (Part 4) reported only that exercise 1's FAIL and HINT helped.
- No check failed for a wrong reason other than 5.2 (a parse error in the learner's file, which no
  check can avoid).
