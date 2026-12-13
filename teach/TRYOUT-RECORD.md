# Tryout record

> Template by Claude Code, 2026-12-12, from the A9 handout (Step 5; "3. Use It", Tryout).
> Filled in by Claude Code on 2026-12-12 from what Zhaohui told it in chat. Zhaohui's answers are
> quoted as given; English translations are in brackets. Nothing was added that Zhaohui did not
> say. A field Zhaohui did not answer says **not recorded**.

## 1. Who and when

- Date: 2026-12-12 (Zhaohui: "今天" [today]).
- Person: "CSYE 7270 的一位同学" [a classmate in CSYE 7270]. Not named.
- What they already knew (Godot? GDScript? game AI?): **not recorded.**
- Machine and Godot version they used: the classmate's own computer ("他的电脑" [their computer]).
  Godot version **not recorded**.
- Did they start from a fresh clone, or from your folder? From the classmate's own computer, so
  not from Zhaohui's folder; how the repository got there, and at which revision, **not recorded**.
- Did they use only the tutorial, or did you help? Zhaohui helped once: "我说了容易出现tab之类的错误"
  [I told them that tab-type errors are easy to make]. When, and in which words, not recorded.

## 2. What they attempted

- Exercise(s): 1, 2 and 3 ("都做了" [did all of them]).
- Starting point: `teach/starter`; revision **not recorded**.
- Time spent: about half an hour ("大概半个小时").
- Finished? **Not recorded** (the checks' last lines were not kept).

## 3. Where they got stuck

As the classmate fed it back to Zhaohui ("是他反馈给我的" [they gave this feedback to me]), in
Zhaohui's summary; the order in which they happened was not recorded.

| # | What they were trying to do | What they did | What the check printed | How they got past it |
|---|---|---|---|---|
| 1 | Exercise 1: the initial state, `IDLE` | hesitated over `IDLE` as the initial state | not recorded | not recorded |
| 2 | Exercise 1: `read()`'s decision clock | was unsure of the order of the `ticks_to_decision` countdown | a FAIL line appeared ("出现了" [it appeared]); its text was not kept. On this point the check that fails is check 3 (`FAIL [3] the first decision is on read 10, counted from 0 (got …)`), but which check failed was not recorded | with the FAIL and HINT messages (row 3 below) |
| 3 | — | read the FAIL and HINT messages | not recorded | "看到 FAIL 和 HINT 后，能够更清楚地理解测试要求" [after seeing FAIL and HINT, understood more clearly what the test required] |

## 4. Their actual words

The classmate's own words were not recorded. Zhaohui's summary of the feedback, as given:

- "在理解 `IDLE` 初始状态时有些犹豫。" [Somewhat hesitant in understanding the `IDLE` initial state.]
- "对 `ticks_to_decision` 的倒计时顺序不太确定。" [Not quite sure of the order of the `ticks_to_decision` countdown.]
- "看到 FAIL 和 HINT 后，能够更清楚地理解测试要求。" [After seeing FAIL and HINT, could understand the test requirements more clearly.]

## 5. Predicted challenges against what happened

The four predictions are Zhaohui's (brief, "Predicted learner challenges").

| Predicted challenge | Seen in the tryout? (yes / no / not reached), and the evidence |
|---|---|
| 1 Confusing states with transition conditions; not knowing when the state should change | **Yes, in part:** the *when* — the order of the decision countdown, and why the AI starts in `IDLE` — was the classmate's uncertainty (section 4, items 1–2). The same order was misread twice in Zhaohui's fresh-clone walkthrough (`teach/DEBUGGING.md` 5.3), on the old HINT; the classmate's revision, and so which HINT they saw, was not recorded. |
| 2 Not knowing how to set priority when several conditions hold | Not reported. All three exercises were attempted; nothing about exercise 2 was fed back. |
| 3 Mixing state decisions with the fighter's actions | Not reported. |
| 4 Not understanding why a fixed seed is needed | Not reported. |
| Anything not predicted | Indentation (tab) errors were expected by Zhaohui, who warned the classmate (section 1); whether they happened was not recorded. |

## 6. What you changed in response

Two edits to exercise 1 of `teach/TUTORIAL.md` and `teach/TUTORIAL.zh.md`, suggested by Claude
Code and adopted by Zhaohui ("Adopt both", 2026-12-12), marked `<!-- E11 -->` and `<!-- E12 -->`:

- **E11**, for the hesitation over `IDLE`. Before: the section said only "Define the AI's initial
  state (region `EXERCISE 1a`)". Now: a paragraph after it says why the AI starts in `IDLE` (no
  decision yet), that `IDLE` writes nothing to the `Intent`, and that it lasts one decision period
  (10 calls).
- **E12**, for the countdown order. Before: the order was given in one sentence ("when
  `ticks_to_decision` has reached 0, calls `_decide()`…; counts `ticks_to_decision` down by one").
  Now: "decide first, then count down", and a table of calls 0, 1, 9, 10 and 20 with
  `ticks_to_decision` before and after, including BLOCK's 20.
- Commit: the one that adds this record.

## 7. Their logs (optional)

None: the checks ran on the classmate's computer, and no logs were kept.
