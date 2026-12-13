# Building a game-AI state machine from scratch

> **Authorship.** Written by Zhaohui Li in Chinese; translated into English by Claude Code
> (2026-12-12), with nothing added or removed. The Chinese original is kept in
> [TUTORIAL.zh.md](TUTORIAL.zh.md). Edits Claude Code suggested and Zhaohui adopted are marked in
> the source between `<!-- E1 … -->` and `<!-- /E1 -->` comments (E1–E7) and listed in SOURCES.md.

<!-- E6 (Claude Code's edit, adopted by Zhaohui 2026-12-12): the learning objectives, copied
     word for word from CHANGE-BRIEF.md, "Learning objectives — Zhaohui" (Zhaohui's text; Claude
     Code's translation, Chinese original in the brief's appendix). -->
## Learning objectives

After the tutorial, the learner can:

1. understand the basic concept of a finite state machine, and identify the states, events and
   transition conditions in a game AI;
2. refactor traditional if/elif decision logic into a clearly structured FSM;
3. design sensible transition rules from the opponent's distance, attack behaviour and the
   character's state;
4. implement repeatable AI decision logic in Godot and GDScript;
5. verify the AI's state transitions, behaviour correctness and determinism with automated tests.
<!-- /E6 -->

## 1. Why does game AI need a state machine?

Imagine you are making a fighting game. The player can move, punch, kick and block, and the
computer-controlled opponent also has to react to what the player does.

The most direct approach is to keep checking the distance between the player and the AI, both
sides' health, and whether the player is attacking right now, and then decide what the AI should
do next.

But as the behaviours multiply, the conditions grow more and more complex:

- If the player is attacking, the AI should consider blocking.
- If the AI's health is low, it may need to back off.
- If the two are far apart, the AI should try to close in.
- If the attack is still cooling down, the AI cannot attack again.

When all these checks are mixed together in one large conditional statement, the code becomes
hard to read and to maintain. Changing one behaviour can also affect others by accident.

A finite state machine (FSM) offers a clearer way to organise this.

Its core idea is simple: at any moment, the AI is in one definite state, and from the current
conditions it decides whether to switch to another state.

For example, a simple fighting AI can have these states:

- `IDLE`: wait, or stay on standby.
- `APPROACH`: move toward the player.
- `RETREAT`: move away from the player.
- `BLOCK`: defend against the player's attack.
- `KICK`: perform a kick.

A state machine splits the AI's behaviour into separate parts. Each state expresses one
behaviour, and the transition rules between states decide when the AI changes its behaviour.

This lets us think about three questions separately:

1. Which state is the AI in now?
2. Under what conditions should it switch state?
3. After it enters a state, what action should it perform?

The exercises that follow start from the state structure and build up, step by step, the state
transitions, the actions and deterministic behaviour. By the end, you will understand how a
complete game-AI state machine works.

## 2. Exercise 1: build the state structure

<!-- E5 (Claude Code's edit, adopted by Zhaohui 2026-12-12): first import, Git Bash, GODOT. -->
### Before the first check

Run every command from the repository root, in Git Bash on Windows (or any Unix shell). If
`godot` is not on your PATH, first point `GODOT` at Godot 4.7.2's console build, for example:

```bash
export GODOT=~/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
```

Then import the starter project once, before the first check:

```bash
"${GODOT:-godot}" --headless --path teach/starter --import
```

`scripts/run-test.sh` uses `GODOT` if it is set, and `godot` otherwise.
<!-- /E5 -->

<!-- E8 (Claude Code's edit, adopted by Zhaohui 2026-12-12, from the fresh-clone walkthrough) -->
On Windows 11, Git Bash is not in the folder's first right-click menu: choose "Show more
options" (or press Shift+F10), then "Open Git Bash here". Or open Git Bash from the Start menu
and `cd` to the folder, for example `cd /d/tmp/walker-dusk-duel-zhaohui-li`.
<!-- /E8 -->

<!-- E9 (Claude Code's edit, adopted by Zhaohui 2026-12-12, from the fresh-clone walkthrough) -->
GDScript indents with tabs, and a file must not mix tabs and spaces. Write the exercises in
Godot's own script editor, or set your editor to indent with tabs (VS Code: click "Spaces: 4" in
the status bar, then "Indent Using Tabs"; View → Appearance → Render Whitespace shows which is
which). If a check prints only `Could not resolve class "CpuFsm", because of a parser error`,
your `cpu_fsm.gd` does not parse, and the check cannot load it. This shows the real line:

```bash
"${GODOT:-godot}" --headless --path teach/starter --check-only --script res://ai/cpu_fsm.gd 2>&1
```
<!-- /E9 -->

Learning objectives: objective 1, objective 2

In this exercise, the first problem to solve is: how to let the AI know clearly which state it is
in right now, and how to read and update those states.

A good state machine should not mix all behaviours together. We first need to define the states
and set up a clear data structure.

This exercise asks you to:

<!-- E1, E2 (Claude Code's edits, adopted by Zhaohui 2026-12-12): read() is the update function;
     what it does; the two regions 1a and 1b. Replaces two bullets that described read() and the
     update function as two different things. -->
- Define the AI's initial state (region `EXERCISE 1a`).
- Implement `read()`, the FSM's update function (region `EXERCISE 1b`). The fighter calls it once
  per fight tick. It does not read the game situation itself; the rules in Exercise 2 do that.
  On each call it:
  - counts the call in `reads`, and counts `cooldown` down by one (never below 0);
  - if `state` is not one of the `State` values: counts it in `errors`, reports it with
    `push_error()`, goes back to `IDLE` and returns an empty `Intent` at once;
  - otherwise, when `ticks_to_decision` has reached 0, calls `_decide()` (Exercise 2), so the AI
    decides once every 10 calls; counts `ticks_to_decision` down by one; and returns the current
    state's action, `_act()` (Exercise 3).
<!-- /E1, E2 -->

<!-- E11 (Claude Code's edit, adopted by Zhaohui 2026-12-12, from the tryout) -->
The AI starts in `IDLE`: at the round start it has not decided anything yet. `IDLE` writes
nothing to the `Intent`, and it lasts exactly one decision period (10 calls). The first decision
chooses the first real state.
<!-- /E11 -->

<!-- E12 (Claude Code's edit, adopted by Zhaohui 2026-12-12, from the tryout) -->
On each call, decide first, then count down:

| Call (counted from 0) | `ticks_to_decision` before | Decides? | After |
|---|---|---|---|
| 0 | 10 | no | 9 |
| 1 | 9 | no | 8 |
| … | … | … | … |
| 9 | 1 | no | 0 |
| 10 | 0 | **yes** (`_enter()` sets it back to 10; to 20 for BLOCK) | 9 (19 for BLOCK) |
| 20 | 0 | **yes** (if the decision at 10 was BLOCK: at 30 instead) | 9 |
<!-- /E12 -->

The code you need to change is in:
`teach/starter/ai/cpu_fsm.gd`
<!-- E2 (Claude Code's edit, adopted by Zhaohui 2026-12-12) -->
Complete the code inside the two regions marked `EXERCISE 1a` and `EXERCISE 1b`, and do not
change other regions.
<!-- /E2 -->
Run the check:

```
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_state_structure.gd 60
```

Check file: `tests/ex1_state_structure.gd`, 9 checks in all.

## 3. Exercise 2: implement the state transitions

Learning objective: objective 3

Once there is a state structure, the next step is to let the AI choose the right behaviour from
the game situation.

State transitions are the core of an FSM. The AI should not change state at random; it should
decide by clear rules and priorities.

For example, when the player is attacking at close range, blocking should come before ordinary
movement; when the AI's health is low and it is very close to the player, it should consider
retreating.

This project organises the state transitions with the following rules:

<!-- E3 (Claude Code's edit, adopted by Zhaohui 2026-12-12): the rules with their distances,
     chances and cooldown, as in teach/starter/ai/cpu_fsm.gd lines 17-30 and CHANGE-BRIEF.md
     Revisions 2-8. Replaces four shorter rules; rule 4 ("keep the last movement state") now
     applies only in the 30-90 px buffer, as in the code. -->
1. The player is attacking within 150 px: BLOCK with the block chance (0.55; 0.75 when the AI's
   health is below 25 %). If the roll fails, go on to the next rule.
2. The AI's health is below 25 %, the kick is still cooling down, and the distance is under
   30 px: RETREAT.
3. Otherwise, by distance (between the two fighters' origins):
   - farther than 150 px: APPROACH;
   - more than 90 and up to 150 px: if the player is blocking and the kick is ready, KICK with the
     kick chance (0.5; 0.3 below 25 % health), otherwise APPROACH;
   - 30 to 90 px: if the kick is ready and the player is not attacking, KICK with the kick chance;
     otherwise, and when the roll fails, keep the last movement state (the last APPROACH or
     RETREAT of the round; APPROACH if there is none yet);
   - under 30 px: if the kick is ready and the player is not attacking, KICK with the kick chance;
     otherwise, and when the roll fails, RETREAT.

The AI decides once every 10 ticks; BLOCK is held for 20 ticks. After a kick, the kick cools
down for 40 ticks (it is ready when `cooldown` is 0). A chance is not a certainty: roll it with
`rng.randf() < chance`, and only where a rule calls for it. The same rules are written at the
top of `teach/starter/ai/cpu_fsm.gd` (lines 17–30).
<!-- /E3 -->

Note: the order of the rules matters. If a lower-priority rule runs first, the AI may ignore a
more urgent situation.

This exercise asks you to implement `_decide()`, with the rules arranged by priority.
Run the check:

```
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex2_transitions.gd 60
```

Check file: `tests/ex2_transitions.gd`, 10 checks in all.

## 4. Exercise 3: actions and determinism

Learning objectives: objective 4, objective 5

Choosing the right state does not mean the AI can already act correctly.

For example, after the AI enters the BLOCK state it has to perform the block; after it enters the
KICK state it has to perform the kick.

So we also need to keep two processes clearly apart:

- What should happen when a state is entered?
- What should keep happening while in the state?

This exercise implements this part of the logic with two functions:

- `_enter()`: handles what happens on entering a state.
- `_act()`: performs the action of the current state.

<!-- E10 (Claude Code's edit, adopted by Zhaohui 2026-12-12, from the fresh-clone walkthrough) -->
The fields of an `Intent` are in `teach/starter/fighter/intent.gd`: `move`, `jump`, `crouch`,
`block`, `attack`. `move` is a screen direction (-1 left, +1 right), not forward or back, so work
out the direction to the opponent from the two positions (`f.opponent.position.x` and
`f.position.x`). `attack` means "pressed this tick": a kick is pressed once, on the tick the AI
enters KICK, not on every tick it stays there. What each state does is in the table at the top
of `cpu_fsm.gd` (lines 10–15).
<!-- /E10 -->

Each state has its own Intent (behaviour intention). Keeping state decisions and action execution
apart makes the code easier to understand, and easier to test.

Determinism also matters a great deal. The same input and initial conditions should give a
repeatable behaviour result. This lets us verify the AI with automated tests, rather than judge
whether it is right only by watching.
Run the check:

```
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex3_actions.gd 60
```

Check file: `tests/ex3_actions.gd`, 13 checks in all.

## 5. State transition diagram

Below is a simplified diagram of the state relations. It is meant to help understand the state
transitions the AI may make in different situations, and does not represent the full priority
rules.

<!-- E4 (Claude Code's edit, adopted by Zhaohui 2026-12-12): fenced as Mermaid; the transition
     "KICK --> IDLE : round ends" removed (the code has none); the sentence on IDLE added. -->
```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> APPROACH : player is far away
    APPROACH --> BLOCK : player attacks at close range
    APPROACH --> KICK : attack conditions are met
    KICK --> RETREAT : health is low and the distance is very close
    BLOCK --> APPROACH : threat removed
    RETREAT --> APPROACH : distance restored
```

The AI is in `IDLE` only at the start of a round (each round starts a new state machine) and
after an illegal state; no rule leads back to `IDLE`.
<!-- /E4 -->

In the actual project, state transitions are also affected by conditions such as the distance
thresholds, the attack cooldown, health and the decision interval. Take the rules implemented in
Exercise 2 as authoritative.

## 6. Challenge: give the AI a new behaviour

After the three exercises, you have the basic methods of state structure, state transitions and
action execution.

Now try to extend this AI further:
Challenge: add a new state.
For example, you could add a CROUCH state.
Requirements:

1. Add the new state to the state enum.
2. Design a clear entry condition for it.
3. Put it at a sensible place in the rule priority.
4. Implement the logic for entering the state and performing its action.
5. Write an automated test that verifies the AI enters this state under given conditions.

<!-- E7 (Claude Code's edit, adopted by Zhaohui 2026-12-12) -->
Unlike the exercises, the challenge may change code outside the exercise regions: the `State`
enum and anything else the new state needs. (`Intent` already has a `crouch` field.)
<!-- /E7 -->

Think about it: if the new state's priority is too high, will the AI change behaviour too often?
If its priority is too low, will it never get to run?
This is also a question that state-machine design has to consider carefully.
