# FACTCHECK — "Dusk Duel, State by State"

Every factual claim in the narration or on screen, and where it was checked. "Repo" means
`walker-dusk-duel-zhaohui-li` at HEAD `faf7544` (the tryout record and E11/E12 were committed there
during the build; the paragraph below describes the state when the claims were first checked). `godot/` is unchanged since `195f8eb` and had no
uncommitted changes when the film was built (`git status --short godot` lists only untracked `.uid`
files). `teach/starter/` is unchanged since `83776e3` (clean). The top-level docs and `teach/*.md`
had **uncommitted** changes (the tryout record, E11/E12, README/SOURCES/TEST-REPORT tryout rows);
the film quotes those working-tree files, and says so in SOURCES.md. Line numbers below are the
working-tree files on 2026-12-12.

| Beat | Claim | Checked against | Result |
|---|---|---|---|
| B00 | A9 teaches one game-AI technique, an FSM for the CPU opponent Aotake | CHANGE-BRIEF.md "The technique"; main.gd:37, :94 (`CpuFsm`) | ✓ |
| B00 | Zhaohui chose the technique, wrote the rules, learner, objectives, tutorial | SOURCES.md "Who did what in A9" (Zhaohui); CHANGE-BRIEF authorship note, Revisions 2–8; teach/TUTORIAL.md authorship note | ✓ |
| B00 | Claude Code built the machine, debug view, tests, teaching projects | SOURCES.md "Who did what in A9" (Claude Code) | ✓ |
| B00 | RESULT lines: 32/0, 10/0, 19/0; chatter 9 checks 1 failed (3.1 vs 3, N32); 5.5–6.5 µs vs 500 µs | TEST-REPORT.md A9 "Revision 8" table, "Cost after Revision 8" (6.0 / 6.5 / 5.5 µs), "Fresh clone, machine part"; README A9 limitations | ✓ |
| B00 | The Walker prompt | **Reconstruction**, labelled "reconstructed ask · illustrative" on screen | labelled |
| B01 | One state at a time; decisions every 10 ticks; tests prove the rules, not the fun; fairness took Zhaohui's play | cpu_fsm.gd:6-8, :37; TEST-REPORT A9 Honest limitations (last two bullets), Human checks | ✓ |
| B02 | Nystrom's four properties of an FSM (quoted on screen) | gameprogrammingpatterns.com/state.html, fetched 2026-12-12 (verbatim bullets) | ✓ |
| B02 | Five states IDLE, APPROACH, RETREAT, BLOCK, KICK; an attack or a ready kick leaves APPROACH | cpu_fsm.gd:35, :111-136 | ✓ (diagram labelled "simplified") |
| B03 | Nystrom: in games FSMs are best known for AI | same page: "In games, they are most known for being used in AI…" | ✓ |
| B03 | Orkin, GDC 2006 paper: nearly every game with AI uses some form of FSM; F.E.A.R.'s characters' FSM has only three states (Goto, Animate, UseSmartObject); A* plans the rest | Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", Monolith Productions / MIT Media Lab, GDC 2006, p. 1 (copy fetched from gamedevs.org/uploads/three-states-plan-ai-of-fear.pdf, text extracted with pdftotext, 2026-12-12) | ✓ (quoted) |
| B03 | The four if/elif problems are Zhaohui's reading for this game | CHANGE-BRIEF.md "The technique — Zhaohui" | ✓ |
| B04 | Old chain: line 50 block on a chance, 53 walk in, 55 step back, 57 kick; no named mode; kept for its tests | godot/fighter/cpu_controller.gd:41-62 (shown verbatim); CHANGE-BRIEF Revision 2 answer 8 (option B) | ✓ |
| B05 | The learner; the five objectives (abridged on screen, "full text" pointer); 1–2 → ex 1, 3 → ex 2, 4–5 → ex 3 | CHANGE-BRIEF.md "The learner", "Learning objectives", Revision 2 answer 11 | ✓ |
| B06 | Movie Maker capture of an isolated copy; scripted keys; F2 turns the view on; off at start | tools/capture_a9.gd; capture/a9_play.log ("ai_debug: on"); ai_debug.gd:25 | ✓ |
| B06 | Fighters start 200 px apart; IDLE for 10 ticks; first decision APPROACH "3 far"; middle past 150; buffer inside 90 rolls a ready kick; first kick whiffs, next lands | main.gd:92-93; capture/a9_play.log: fight tick 180, DECISION 0 read 10 tick 191 (200.0 px), 3 middle at 140.0 px (tick 231), KICK buffer at 80.0 px (271) WHIFF 283, KICK at 48.5 px (321) HIT 328 | ✓ |
| B07 | Line 1 = state + rule; line 2 = next decision + cooldown; LOW HP below 25; marks at 30/90/150 both sides; line to the opponent coloured by band; read-only | ai_debug.gd:1-11, :59-63, :76-84 | ✓ |
| B07 | A test: same state on all 600 ticks; turning it on changes no decision | TEST-REPORT A9 "Debug view" D2, D6 | ✓ |
| B08 | P1 walks in, kicks, blocks P2's kicks — by script | tools/capture_a9.gd `_bot()`; capture log INPUT lines | ✓ |
| B08 | Block chance 0.55 when P1 attacks within 150 | cpu_fsm.gd:43, :111 | ✓ |
| B08 | The first kick lands before a decision tick; the next decision is BLOCK, rule 1; block held 20 ticks; failed roll in the buffer keeps the last movement | log: HIT by P1 529, DECISION BLOCK "1 opponent attacking" 537, next decision 557 (20 ticks); "3 buffer, keep moving" decisions; cpu_fsm.gd:38, :132 | ✓ |
| B09 | P2 drops to 16, then 2; at the wall the debug text runs off screen, LOW HP cut off (frame _qc/wall_2101.png shows "L" only: a defect of ai_debug.gd text placement, reported not fixed); block 0.75, kick 0.3; cornered at the edge; blocks repeatedly until a kick gets through; F2 off on the result screen | capture/a9_play.log: HEALTH P2 16 tick 2077 (line 335), 2 tick 2342 (:371), 23 BLOCK "1 opponent attacking" and 11 RETREAT decisions 2078–2664 at 55.5 px, HIT → 0 at 2665 (:413-414), RESULT 2756 (:415), F2 tap 2846 → "ai_debug: off" (:416-417); cpu_fsm.gd:44, :46; ai_debug.gd:62; frames _qc/frames_check.png (P2 at the right wall) | ✓ (log + visual) |
| B10 | read() once per fight tick; 69 counts; 70 cools down; 71 illegal state → error, IDLE; 79/81 decide first, then count down | cpu_fsm.gd:66-82 (shown verbatim); fighter.gd step() calls controller.read once | ✓ |
| B11 | Round start: IDLE, next counts down, first decision on read 10: APPROACH | log tick 191 "read 10 APPROACH 3 far"; replay frames | ✓ |
| B12 | Priority 1 attack + block roll; 2 low, cooling, near (< 30) → RETREAT; then distance; first true branch wins | cpu_fsm.gd:101-119; CHANGE-BRIEF Revision 2 answer 6; Revision 8 (rule 2 uses 30) | ✓ |
| B13 | P1 kick, next decision BLOCK rule 1, held 20 ticks | log 529 / 537 / 557 | ✓ |
| B14 | > 150 APPROACH; 90–150 approach or kick a blocking opponent; 30–90 buffer: kick roll else last movement; < 30 kick or retreat; Revision 8 replaced a single 60 px line where the CPU flipped | cpu_fsm.gd:117-139; CHANGE-BRIEF Revisions 7–8, N27 | ✓ |
| B14 | Card "chatter: 18.1 → 3.1 flips / 600" | TEST-REPORT A9 chatter table (18.1, P1 still, single line) and Revision 8 (3.1) | ✓ |
| B15 | Inside 30 px RETREAT; in the buffer keeps retreating; then a kick roll | log 375 RETREAT "3 near, retreat" 27.7 px; 385 RETREAT "3 buffer, keep moving" 39.4; 395 KICK "3 buffer" 51.1 | ✓ |
| B16 | _enter sets state, reason, next decision 20 for BLOCK else 10; KICK starts the 40-tick cooldown and queues one press; _act: toward, away, block, kick once; the Intent is all it writes | cpu_fsm.gd:146-171; TEST-REPORT R12 (source scan) | ✓ |
| B17 | KICK chosen, pressed once, lands; cooldown 40 then counts down | log 321 KICK, 328 HIT; overlay `cd` in the replay | ✓ (visual) |
| B18 | 32/0 rules, same seed same decisions (R10); view 10/0; pins 19/0; earlier suites keep their counts; 5.5–6.5 µs per agent vs 500; chatter fails: 3.1 per 600 ticks P1 still vs limit 3, accepted | TEST-REPORT A9 Revision 8 table, Baseline, Cost after Revision 8; CHANGE-BRIEF Revision 6, N32 | ✓ |
| B19 | Starter gives enum, fighter, check; `state = -1`; read returns an empty Intent; learner writes 1a and 1b | teach/starter/ai/cpu_fsm.gd:50-77; TUTORIAL.md §2 | ✓ |
| B20 | Untouched starter: 8 of 9 fail, each on an assertion with a HINT; check 1: ILLEGAL(-1) | capture/try/run1_starter.txt (recorded run in D:\tmp\a9-film-try; wrapper and starter byte-identical, SHA-256 in SOURCES.md) | ✓ |
| B21 | The attempt reproduces the misreading Zhaohui made twice in the fresh-clone walkthrough | teach/DEBUGGING.md 5.3 (misreading A: decrement, then decide); capture/try/diff_attempt1.txt | ✓ (labelled reconstruction) |
| B22 | FAIL [3] got 9; HINT "decide first, then count down"; the HINT was rewritten after Zhaohui's walkthrough; the tryout's classmate was unsure of the same order | capture/try/run2_attempt1.txt; TEST-REPORT A9 cycle 5 (`83776e3`); teach/TRYOUT-RECORD.md §3 row 2, §4 | ✓ |
| B23 | The fix moves one line | capture/try/diff_fix.txt | ✓ |
| B24 | 9 checks, 0 failed, exit 0; a pass shows the code meets the check, not understanding | capture/try/run3_fixed.txt; handout rubric note (paraphrased as a claim of limit) | ✓ |
| B25 | The CROUCH challenge, its five requirements and the priority question | teach/TUTORIAL.md §6 (Zhaohui), E7; Intent has a `crouch` field (TUTORIAL E7) | ✓ |
| B26 | What the checks prove / don't | TEST-REPORT A9 rule table, Debug view, Price, Exercise checks, Honest limitations (margins ± 0.12) | ✓ |
| B26 | Tryout: one CSYE 7270 classmate, exercises 1–3, about 30 minutes, reported by Zhaohui in summary; stuck on IDLE as the start and the countdown order; E11, E12 adopted | teach/TRYOUT-RECORD.md §1-6; SOURCES.md (E11, E12, "Adopt both") | ✓ |
| B27 | Contributions | SOURCES.md "Who did what in A9" | ✓ |
| B27 | Zhaohui's play checks are short verdicts | TEST-REPORT A9 Human checks; Honest limitations | ✓ |
| B27 | Game source shown 195f8eb; teach/ faf7544 (repo HEAD; teach/starter unchanged since 83776e3, shown in B19) | `git log -1 -- godot/`, `git log -1 -- teach/` | ✓ |
| B27 | Next step: player-still chatter under 3 by a rule Zhaohui chooses | CHANGE-BRIEF N28/N32; TUTORIAL-CHECKLIST challenge ideas | proposal (labelled "Next") |
| B28 | Your Turn prompt | Written for the viewer | — |
| B29 | Outro: exact title, @NikBearBrown | OUTRO-LOCK.md | ✓ |

## Not claimed

- No commercial game is described except F.E.A.R., and only in Orkin's own words (B03).
- The scripted P1 is not a human playtest; every capture beat is labelled SCRIPTED-INPUT CAPTURE.
- The learner attempt (B21) and fix (B23) were typed by Claude Code into a scratch copy to reproduce
  DEBUGGING.md 5.3; they are labelled as reconstructions, not a learner's files. The three runs
  (B20, B22, B24) are real output of the repository's wrapper.
- Nothing about how the classmate felt or what they said beyond Zhaohui's summary.
