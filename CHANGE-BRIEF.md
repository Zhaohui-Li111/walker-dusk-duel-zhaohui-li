# CHANGE-BRIEF — Assignment 9: teach one game-AI technique (finite state machine)

> **Version 1 · DRAFT · 2026-12-12.** This file replaces the A7 brief, which stays in history at
> tag `a7`. Within A9 it is only appended to, with dated revisions.
>
> **Authorship (2026-12-12).** Zhaohui answered Claude Code's eight-question list in Chinese
> (pasted in chat). Three scenario headings in the paste were each followed by a stray website name
> (`backloggd.com`, `gamebanana.com`, `store.steampowered.com`), and the paste ended with
> design advice. Claude Code translated the answers (originals in the
> appendix, as pasted), filled in the **project facts** (file references, distances measured from
> the real fighters) and the structure the handout asks for (boundaries, evidence split, checks
> for the predicted failures).
>
> **How authorship is marked.** Every section heading names its author: "— Zhaohui" sections are
> Zhaohui's answers, translated, with nothing added; "— Claude Code" sections are Claude Code's.
> Claude Code's comments on Zhaohui's sections are collected in "Review notes — Claude Code",
> numbered N1, N2, …, and not inserted into Zhaohui's text. Items Zhaohui still has to settle are
> marked **[OPEN]**.
>
> **Timing** (Claude Code): committed before the first build prompt, as in A6 and A7
> (`FRICTIONAL.md:1125`). Nothing in `godot/` was changed before this commit; the distance probe
> below was a temporary test file, deleted after its one run.
>
> **Relation to A8** (Zhaohui, design advice 3): A9 is the first implementation stage of the A8 pitch's "AI
> opponent" item (`pitch/PROJECT-BRIEF.md:133`).

## Project facts — Claude Code (checked 2026-12-12)

- **The CPU today.** `P2` Aotake is driven by `CpuController` (`godot/fighter/cpu_controller.gd`),
  a `RefCounted` that returns an `Intent` (`godot/fighter/intent.gd`) from `read(f)` each physics
  tick. It re-decides every `REACTION` = 10 ticks (`cpu_controller.gd:11`, `:27-29`) with one
  if/elif chain (`:41-59`): opponent attacking and within `kick_range + 20` → block with
  probability `BLOCK_CHANCE` 0.55, held 20 ticks; else farther than `kick_range` → walk in; else
  closer than `0.6 × kick_range` → step back; else, cooled down (`KICK_COOLDOWN` 40) → kick with
  probability `KICK_CHANCE` 0.5. One attack press per decision (`:33-35`). Its
  `RandomNumberGenerator` is seeded (`:24`).
- **Where it is attached.** `main.gd:37` and, each round, `main.gd:94`
  (`CpuController.new(7270 + round_number)`). P1 Akaken is the player (`PlayerController`).
- **Tests that cover it today.** `godot/tests/test_runner.gd:257-260` (CPU against a scripted
  Akaken, seed 42), `:285-293` (`test_cpu_is_deterministic_and_attacks`, seed 99), `:394-401`
  (the same seeded fight with and without sound, seed 5); `godot/tests/test_hit_spark_state.gd`
  scenario D keeps the game's own `CpuController` (`:9`). None asserts which branch the CPU took.
- **Distances, measured** (temporary probe through `scripts/run-test.sh`, 60 fps, 2026-12-12):

  | Fighter          | `reach("kick")` | own half width | `kick_range` vs the other | step back below | may block within |
  | ---------------- | --------------- | -------------- | ------------------------- | --------------- | ---------------- |
  | Aotake (P2, CPU) | 64.48 px        | 11.14 px       | **72.18 px**              | 43.31 px        | 92.18 px         |
  | Akaken (P1)      | 52.59 px        | 11.70 px       | 59.73 px                  | 35.84 px        | 79.73 px         |

  Distance is `|p2.x − p1.x|` between the fighters' origins. Rounds start at x = 220 and 420
  (`main.gd:92-93`), **200 px apart**. Walking speed 90 px/s forward, 70 px/s back
  (`fighter.gd:29-30`). `MAX_HEALTH` = 100 (`fighter.gd:33`), so 25 % is 25 HP; a kick does 14,
  a punch 8 (`:36-38`).

- **Clock.** `Main._physics_process` → `step()` steps both fighters on the 60 Hz physics tick
  (`main.gd:51-65`); each fighter calls its controller's `read()` once per step. `paused` and
  hitstop skip the step, so they also freeze the CPU's decision counter.
- **Godot has no built-in FSM node** (Godot 4.7.2 ships `AnimationNodeStateMachine`, which is for
  animation blending inside an `AnimationTree`, not for gameplay decisions).

## The technique — Zhaohui

**Finite state machine (FSM).**

The CPU in the game today decides its behaviour with a long if/elif chain. As the game grows,
this has problems:

- conditions for different actions easily conflict;
- it is hard to tell what behaviour mode the CPU is in;
- adding a behaviour means editing the existing branches again and again;
- it is hard to test one behaviour, or the switches between behaviours, on its own.

An FSM splits the CPU's behaviour into explicit states, each responsible for one behaviour, with
transitions on predefined conditions. It suits this project especially well because a fighting
game has clear behaviour phases.

| State      | Behaviour                            |
| ---------- | ------------------------------------ |
| `APPROACH` | walk toward the opponent             |
| `RETREAT`  | open distance from the opponent      |
| `BLOCK`    | defend against the opponent's attack |
| `KICK`     | throw a kick                         |
| `IDLE`     | stay neutral for a while             |

The FSM replaces the if/elif decision logic in `cpu_controller.gd`, keeping the CPU's existing
interface and the way it interacts with the fighter. The goal: the CPU switches between combat
behaviours according to distance, both fighters' actions, and its own state.

## The learner — Zhaohui

A Godot learner with beginner game-development experience.

Already knows: GDScript basics; variables, conditionals, loops and functions; Godot nodes and
scenes; basic character-control logic; simple game-state management.

Does not yet know well: the design idea of a finite state machine; transition conditions between
states; how to keep several states from running at once; how to design AI behaviour that can be
tested repeatably; how to separate AI decision logic from the character's execution logic.

The learner can read the existing CPU controller but cannot yet design a well-structured FSM on
their own.

## Learning objectives — Zhaohui

After the tutorial, the learner can:

1. understand the basic concept of a finite state machine, and identify the states, events and
   transition conditions in a game AI;
2. refactor traditional if/elif decision logic into a clearly structured FSM;
3. design sensible transition rules from the opponent's distance, attack behaviour and the
   character's state;
4. implement repeatable AI decision logic in Godot and GDScript;
5. verify the AI's state transitions, behaviour correctness and determinism with automated tests.

## The implementation specification

### Observable rules — Zhaohui

The AI should follow explicit, testable rules rather than rely entirely on random numbers.

| Scenario            | Trigger                                                                  | Expected behaviour                                           |
| ------------------- | ------------------------------------------------------------------------ | ------------------------------------------------------------ |
| Far                 | distance > 150                                                           | enter `APPROACH`                                             |
| Middle              | distance 60–150                                                          | approach or keep distance, depending on the opponent's state |
| Near                | distance < 60                                                            | `BLOCK` or `KICK`, depending on the chance to attack         |
| Opponent attacks    | the opponent is executing an attack and is within effective attack range | `BLOCK` first                                                |
| Own health low      | HP below 25 % of max                                                     | more inclined to defend                                      |
| Opponent moves away | the opponent leaves attack range                                         | from `KICK` to `APPROACH`                                    |

The exact distances still have to be calibrated against the fighters' existing collision boxes,
attack ranges and physics units.

**Decision rate:** keep the current CPU's one decision every 10 ticks, so the game's existing
timing does not change. A state transition happens within one decision tick, not by recomputing
every frame.

### Boundaries — Claude Code (from the handout and CLAUDE.md)

Unchanged: player movement, collision, input, `fighter.gd`'s state machine and timings, the
A7 game-state authority (presentation and AI read `state`, `frame`, `paused`, `hitstop`, never
write them), the A5–A7 effects and animations, and every existing test and its count. The AI
writes nothing but the `Intent` it returns. Changed: which controller `main.gd` gives P2
(`main.gd:37`, `:94`); added: the FSM controller, its debug view and its input action, new tests,
`teach/`.

**[OPEN]** (for Zhaohui): before the FSM replaces the CPU in play, the old CPU's behaviour is
pinned (design advice 2). Must the FSM reproduce the old CPU exactly (same seeds → same fight), or
keep only its own observable rules? Both are testable; they lead to different pins.

### Evidence split — Claude Code (one row per rule; to be completed with the [OPEN] rules)

| Rule                                              | Check                                                                                                                      |
| ------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| Far (> 150) → `APPROACH` within one decision tick | headless, real loop: fighters placed at a measured distance, `main.step()` on the physics tick, the FSM's state read after |
| Opponent attacking in range → `BLOCK`             | headless: P1 driven by `Input.parse_input_event` (kick), P2's state read on the next decision tick                         |
| Opponent leaves range → `KICK` → `APPROACH`       | headless, real loop                                                                                                        |
| Low health → more blocks                          | headless: seeded, N decisions counted against the [OPEN] number                                                            |
| Decision every 10 ticks; no change between        | headless: the state's change ticks recorded                                                                                |
| Same seed → same state sequence                   | headless: two fresh runs compared                                                                                          |
| Old behaviour unchanged where required            | pins, run before and after                                                                                                 |
| Debug view shows the state the tests assert       | Zhaohui's eyes, toggled in play                                                                                            |
| The CPU reads as a fair opponent                  | Zhaohui's eyes and the tryout                                                                                              |

### Budget — Zhaohui

**[OPEN]** CPU time per agent per frame, at the most agents the design allows, at 60 fps (see N9).

## Scenarios — Zhaohui

1. **Far opening.** The two fighters start far apart. The CPU should enter `APPROACH`. Tests that
   the CPU actively closes the distance.
2. **Close exchange.** The fighters are close. The CPU judges whether it has a chance to attack.
   Tests the switch between `BLOCK` and `KICK`.
3. **Low-health defence.** The CPU is below 25 % health. It should defend more. Tests the
   behaviour change at low health.

## Exercise plan — Zhaohui

Three exercises, in order.

**Exercise 1 — create the FSM state structure.**

- Starter gives: the existing CPU controller, the fighter interface and a basic state enum.
- Learner writes: the FSM states, the current-state variable and the state-update function.
- Check asserts: the state only takes predefined values, the initial state is correct, an
  illegal state cannot execute.
- Typical wrong answer's message: if the state is not initialised correctly, tell the learner to
  check the initial state and the state definitions.

**Exercise 2 — implement the transitions.**

- Starter gives: the FSM structure, a distance function and the fighter's attack-state interface.
- Learner writes: the conditions between `APPROACH`, `BLOCK`, `RETREAT` and `KICK`.
- Check asserts: given a fixed distance, health and opponent action, the CPU must enter the
  expected state.
- Typical wrong answer's message: if the transition conditions are in the wrong order, tell the
  learner to check the state priorities and whether conditions conflict.

**Exercise 3 — complete the AI decision.**

- Starter gives: the complete FSM framework, a fixed random seed and the test scenes.
- Learner writes: each state's behaviour (what it puts in the `Intent`) and the handling of state
  switches.
- Check asserts: the CPU decides correctly in each scenario, and the same input gives the same
  result.
- Typical wrong answer's message: if the AI behaves nondeterministically, tell the learner to
  check random-number use, the decision clock and the order of state updates.

## Predicted learner challenges — Zhaohui

1. Confusing states with transition conditions; not knowing when the state should change.
2. Not knowing how to set state priority when several conditions hold at once.
3. Mixing state decisions with the fighter's actual actions, so the code becomes tangled.
4. Not understanding why a fixed random seed is needed for repeatable test results.

## Predicted implementation failures — Zhaohui

1. **Behaviour regression:** the new FSM differs too much from the old CPU — attacks too often or
   blocks too much.
2. **State chatter:** the CPU flips between `APPROACH` and `RETREAT` and never settles.
3. **Lost determinism:** the same input gives different results because of the order of random
   calls or when the state updates.
4. **Test regression:** changing the CPU breaks existing tests, especially the determinism and
   attack ones.
5. **Cost:** evaluating complex state conditions every frame wastes time.

Zhaohui adds: the tests should first pin the old CPU's current behaviour, so the basic game
mechanics do not change unexpectedly before and after.

## Short answers — Zhaohui

1. **Is the technique built into Godot?** Godot has no dedicated built-in FSM system. An FSM can
   be built with GDScript enums, variables, signals and node organisation. This also helps the
   learner understand the FSM's basic principle rather than depend on a ready-made plugin.
2. **Which clock, and what does it cost?** The game's physics tick, one decision every 10 physics
   ticks — about 6 decisions per second at 60 Hz. The FSM is a few comparisons, O(1), so the cost
   is small.
3. **What makes it repeatable?** A fixed random seed; decisions on a fixed physics tick; a
   consistent transition order; no dependence on system time or uncontrolled random input; the
   same initial state and input give the same sequence of transitions.
4. **Headless or real learner?**

   | Objective                                  | Headless check | Real learner |
   | ------------------------------------------ | -------------- | ------------ |
   | FSM state definitions                      | yes            | not needed   |
   | Transition conditions                      | yes            | helps        |
   | Decision determinism                       | yes            | helps        |
   | State priority                             | yes            | helps        |
   | Fight experience against the AI            | partly         | required     |
   | Whether the behaviour looks natural        | partly         | required     |
   | Whether the learner really understood FSMs | not fully      | required     |

## Design advice — Zhaohui

1. A9 should not become a plain refactoring exercise. It should teach why an FSM manages complex
   behaviour better than a long if/elif chain, not only ask for the code in another shape.
2. Keep the old CPU's behaviour as a baseline. The CPU already has determinism tests; adding the
   new AI must not change the old tests' counts or leave the old behaviour unverified.
3. State clearly that A9 is the first implementation stage of the A8 AI-opponent project, so the
   objectives have a context: not FSMs in isolation, but building a real fighting-game AI that
   moves toward A8's AI-opponent feature.

## Checks for the predicted failures — Claude Code

| Failure                 | Check that would catch it                                                                                                                                      |
| ----------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Behaviour regression | kicks and blocks per seeded round counted against the old CPU's pinned counts, within a tolerance **[OPEN]**                                                   |
| 2. State chatter        | `APPROACH`↔`RETREAT` flips per 600 ticks at a fixed distance, against a limit; the debug view in play                                                          |
| 3. Lost determinism     | two fresh seeded runs, state sequences compared tick by tick                                                                                                   |
| 4. Test regression      | every existing suite re-run, counts compared with the baseline                                                                                                 |
| 5. Cost                 | the cost script (60 warm-up, 300 timed frames, three fresh processes, debug view off) against the budget; a test that the state changes only on decision ticks |

## Review notes — Claude Code

Comments on Zhaohui's sections. Consistency notes only; nothing in those sections was changed.

- **N1 — The technique, "keeping the existing interface".** The FSM still returns an `Intent` from
  `read(f)`, so `fighter.gd` and `main.gd` do not change beyond which controller `main.gd`
  instantiates. Whether the old `CpuController` class stays (so the existing tests that name it
  keep their counts) is the **[OPEN]** item under "Boundaries".
- **N2 — Learning objectives and exercises.** The handout asks for each objective to map to an
  exercise and its check. Inferred from the exercise texts, for Zhaohui to confirm **[OPEN]**:
  objectives 1–2 → exercise 1; 3 → exercise 2; 4–5 → exercise 3. Check file names **[OPEN]**.
- **N3 — Observable rules, measured scale.** Aotake's kick reaches an opponent at up to
  **72.18 px** (Project facts). With "near" < 60 and "middle" 60–150, Aotake would not kick
  between 60 and 72 px, where its kick lands. **[OPEN]** keep or recalibrate 60 / 150.
- **N4 — Observable rules, not yet measurable.** "Middle: depending on the opponent's state" and
  "near: depending on the chance to attack" do not yet say which condition gives which state.
  "More inclined to defend" needs a number (today `BLOCK_CHANCE` = 0.55; what is it below 25 HP?),
  so a seeded test can count blocks over N decisions. **[OPEN]**
- **N5 — Observable rules, missing entries.** No rule enters `IDLE` or `RETREAT`, and none leaves
  `BLOCK` (the old CPU holds a block 20 ticks). **[OPEN]**
- **N6 — Observable rules, priority.** When two rows hold at once (opponent attacking at 40 px with
  20 HP), which wins? "`BLOCK` first" covers one pair. **[OPEN]** a full order.
- **N7 — Observable rules, kick cooldown and chance.** The old CPU kicks with probability 0.5 and
  waits 40 ticks between kicks. **[OPEN]** whether the FSM keeps both.
- **N8 — Scenarios.** The game's own round start is 200 px apart, so scenario 1 is the real opening.
- **N9 — Budget.** The most agents is 2: P1 can be handed to a second FSM in a CPU-vs-CPU scenario.
  One 60 fps frame is 16.7 ms.
- **N10 — Exercise 1.** "An illegal state cannot execute" needs an observable effect for the check
  to assert, e.g. what the CPU does if its state is a value outside the enum. **[OPEN]**
- **N11 — Exercise 2.** The handout forbids checks that call the decision function directly. The
  check will place the fighters, set health, drive the opponent's action through the real loop,
  and read the FSM's state after the decision tick.
- **N12 — Short answer 1.** With no built-in FSM, the handout's built-in rule does not apply. A
  learner searching the docs may find `AnimationNodeStateMachine` first (Project facts).
- **N13 — Short answer 2.** `read()` itself still runs every tick to count down and return the held
  `Intent`; only the decision is every 10th. The measured number goes in "Budget".

---

## Appendix — Zhaohui's answers, original, as pasted (2026-12-12)

1. 技术选择：有限状态机（FSM）
   我选择有限状态机（Finite State Machine）。

原因：

目前游戏中的 CPU 使用大量 if/elif 条件判断决定行为。随着游戏复杂度增加，这种方式会出现几个问题：

- 不同动作之间的条件容易相互冲突。
- 很难理解 CPU 当前处于什么行为模式。
- 新增行为时，需要不断修改原来的条件分支。
- 不容易单独测试某种行为以及行为之间的切换。
  FSM 可以把 CPU 的行为拆分成明确的状态，每个状态负责一种行为，并通过预先定义的条件进行状态转换。

我认为 FSM 特别适合这个项目，因为格斗游戏本身就存在明显的行为阶段。

计划设计的状态：
状态 行为
APPROACH 向对手靠近
RETREAT 与对手拉开距离
BLOCK 防御对手攻击
KICK 发起踢击
IDLE 暂时保持中立

FSM 将替换目前 cpu_controller.gd 中的 if/elif 决策逻辑，但保留现有 CPU 的接口和与游戏角色的交互方式。

最终目标是让 CPU 能够根据距离、双方动作和自身状态，在不同战斗行为之间切换。

2. 学习者
   目标学习者是具备初级游戏开发经验的 Godot 学习者。

已经掌握：

- GDScript 基础语法。
- 变量、条件判断、循环和函数。
- Godot 节点和场景的基本概念。
- 基本游戏角色控制逻辑。
- 简单的游戏状态管理。
  尚未熟练掌握：
- 有限状态机的设计思想。
- 状态之间的转换条件。
- 如何避免多个状态同时执行。
- 如何设计可重复测试的 AI 行为。
- 如何将 AI 决策逻辑与角色执行逻辑分离。
  学习者应该能够阅读现有 CPU 控制器，但还不能独立设计一个结构良好的 FSM。

3. 学习目标
   完成学习后，学习者能够：
1. 理解有限状态机的基本概念，并识别游戏 AI 中的状态、事件和转换条件。
1. 将传统的 if/elif 决策逻辑重构为结构清晰的 FSM。
1. 根据对手距离、攻击行为和角色状态设计合理的状态转换规则。
1. 使用 Godot 和 GDScript 实现可重复执行的 AI 决策逻辑。
1. 使用自动化测试验证 AI 的状态转换、行为正确性和确定性。

1. 可观察的 AI 行为规则
   我希望 AI 的行为具有明确的、可测试的规则，而不是完全依赖随机数。

以下是初步设计：
场景 触发条件 预期行为
远距离 双方距离大于 150 进入 APPROACH
中距离 双方距离在 60–150 之间 根据对手状态决定靠近或保持距离
近距离 双方距离小于 60 根据攻击机会决定 BLOCK 或 KICK
对手攻击 对手正在执行攻击，且处于有效攻击范围 优先进入 BLOCK
自身低血量 HP 低于最大血量的 25% 提高防御倾向
对手远离 对手离开攻击范围 从 KICK 转向 APPROACH

具体距离需要根据游戏现有的角色碰撞体、攻击范围和物理单位进一步校准。

决策频率：

继续沿用当前 CPU 每 10 帧决策一次的机制，避免改变游戏原有的时间行为。

状态转换应该发生在一个决策 tick 内，而不是每帧重复计算。

5. 练习场景
   我建议设计三个场景。

场景一：远距离开局

backloggd.com

- 两名角色在战斗开始时保持较远距离。
- CPU 应该进入 APPROACH。
- 测试 CPU 是否能够主动缩短距离。
  场景二：近距离交战

gamebanana.com

- 两名角色处于近距离。
- CPU 需要判断是否有攻击机会。
- 测试 BLOCK 和 KICK 之间的转换。
  场景三：低血量防守

store.steampowered.com

- CPU 的血量低于 25%。
- CPU 应提高防守倾向。
- 测试低血量情况下的行为变化。

6. 学习练习设计
   建议设置三个循序渐进的练习。
   练习一：创建 FSM 状态结构

- Starter 提供： 现有 CPU 控制器、角色接口和基础状态枚举。
- 学习者编写： 定义 FSM 状态，以及当前状态变量和状态更新函数。
- 检查断言： 状态只能取预定义值，初始化状态正确，非法状态不能执行。
- 典型错误提示： 如果状态没有正确初始化，提示学习者检查初始状态及状态定义。
  练习二：实现状态转换
- Starter 提供： FSM 基础结构、距离计算函数和角色攻击状态接口。
- 学习者编写： APPROACH、BLOCK、RETREAT 和 KICK 之间的转换条件。
- 检查断言： 给定固定的距离、血量和对手动作，CPU 必须进入预期状态。
- 典型错误提示： 如果状态转换条件顺序错误，提示学习者检查状态优先级和转换条件是否存在冲突。
  练习三：实现完整 AI 决策
- Starter 提供： 完整 FSM 框架、固定随机种子和测试场景。
- 学习者编写： 完成各状态的行为执行逻辑，并处理状态切换。
- 检查断言： CPU 能够在不同场景中做出正确决策，且相同输入下结果一致。
- 典型错误提示： 如果 AI 出现不确定行为，提示学习者检查随机数使用、决策时钟和状态更新顺序。

7. 预测的学习困难与实现风险
   学习者可能遇到的困难：
1. 混淆状态和状态转换条件，不清楚什么时候应该改变状态。
1. 在多个条件同时满足时，不知道如何设计状态优先级。
1. 将状态决策和实际角色动作混在一起，导致代码结构混乱。
1. 不理解为什么需要固定随机种子来保证测试结果可重复。
   实现过程中可能出现的失败：
1. 行为退化： 新 FSM 的行为与旧 CPU 差距过大，出现攻击频率过高或过度防御。
1. 状态抖动： CPU 在 APPROACH 和 RETREAT 之间频繁切换，无法形成稳定行为。
1. 确定性破坏： 相同输入下，由于随机数调用顺序或状态更新时机不同，产生不同结果。
1. 测试回归： 修改 CPU 后影响现有测试，尤其是确定性和攻击行为相关测试。
1. 性能问题： 每帧执行复杂状态判断，造成不必要的计算开销。
   对于测试，我认为应该首先固定旧 CPU 的现有行为，确保改造前后的基础游戏机制不会发生意外变化。

1. 四个简答题
   Q1：Godot 有没有内置 FSM？

Godot 没有一个专门的内置有限状态机系统。

但是可以使用 GDScript 的枚举、变量、信号和节点组织方式实现 FSM。

这种设计也有利于学习者理解 FSM 的基本原理，而不是直接依赖现成插件。

Q2：AI 在哪个时钟上做决定，代价是多少？

AI 使用游戏的物理帧时钟，每 10 个物理帧执行一次决策。

如果游戏运行在 60 FPS 的物理频率下，决策频率约为每秒 6 次。

FSM 的计算主要是少量条件判断，时间复杂度通常为 O(1)，因此计算开销很小。

Q3：靠什么保证结果可重复？

主要通过以下方式：

- 使用固定随机种子。
- 在固定的物理帧 tick 上执行决策。
- 保证状态转换顺序一致。
- 避免依赖系统时间或不受控制的随机输入。
- 给定相同初始状态和相同输入，确保产生相同的状态转换序列。

Q4：哪些学习目标能用 headless 检查？哪些需要真人试做？
学习目标 Headless 测试 真人测试
FSM 状态定义 可以 不必要
状态转换条件 可以 可以辅助
AI 决策确定性 可以 可以辅助
状态优先级 可以 可以辅助
AI 战斗体验 部分可以 必须
AI 行为是否自然 部分可以 必须
学习者是否真正理解 FSM 不能完全验证 需要

我还有三个设计上的建议
第一，不要让 A9 变成简单的代码重构作业。

A9 应该教会学习者为什么 FSM 比大量 if/elif 更适合管理复杂行为，而不是仅仅要求他们把代码换一种写法。

第二，保留旧 CPU 的行为基准。

这一点非常重要。当前 CPU 已经有确定性测试，不能因为新 AI 的引入而随意修改旧测试的计数或让旧行为失去验证。

第三，明确 A9 是 A8 AI opponent 项目的第一个实现阶段。

这样 A9 的学习目标就有了上下文：不是孤立地学习 FSM，而是通过实现一个真正的格斗游戏 AI，逐步完成 A8 提出的 AI opponent 功能。

## Revision 2 · 2026-12-12 · Open items answered — Zhaohui

Zhaohui pasted answers in Chinese to Claude Code's 11 questions on the [OPEN] items. Translated
by Claude Code; the original is kept below as R2-original. Provenance: Zhaohui's own (see the line
after the original).

**Principle.** Keep the old CPU's basic mechanics, but give the new FSM explicit, explainable,
testable behaviour rules.

1. **Distance thresholds.** Near: 60 px, kept. Far: 150 px, kept. 60–150 px is middle.
2. **Middle-distance rules.** Opponent attacking → `BLOCK`. Opponent retreating → `APPROACH`.
   Opponent blocking → `APPROACH` or `KICK`, depending on the kick cooldown.
3. **Near-distance rules.** A chance to attack means: the kick cooldown is over and the opponent
   is not attacking. Chance → `KICK`. No chance → `BLOCK` if the opponent is attacking, otherwise
   `RETREAT`.
4. **Low health.** Below 25 % HP the block chance rises from 0.55 to 0.75. Retreating also becomes
   more likely and kicking less likely. The basic attack cooldown does not change.
5. **Missing transitions.** `IDLE`: entered at round start, held 10 ticks, then the next state is
   chosen by distance. `RETREAT`: entered when own health is low, the kick is still cooling down
   and the fighters are near, or when the opponent's attack must be avoided. `BLOCK`: held a fixed
   20 ticks; then the opponent's state and the distance are re-evaluated to choose `APPROACH`,
   `RETREAT` or `KICK`.
6. **Priority.** 1 opponent attacking, 2 low health, 3 distance, 4 cooldown — defence first, then
   own survival, then the chance to attack.
7. **Kick cooldown and chance.** Cooldown 40 ticks, kept. Kick chance 0.5, kept. At low health
   the kick chance drops somewhat, for example to 0.3.
8. **Relation to the old CPU: option B.** The old `CpuController` stays as it is and the old tests
   keep testing it. The game's new CPU uses the FSM, with its own determinism tests and behaviour
   baseline. This keeps the historical tests stable and verifies the new AI on its own.
9. **Budget.** At most **0.5 ms CPU per agent per frame**; two agents at most 1 ms together,
   about 6 % of a 60 fps frame.
10. **Illegal state.** If the state variable holds a value not in the enum, the CPU stops the
    current behaviour at once, returns to `IDLE` and logs an error. It must never run behaviour for
    an unknown state.
11. **Objectives ↔ exercises: confirmed.** Objectives 1–2 → exercise 1 (FSM state structure and
    basic design); 3 → exercise 2 (transition conditions); 4–5 → exercise 3 (full AI decision,
    determinism and automated tests).

**Implementation note.** These are initial design values and must not be adjusted just to make
tests pass. Headless tests and observed play should show whether the rules are sound.

### Review notes on Revision 2 — Claude Code

Consistency notes only; nothing above was changed.

- **N14 — "Retreating" and "blocking" opponents.** `fighter.gd` has no retreat state: states are
  `idle`, `walk`, `crouch`, `block`, `jump`, `punch`, `kick`, `hurt`, `ko`, `win`. "Retreating" can
  be read as `state == "walk"` moving away from the CPU (velocity sign against the direction to the
  CPU); "blocking" as `state == "block"`; "attacking" as `is_attacking()` (`fighter.gd:243`).
  Unless Zhaohui says otherwise, the build uses these readings.
- **N15 — Middle distance, gaps.** No rule covers a middle-distance opponent who is idle,
  walking toward the CPU, crouching, jumping or in hurt. **[OPEN]** which state then (the far
  rule's `APPROACH` is one option).
- **N16 — Kick at middle distance.** Aotake's kick reaches 72.18 px (Project facts); from 73 to
  150 px a `KICK` chosen at middle distance against a blocking opponent misses. Allowed by the
  rules as written; the debug view and play will show it. Noted, not changed (implementation
  note above).
- **N17 — Block: rule or chance?** Rule 2 and priority 1 say opponent attacking → `BLOCK`; rule 4
  gives a block _chance_ (0.55, 0.75 at low health), as in the old CPU, where the other 45 %
  falls through to the next rule. The build reads it as: opponent attacking within range → `BLOCK`
  with that probability, else the next rule by priority. **[OPEN]** confirm. "Within range" is
  taken from the old CPU: `kick_range + 20` (92.18 px for Aotake).
- **N18 — Low-health numbers.** "Retreating more likely" has no number, and the kick chance is
  "for example 0.3". A seeded test needs both. **[OPEN]** (proposed for confirmation: kick chance
  0.3 below 25 HP; retreat has no separate probability, it rises because kicks fall).
- **N19 — `RETREAT` when "the opponent's attack must be avoided".** Not yet measurable, and rule
  2 / priority 1 already send that case to `BLOCK`. **[OPEN]** a condition, or drop the clause.
- **N20 — `IDLE` is entered only at round start** (and after an illegal state, answer 10). Held
  10 ticks = exactly one decision period, so the first real decision is on tick 10.
- **N21 — Error log and the test wrapper.** `scripts/run-test.sh` fails a run whose log contains
  `SCRIPT ERROR`. Whether Godot 4.7.2's `push_error()` from GDScript prints that string is not
  yet checked; the exercise 1 check that triggers an illegal state must not fail for that reason.
  To be probed before the check is written.
- **N22 — Budget.** 0.5 ms per agent is measured with the A6 cost-script method (empty-scene
  baseline, 60 warm-up, 300 timed frames, three fresh processes, `--fixed-fps 60`, debug view off),
  two FSM agents in the CPU-vs-CPU scenario.

### R2-original — Zhaohui, as pasted (2026-12-12)

我建议采用以下参数，整体原则是：保留旧 CPU 的基础机制，但让新 FSM 有明确、可解释、可测试的行为规则。

1. 距离阈值

- 近距离：60 px，保留。
- 远距离：150 px，保留。
- 60–150 px 为中距离。

2. 中距离规则

- 对手正在攻击时 → BLOCK。
- 对手处于后退状态时 → APPROACH。
- 对手处于防御状态时 → 根据踢击冷却决定 APPROACH 或 KICK。

3. 近距离规则
   攻击机会定义为：踢击冷却结束，并且对手不处于攻击状态。

- 有攻击机会 → KICK。
- 没有攻击机会 → BLOCK（如果对手正在攻击），否则 RETREAT。

4. 低血量

- HP < 25% 时，格挡概率从 0.55 提高到 0.75。
- 同时提高后退倾向，减少主动踢击。
- 不改变基本攻击冷却机制。

5. 缺少的转换条件

- IDLE：开局进入，停留 10 帧，然后根据距离决定下一状态。
- RETREAT：自身低血量、攻击冷却未结束且处于近距离，或者需要避免对手攻击时进入。
- BLOCK：固定持续 20 帧；结束后重新评估对手状态和距离，决定进入 APPROACH、RETREAT 或 KICK。

6. 优先级
   我建议：

1. 对手攻击
1. 低血量
1. 距离
1. 冷却

这样可以优先保证防御安全，再考虑自身生存状态和攻击机会。
7. 踢击的冷却和概率

- 冷却：保留 40 帧。
- 踢击概率：保留 0.5。
- 低血量时适当降低踢击概率，例如 0.3。

8. 和旧 CPU 的关系
   选择 B
   旧 `CpuController` 原样保留，旧测试继续测试旧实现。
   游戏中的新 CPU 使用 FSM，并为 FSM 建立独立的确定性测试和行为基准。
   这样既能保证历史测试稳定，也能独立验证新 AI 的行为。
9. 预算
   每个 agent 每帧最多使用 0.5 ms CPU 时间。
   两个 agent 同时运行时，合计最多 1 ms，约占 60 FPS 下单帧预算的 6%。
10. 非法状态不能执行
    如果状态变量出现枚举中不存在的值，CPU 应立即停止执行当前行为，并回到 IDLE，同时记录错误日志。
    不能继续执行未知状态对应的行为。
11. 学习目标和练习的对应关系
    确认

- 目标 1、2 → 练习一：FSM 状态结构与基本设计。
- 目标 3 → 练习二：状态转换条件。
- 目标 4、5 → 练习三：完整 AI 决策、确定性和自动化测试。

补充一个实现细节： 以上参数是初始设计值，不应为了通过测试而随意调整。后续应该通过 headless 测试和实际对局观察，验证这些规则是否合理。

Provenance: asked whether this was written with another AI, Zhaohui answered "自己写的"
("I wrote it myself"). Zhaohui's own words. Claude Code does not ask again for A9.

## Revision 3 · 2026-12-12 · N17, N18, N19 settled — Zhaohui

Zhaohui's answer in chat, as given: "N17同意，N18踢击0.3，N19删掉" ("N17 agreed; N18 kick 0.3;
N19 delete").

- **N17:** opponent attacking within `kick_range + 20` → `BLOCK` with the block chance (0.55;
  0.75 below 25 % HP); otherwise the next rule by priority.
- **N18:** kick chance below 25 % HP is **0.3**.
- **N19:** the `RETREAT` clause "or when the opponent's attack must be avoided" is deleted. `RETREAT`
  is entered when own health is low, the kick is still cooling down and the fighters are near.

### Review notes on Revision 3 — Claude Code

- **N23 — Retreat at low health.** The answer gives no separate retreat probability. The build
  follows N18's proposal: no separate number; retreating rises because kicking falls.
- **N24 — Still open.** N15 (middle distance, opponent idle / walking toward / crouching / jumping /
  hurt). **[OPEN]**
- **N15 — answered (Zhaohui, in chat, as given: "都进 APPROACH"):** at middle distance an opponent
  who is idle, walking toward the CPU, crouching, jumping or in hurt → `APPROACH`.

### Status after Revision 3 — Claude Code

Earlier **[OPEN]** markers stay as written (this brief is append-only); each is answered in
Revisions 2–3: N2 (answer 11), N3 (answer 1), N4 (answers 2–4, N17, N18), N5 (answer 5),
N6 (answer 6), N7 (answer 7, N18), N10 (answer 10), N15–N19, the "Boundaries" item (answer 8: B)
and "Budget" (answer 9: 0.5 ms per agent). Two items remain, both Claude Code's to propose at
the build step for Zhaohui's approval: the check file names, and the tolerance in the check for
predicted failure 1 (under option B the FSM is not expected to match the old CPU, so that check
compares kick and block counts per seeded round against the FSM's own first pinned baseline).

## Revision 4 · 2026-12-12 · Two conflicts settled; Step 2 plan approved — Zhaohui

Zhaohui's answers in chat, as given: "A RETREAT / C 中距离规则 / 1-3 同意 / 是".

- **A — near, chance to attack, kick roll fails** (0.5; 0.3 below 25 % HP): → **`RETREAT`**.
- **C — opponent attacking at 93–150 px:** the **middle-distance rule** applies (opponent attacking
  → `BLOCK`); the 92 px range of N17 applies inside it.
- **Confirmed:** the debug toggle is a new `debug_ai` action on F2 in `godot/game/controls.gd`
  (player bindings unchanged); the HUD hint at `main.gd:130` is not changed; two agents exist only
  in the cost measurement (P1 handed to a second FSM there), not as a game mode.
- **Plan approved** ("是"): Step 2a, pins of the game's current CPU in `test_pins_a9.gd`, first.

### Review notes on Revision 4 — Claude Code

- **N25 — Two sub-questions still open.** (1) At middle distance against a blocking opponent with
  the cooldown over, is `KICK` rolled with the kick chance (0.5 / 0.3), or certain? (2) For C,
  is the middle-distance `BLOCK` (93–150 px) certain, or rolled with the block chance
  (0.55 / 0.75) like N17? **[OPEN]** Neither affects Step 2a.
- **N25 — answered (Zhaohui, in chat, as given: "两处都掷概率"):** (1) middle distance, opponent
  blocking, cooldown over → `KICK` rolled with the kick chance (0.5 / 0.3), else `APPROACH`;
  (2) opponent attacking at 93–150 px → `BLOCK` rolled with the block chance (0.55 / 0.75), else
  the next rule by priority.
- **N21 — resolved by probe (Claude Code, 2026-12-12):** headless `push_error()` prints
  `ERROR: …` with a GDScript backtrace, not `SCRIPT ERROR`; the wrapper exits 0 (temporary probe,
  deleted). The illegal-state error log cannot fail a check for the wrong reason.

### Review notes during Step 2b — Claude Code

- **N26 — One reading in the build, for Zhaohui to confirm [OPEN].** Answer 3 says: near, no
  chance to attack → `BLOCK` if the opponent is attacking, otherwise `RETREAT`. Rule 1 (priority 1,
  N17) already rolls the block chance for an attacking opponent within 150 px, and on a failed
  roll goes to "the next rule". If the near rule then chose `BLOCK` again, the roll would never
  matter at near distance (the CPU would always block). The build reads the near rule's `BLOCK`
  as rule 1 itself: near, opponent attacking, failed roll → `RETREAT`
  (`godot/fighter/cpu_fsm.gd`, `_decide`). If Zhaohui wants a certain block at near distance,
  the change is one line, and the test's oracle changes with it.
- **N26 — answered (Zhaohui, in chat, 2026-12-12, as given: "Yes, RETREAT"):** near distance,
  opponent attacking, failed block roll → `RETREAT`, as built. No code or oracle change.

## Revision 5 · 2026-12-12 · Low-health retreat claim dropped — Zhaohui

Zhaohui's answer in chat, as given: "我觉得可以不留" ("I think it need not stay"), on Claude Code's
report that the measurement does not support "retreating also becomes more likely" below 25 % HP
(Revision 2, answer 4): against a blocking P1, `RETREAT` was 0.34 of decisions below 25 HP and
0.44 at full health (`teach/solution/tests/ex3_actions.gd`, printed as a `NOTE`).

- The claim is dropped. The low-health rules stay as built: block chance 0.75, kick chance 0.3,
  rule 2 (low health, kick cooling down, near → `RETREAT`). No code, value or check changes; the
  scenario 3 check asserts the block rate (0.77 vs 0.64).
- Zhaohui's in-play check, in chat, as given: "我玩了，没问题" (recorded in TEST-REPORT.md).

### Review notes on Revision 5 — Claude Code

- **N27 — State chatter, measured [OPEN].** `godot/tests/test_ai_chatter.gd` (predicted failure 2):
  in 600 fight ticks from the round start, P2 flips between `APPROACH` and `RETREAT` 16 times with
  P1 still (18.1 per 600 ticks, runs of up to 5), 10 with P1 blocking, 8 with P1 pacing. Every
  flip is the distance crossing 60 px: near and no kick → `RETREAT`, middle → `APPROACH`. The rules
  give one line for both directions (no hysteresis), so this is the rules, not a fault; the check
  asserts only that no flip lacks a cause. "Against a limit" (Checks for the predicted failures)
  has no number: a limit, or a rule change such as a gap between the retreat and approach lines,
  is Zhaohui's to decide. Nothing was tuned.

## Revision 6 · 2026-12-12 · Chatter limit — Zhaohui

Zhaohui's answer in chat, as given: "1. 3次" ("3 times"), on N27's question of a limit for
`APPROACH` ↔ `RETREAT` flips per 600 ticks.

- **Limit: at most 3 flips per 600 fight ticks.** Asserted as C3 in `godot/tests/test_ai_chatter.gd`.

### Review notes on Revision 6 — Claude Code

- **N28 — The FSM as built fails the limit [OPEN].** C3 fails in all three scenarios: 18.1,
  10.0 and 9.6 flips per 600 ticks (P1 still, blocking, pacing). C2 still passes: every flip is
  the 60 px line, as the rules say. The check was not weakened and no value was tuned (brief,
  implementation note). Meeting the limit needs a rule change, which is Zhaohui's to make: for
  example a gap between the line where P2 starts retreating and the line where it starts
  approaching, or holding `RETREAT` for longer than one decision. Until then the failure stands
  and TEST-REPORT.md records it.

## Revision 7 · 2026-12-12 · Two lines for retreat and approach — Zhaohui

Zhaohui's decision in chat, as given: "改规则，后退和前进用两条线" ("change the rule: use two lines for
retreating and approaching"), then two choices from options Claude Code laid out, as given:
"近于 50 后退，远于 70 前进" and "保持上一个移动状态" (the option's text: keep the last movement state;
if the kick is ready, still roll the kick chance).

- **Retreat line 50 px, approach line 70 px** (replacing the single 60 px line). Far stays 150 px.
- **Near (< 50 px):** as the old near rule: kick ready and opponent not attacking → `KICK` with the
  kick chance, else `RETREAT`; otherwise `RETREAT`.
- **Buffer (50–70 px):** kick ready and opponent not attacking → `KICK` with the kick chance;
  otherwise, and on a failed roll, **the last movement state** (`APPROACH` or `RETREAT`).
- **Middle (> 70 to 150 px):** as the old middle rule.
- Rules 1 (opponent attacking) and the priority order are unchanged.

### Review notes on Revision 7 — Claude Code

- **N29 — Three readings in the build, for Zhaohui to confirm [OPEN].**
  (1) Rule 2 (low health, kick cooling down, near → `RETREAT`) uses the retreat line: < 50 px
  (was < 60). (2) "The last movement state" is the most recent decision that was `APPROACH` or
  `RETREAT` in this round; if there is none yet, `APPROACH`. (3) In the buffer, "opponent
  attacking" is handled by rule 1 first, as everywhere; the buffer rule only sees a failed block
  roll or no attack.
- **N30 — What changes with it.** The exercise 2 oracle and `test_ai_fsm.gd`'s oracle follow the
  new rule; the pins of the game's CPU change and are re-pinned in their own commit; the debug
  view draws the 50 and 70 px lines. The exercise checks stay as they are otherwise.
- **N29 — answered (Zhaohui, in chat, 2026-12-12, as given: "N29 三处都同意"):** all three readings
  confirmed as built: rule 2 uses the retreat line (< 50 px); the last movement state is the most
  recent `APPROACH` or `RETREAT` decision in the round, `APPROACH` if none; rule 1 is handled first
  in the buffer. No code or oracle change.

## Revision 8 · 2026-12-12 · Lines at 30 and 90 px — Zhaohui

Zhaohui kept the chatter limit ("最多3次", at most 3 flips per 600 fight ticks), left the choice to
Claude Code ("剩下的你看吧"), and, shown four candidate changes measured in a temporary copy, chose
one (as given: "Use 30 ／ 90"):

- **Retreat line 30 px, approach line 90 px** (were 50 and 70). Everything else in Revision 7
  stands: near < 30, buffer 30–90 keeps the last movement state (kick still rolled when ready),
  middle > 90 to 150, far > 150; rule 2 uses the retreat line (N29).

### Review notes on Revision 8 — Claude Code

- **N31 — Why Zhaohui chose, not Claude Code.** The four candidates were measured against the
  chatter check itself, so picking the numbers would have been tuning to pass a test (implementation
  note, Revision 2). Measured flips per 600 ticks (P1 still / blocking / pacing): 40 / 80 px
  5.7 / 3.0 / 2.4; **30 / 90 px 3.1 / 2.0 / 2.3**; 50 / 70 with `RETREAT` held 30 ticks
  7.0 / 6.0 / 7.1; both movement states held 30 ticks 8.0 / 4.0 / 9.0. None met the limit in all
  three scenarios.
- **N32 — As built, C3 still fails in one scenario [OPEN].** P1 standing still: 3 flips in 589
  ticks (the round ends by KO), 3.1 per 600, over 3. The other two pass. Not tuned.
- **N33 — What the lines cost.** P2 now lets the opponent come within 30 px before it retreats,
  and between 72 px (Aotake's kick reach) and 90 px it keeps its last movement instead of
  approaching. The debug view draws the 30 and 90 px lines; how it plays is Zhaohui's to see.
- **N32 — answered (Zhaohui, in chat, 2026-12-12, as given: "我觉得可以了", then "N32就这样吧"):**
  accepted as it stands. The rule stays at 30 / 90 px; the chatter check keeps its limit of 3 and
  keeps failing in the P1-still scenario (3.1 per 600 ticks), recorded as a known limitation.
