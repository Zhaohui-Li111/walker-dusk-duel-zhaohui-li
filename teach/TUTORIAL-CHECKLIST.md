# Checklist for `teach/TUTORIAL.md` — Claude Code, 2026-12-12

> **Not the tutorial.** This is a working aid by Claude Code: what the A9 handout asks the tutorial
> to contain, and the project facts each part can cite. It contains no tutorial prose. The
> tutorial's explanations and the learning objectives are Zhaohui's (handout, "Who writes what";
> CLAUDE.md, "Ownership"). Zhaohui may write in Chinese; Claude Code translates, keeps the
> original, and marks every change. Delete this file before tagging `a9`, or keep it and list it
> in SOURCES.md as Claude Code's.

## 1. What the handout requires (Step 4, and "What counts")

- [ ] `teach/TUTORIAL.md`, Markdown.
- [ ] The theoretical foundation, at the learner's level (the learner: brief, "The learner").
- [ ] The progression from the starter to the working technique.
- [ ] One section per exercise: its objective, and **the exact command that runs its check**.
- [ ] Diagrams, as images or Mermaid blocks.
- [ ] A challenge beyond the exercises (the film's Try segment ends on a challenge too; it can be
      the same one).
- [ ] Any claim about how a commercial game uses FSMs cites a talk, postmortem or interview, or is
      labelled as your own reading (handout, "Rights and provenance").
- [ ] Then: follow it from a fresh clone, exactly as written, and record every place it breaks
      (`teach/DEBUGGING.md` Part 5; TEST-REPORT "Fresh-clone walkthrough").

## 2. Facts each part can cite

### Objectives ↔ exercises (brief, Revision 2 answer 11)

| Objectives | Exercise | Check file | What the learner writes (stub) |
|---|---|---|---|
| 1, 2 | 1 — state structure | `tests/ex1_state_structure.gd` (9 checks) | the initial state (`teach/tools/stubs/1a.stub`) and `read()`, the update function (`1b.stub`) |
| 3 | 2 — transitions | `tests/ex2_transitions.gd` (10 checks) | `_decide()`, the rules in priority order (`2.stub`) |
| 4, 5 | 3 — actions and determinism | `tests/ex3_actions.gd` (13 checks) | `_enter()` and `_act()`, each state's `Intent` (`3.stub`) |

All three regions are in `teach/starter/ai/cpu_fsm.gd`, between `# >>> EXERCISE …` and
`# <<< EXERCISE …`.

### Commands (repository root, Git Bash; `GODOT` set if `godot` is not on PATH)

Import once after cloning:

```bash
godot --headless --path teach/starter --import
```

Each check, on the learner's starter:

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_state_structure.gd 60
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex2_transitions.gd 60
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex3_actions.gd 60
```

Log: `logs/starter_<check>_60fps.log`. The same with `teach/solution` passes.

Running the scenarios in the editor: open `teach/starter/project.godot`, run; keys 1 / 2 / 3
load far opening, close exchange, low health; A/D move, J punch, K kick, L block, R restart, F2
(Fn+F2 on Zhaohui's laptop) the AI view (`teach/solution/arena/arena.gd:2-7`).

### What the starter prints before each exercise is done

`teach/DEBUGGING.md` Part 3 has the real output of each check on the starter and on the two
partial starters (exercise 1 done; exercises 1–2 done). Useful for the "what you will see" step
of each section.

### The rules exercise 2 asks for (brief, Revisions 2–8)

Priority 1 opponent attacking (within 150 px: `BLOCK` with 0.55, 0.75 below 25 HP) → 2 low health,
kick cooling down, nearer than 30 px: `RETREAT` → 3 distance: far > 150 `APPROACH`; middle
(90, 150] px `APPROACH`, or `KICK` (0.5 / 0.3) against a blocking opponent when the kick is ready;
buffer 30–90 `KICK` roll when ready and the opponent is not attacking, else the last movement
state; near < 30 `KICK` roll when ready, else `RETREAT`. Decisions every 10 ticks, `BLOCK` held
20, kick cooldown 40. `IDLE` at round start and after an illegal state.

### Diagrams

The states and transitions above are the content. Mermaid syntax, generic (not this FSM):

```text
stateDiagram-v2
    [*] --> A
    A --> B : condition
    B --> A : other condition
```

A second useful picture: the distance line with the 30 / 90 / 150 px marks (the debug view
draws the same lines; a screenshot of it in play is a real image you can use).

### Sources for "why games use FSMs" (verify each before citing)

- Robert Nystrom, *Game Programming Patterns*, chapter "State" (gameprogrammingpatterns.com/state.html).
- Mat Buckland, *Programming Game AI by Example* (Wordware, 2005), the chapter on state-driven agents.
- Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R." (GDC 2006): an FSM of three states,
  with planning inside them.
- Jamey Pittman, "The Pac-Man Dossier": the ghosts' chase / scatter / frightened modes.

### Challenge ideas (pick one, or your own; write it yourself)

- Add a sixth state (for example a jump-in or a crouch) with its own entry rule and priority, and
  a check scenario that reaches it.
- Remove the chatter left in N32: make P1-still stay under 3 flips per 600 ticks without breaking
  `ex2_transitions.gd` (`godot/tests/test_ai_chatter.gd` measures it).
- Rewrite `ai/cpu_if_else.gd`'s behaviour as states and compare both in play (`arena.gd`'s
  `use_if_else`).

## 3. After you write it

- Claude Code reviews it for facts, commands and file references only, and lists suggested edits;
  you decide. An adopted edit is recorded in SOURCES.md (handout, "Who writes what").
- The fresh-clone walkthrough: clone, follow the tutorial exactly, note every break (what you did,
  what happened, what you changed). Claude Code records it in DEBUGGING Part 5 and TEST-REPORT.
