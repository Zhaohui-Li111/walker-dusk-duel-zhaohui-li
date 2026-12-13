# 从零实现一个游戏 AI 状态机

> Zhaohui Li 的原文（2026-12-12）；英文译本见 [TUTORIAL.md](TUTORIAL.md)。Claude Code 建议、Zhaohui
> 采纳的修改，在源文件中用 `<!-- E1 … -->` 与 `<!-- /E1 -->` 注释标出（E1–E7），并记录在 SOURCES.md。
> 其余文字为 Zhaohui 原文，只加了 Markdown 标题和列表符号。

<!-- E6（Claude Code 的修改，Zhaohui 2026-12-12 采纳）：学习目标，逐字取自 CHANGE-BRIEF.md 附录中
     Zhaohui 的原文。 -->
## 学习目标

完成学习后，学习者能够：

1. 理解有限状态机的基本概念，并识别游戏 AI 中的状态、事件和转换条件。
2. 将传统的 if/elif 决策逻辑重构为结构清晰的 FSM。
3. 根据对手距离、攻击行为和角色状态设计合理的状态转换规则。
4. 使用 Godot 和 GDScript 实现可重复执行的 AI 决策逻辑。
5. 使用自动化测试验证 AI 的状态转换、行为正确性和确定性。
<!-- /E6 -->

## 1. 为什么游戏 AI 需要状态机？

想象一下，你正在制作一款格斗游戏。玩家可以移动、出拳、踢腿和防御，而电脑控制的对手也需要根据玩家的行为作出反应。

最直接的办法，是不断检查玩家与 AI 之间的距离、双方的生命值，以及玩家当前是否正在攻击，然后决定 AI 下一步应该做什么。

但随着行为越来越多，判断条件也会越来越复杂：

- 如果玩家正在攻击，AI 应该考虑防御。
- 如果 AI 的生命值很低，可能需要后退。
- 如果双方距离较远，AI 应该尝试接近。
- 如果攻击还在冷却中，AI 就不能重复执行攻击。

当所有判断都混合在一个大型条件语句中时，代码会变得难以阅读和维护。修改一个行为，也可能意外影响其他行为。

有限状态机（Finite State Machine，简称 FSM）提供了一种更清晰的组织方式。

它的核心思想很简单：在任意时刻，AI 都处于一个明确的状态中，并根据当前条件决定是否切换到另一个状态。

例如，一个简单的格斗 AI 可以包含以下状态：

- IDLE：等待或保持待机。
- APPROACH：向玩家靠近。
- RETREAT：远离玩家。
- BLOCK：防御玩家的攻击。
- KICK：执行踢腿动作。

状态机将 AI 的行为拆分成独立的部分。每个状态负责表达一种行为，而状态之间的转换规则负责决定 AI 什么时候改变行为。

这样，我们就可以分别思考三个问题：

1. AI 当前处于什么状态？
2. 在什么条件下应该切换状态？
3. 进入一个状态之后，应该执行什么动作？

接下来的练习会从状态结构开始，逐步实现状态转换、动作执行和确定性行为。最终，你将能够理解一个完整的游戏 AI 状态机是如何工作的。

## 2. 练习一：建立状态结构

<!-- E5（Claude Code 的修改，Zhaohui 2026-12-12 采纳）：首次导入、Git Bash、GODOT。 -->
### 第一次运行检查之前

所有命令都在仓库根目录运行；Windows 上请用 Git Bash（或任何 Unix shell）。如果 `godot` 不在 PATH 中，先把 `GODOT` 指向 Godot 4.7.2 的 console 版本，例如：

```bash
export GODOT=~/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe
```

然后在第一次运行检查之前，导入一次 starter 项目：

```bash
"${GODOT:-godot}" --headless --path teach/starter --import
```

`scripts/run-test.sh` 设置了 `GODOT` 就用它，否则用 `godot`。
<!-- /E5 -->

<!-- E8（Claude Code 的修改，Zhaohui 2026-12-12 采纳，来自新克隆走查） -->
Windows 11 的右键菜单第一层没有 Git Bash：先选“显示更多选项”（或按 Shift+F10），再选“Open Git Bash here”。也可以从开始菜单打开 Git Bash，再 `cd` 到文件夹，例如 `cd /d/tmp/walker-dusk-duel-zhaohui-li`。
<!-- /E8 -->

<!-- E9（Claude Code 的修改，Zhaohui 2026-12-12 采纳，来自新克隆走查） -->
GDScript 用 Tab 缩进，同一个文件不能混用 Tab 和空格。请用 Godot 自带的脚本编辑器写练习，或者把编辑器设成用 Tab 缩进（VS Code：点状态栏的“Spaces: 4”，再选“Indent Using Tabs”；菜单 View → Appearance → Render Whitespace 可以看出哪里是空格、哪里是 Tab）。如果检查只打印 `Could not resolve class "CpuFsm", because of a parser error`，说明你的 `cpu_fsm.gd` 无法解析，检查加载不了它。下面这条命令会显示真正出错的行：

```bash
"${GODOT:-godot}" --headless --path teach/starter --check-only --script res://ai/cpu_fsm.gd 2>&1
```
<!-- /E9 -->

学习目标：目标 1、目标 2

在这个练习中，我们首先要解决的问题是：如何让 AI 明确知道自己当前处于什么状态，以及如何读取和更新这些状态。

一个好的状态机不应该把所有行为都混在一起。我们需要先定义状态，并建立清晰的数据结构。

本练习需要完成：

<!-- E1、E2（Claude Code 的修改，Zhaohui 2026-12-12 采纳）：read() 就是 update 函数及其职责；
     1a、1b 两个区域。替换了原来把 read() 和 update 函数写成两件事的两条。 -->
- 定义 AI 的初始状态（区域 `EXERCISE 1a`）。
- 实现 `read()`，也就是状态机的 update 函数（区域 `EXERCISE 1b`）。角色每个战斗 tick 调用它一次。它本身不读取游戏局面，读取局面是练习二中规则的事。每次调用时它：
  - 在 `reads` 中计数一次，并把 `cooldown` 减 1（最小为 0）；
  - 如果 `state` 不是 `State` 中的值：在 `errors` 中计数，用 `push_error()` 报告，回到 `IDLE`，并立即返回一个空的 `Intent`；
  - 否则，当 `ticks_to_decision` 已经到 0 时调用 `_decide()`（练习二），所以 AI 每 10 次调用决策一次；把 `ticks_to_decision` 减 1；然后返回当前状态的动作 `_act()`（练习三）。
<!-- /E1、E2 -->

<!-- E11（Claude Code 的修改，Zhaohui 2026-12-12 采纳，来自试做） -->
AI 从 `IDLE` 开始：回合刚开始时它还没做过任何决定。`IDLE` 不往 `Intent` 里写任何东西，正好持续一个决策周期（10 次调用）。第一次决策选出第一个真正的状态。
<!-- /E11 -->

<!-- E12（Claude Code 的修改，Zhaohui 2026-12-12 采纳，来自试做） -->
每次调用先判断，再倒数：

| 第几次调用（从 0 数） | 调用前 `ticks_to_decision` | 决策吗？ | 调用后 |
|---|---|---|---|
| 0 | 10 | 否 | 9 |
| 1 | 9 | 否 | 8 |
| … | … | … | … |
| 9 | 1 | 否 | 0 |
| 10 | 0 | **是**（`_enter()` 把它设回 10；BLOCK 设回 20） | 9（BLOCK 为 19） |
| 20 | 0 | **是**（如果第 10 次选了 BLOCK，则改在第 30 次） | 9 |
<!-- /E12 -->

你需要修改的代码位于：
`teach/starter/ai/cpu_fsm.gd`
<!-- E2（Claude Code 的修改，Zhaohui 2026-12-12 采纳） -->
请在标记为 `EXERCISE 1a` 和 `EXERCISE 1b` 的两个区域内完成代码，不要修改其他区域。
<!-- /E2 -->
运行检查：

```
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_state_structure.gd 60
```

检查文件：`tests/ex1_state_structure.gd`，共 9 项检查。

## 3. 练习二：实现状态转换

学习目标：目标 3

有了状态结构之后，下一步就是让 AI 能够根据游戏情况选择正确的行为。

状态转换是 FSM 的核心。AI 不应该随意改变状态，而应该按照明确的规则和优先级作出决定。

例如，当玩家正在近距离攻击时，防御应该优先于普通移动；当 AI 生命值较低且距离玩家很近时，则需要考虑撤退。

本项目使用以下规则组织状态转换：

<!-- E3（Claude Code 的修改，Zhaohui 2026-12-12 采纳）：补全距离、概率和冷却，与
     teach/starter/ai/cpu_fsm.gd 第 17–30 行及 CHANGE-BRIEF.md Revisions 2–8 一致。替换了原来较短的
     四条规则；原第 4 条“保留最后的移动状态”按代码只适用于 30–90 px 缓冲区。 -->
1. 玩家在 150 px 以内正在攻击：按防御概率进入 BLOCK（0.55；AI 生命值低于 25 % 时为 0.75）。掷骰失败则继续看下一条规则。
2. AI 生命值低于 25 %、踢腿仍在冷却、且距离小于 30 px：RETREAT。
3. 否则按距离（两名角色原点之间）：
   - 大于 150 px：APPROACH；
   - 大于 90 且不超过 150 px：玩家在防御且踢腿已就绪时，按踢腿概率进入 KICK（0.5；生命值低于 25 % 时为 0.3），否则 APPROACH；
   - 30 到 90 px：踢腿已就绪且玩家没有在攻击时，按踢腿概率进入 KICK；否则，以及掷骰失败时，保留最后的移动状态（本回合最后一次 APPROACH 或 RETREAT；还没有时为 APPROACH）；
   - 小于 30 px：踢腿已就绪且玩家没有在攻击时，按踢腿概率进入 KICK；否则，以及掷骰失败时，RETREAT。

AI 每 10 个 tick 决策一次；BLOCK 保持 20 个 tick。踢腿之后冷却 40 个 tick（`cooldown` 为 0 时就绪）。概率不是必然：用 `rng.randf() < chance` 掷骰，并且只在规则要求的地方掷。同样的规则也写在 `teach/starter/ai/cpu_fsm.gd` 开头（第 17–30 行）。
<!-- /E3 -->

注意：规则的先后顺序很重要。如果低优先级规则先执行，AI 可能会忽略更紧急的情况。

本练习需要实现 `_decide()`，并按照优先级排列判断规则。
运行检查：

```
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex2_transitions.gd 60
```

检查文件：`tests/ex2_transitions.gd`，共 10 项检查。

## 4. 练习三：动作与确定性

学习目标：目标 4、目标 5

能够正确选择状态，并不意味着 AI 已经能够正确行动。

例如，AI 进入 BLOCK 状态之后，需要执行防御动作；进入 KICK 状态之后，需要执行踢腿动作。

因此，我们还需要明确区分两个过程：

- 进入状态时应该做什么？
- 处于状态期间应该持续做什么？

本练习通过两个函数实现这部分逻辑：

- `_enter()`：处理进入状态时的行为。
- `_act()`：执行当前状态对应的动作。

<!-- E10（Claude Code 的修改，Zhaohui 2026-12-12 采纳，来自新克隆走查） -->
`Intent` 的字段在 `teach/starter/fighter/intent.gd` 中：`move`、`jump`、`crouch`、`block`、`attack`。`move` 是屏幕方向（-1 向左，+1 向右），不是前进或后退，所以朝向对手的方向要用两人的位置（`f.opponent.position.x` 和 `f.position.x`）算出来。`attack` 表示“这一 tick 按下”：踢腿只在 AI 进入 KICK 的那个 tick 按一次，而不是在 KICK 状态的每个 tick 都按。每个状态做什么，见 `cpu_fsm.gd` 开头的表（第 10–15 行）。
<!-- /E10 -->

每个状态都有自己的 Intent（行为意图）。将状态判断和动作执行分开，可以让代码更容易理解，也便于测试。

此外，确定性也非常重要。同样的输入和初始条件，应当能够得到可重复的行为结果。这使我们能够通过自动化测试验证 AI，而不是仅凭观察判断它是否正确。
运行检查：

```
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex3_actions.gd 60
```

检查文件：`tests/ex3_actions.gd`，共 13 项检查。

## 5. 状态转换示意图

下面是一个简化的状态关系图。它用于帮助理解 AI 在不同情况下可能发生的状态转换，并不代表完整的优先级规则。

<!-- E4（Claude Code 的修改，Zhaohui 2026-12-12 采纳）：改为 Mermaid 代码块；删除代码中不存在的
     “KICK --> IDLE : 回合结束”；补充关于 IDLE 的一句。 -->
```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> APPROACH : 玩家距离较远
    APPROACH --> BLOCK : 玩家近距离攻击
    APPROACH --> KICK : 满足攻击条件
    KICK --> RETREAT : 生命值较低且距离很近
    BLOCK --> APPROACH : 威胁解除
    RETREAT --> APPROACH : 距离恢复
```

AI 只在回合开始时（每个回合都会新建一个状态机）和出现非法状态之后处于 `IDLE`；没有任何规则会让它回到 `IDLE`。
<!-- /E4 -->

实际项目中，状态转换还受到距离阈值、攻击冷却、生命值和决策间隔等条件影响。请以 Exercise 2 中实现的规则为准。

## 6. 课后挑战：给 AI 增加一种新行为

完成三个练习后，你已经掌握了状态结构、状态转换和动作执行的基本方法。

现在尝试进一步扩展这个 AI：
挑战：增加一个新的状态。
例如，你可以增加一个 CROUCH（下蹲）状态。
要求：

1. 在状态枚举中增加新状态。
2. 为它设计明确的进入条件。
3. 将它放在合理的规则优先级中。
4. 实现进入状态和执行动作的逻辑。
5. 编写一个自动化测试，验证 AI 在指定条件下能够进入这个状态。

<!-- E7（Claude Code 的修改，Zhaohui 2026-12-12 采纳） -->
与练习不同，挑战题可以修改练习区域之外的代码：`State` 枚举，以及新状态需要的其他代码。（`Intent` 已经有 `crouch` 字段。）
<!-- /E7 -->

思考一下：如果新状态的优先级太高，会不会导致 AI 频繁改变行为？如果优先级太低，又会不会导致它永远无法执行？
这也是状态机设计中需要认真考虑的问题。
