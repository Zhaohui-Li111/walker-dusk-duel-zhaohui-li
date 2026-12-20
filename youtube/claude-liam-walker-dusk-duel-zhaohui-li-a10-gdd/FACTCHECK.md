# FACTCHECK — "Dusk Duel, Specified"

Every factual claim in the narration, with its source. Repository paths are at `f08a0bf` (copies in `evidence/`).
"Log" means film 1's take-4 driver log (`capture/run-{a,b}-log.jsonl`), ticks at 60 per second.

| Beat | Claim | Source | Status |
|---|---|---|---|
| B00 | One-on-one martial-arts duel at dusk | GDD.md:25 | OK |
| B00 | The ask on screen is a reconstruction | labelled on screen; Zhaohui asked for the film in chat, not with this prompt | OK, labelled |
| B00 | 11 sections; 37 features 24/4/7/2; 4 gates pending | GDD.md `## ` headings; :383-385; :387-393 | OK |
| B01 | Seven features only proposed | GDD.md:384-385 | OK |
| B02 | Version 1, 2026-10-22; appendix by Claude Code 2026-12-17 | GDD.md:3, :320 | OK |
| B02 | 24 tested / 4 implemented / 7 proposed / 2 pending only | GDD.md:383-385 | OK |
| B02 | Tested can still carry a pending decision | GDD.md:333 | OK |
| B03 | Concept wording; four pillars | GDD.md:25-28, :40-45 | OK |
| B03 | Felt hit, music stop, rematch tested; read the opponent pending | GDD.md A.1 P-02, C-07, P-04, G-04, A-05 | OK |
| B04 | Easy; opening punch whiffs from ~200 px | log `attack` result whiff, gap 177.5 px; driver difficulty easy | OK ("almost two hundred") |
| B05 | 4-frame hitstop, then stun, pushed away | GDD.md:152-153 | OK |
| B05 | main.gd skips the step in hitstop | CLAUDE.md "State machine" (`main.gd:56-62`) | OK |
| B05 | Push and hitstop hold both checked | GDD.md A.1 C-07 | OK |
| B06 | Red hurt flash, white spark | capture stills `_qc/probe/hit_1139.png`, `hit_1141.png` | OK, observed |
| B06 | Version 1 "drawn in code"; build added A5/A6/A7 work | GDD.md:79, A.4 :445, A.1 P-02 | OK |
| B07 | v1 7/5/16; build frames 0-7, 8-12, 13-27 = 8/5/15; both 28 | GDD.md:144, :439 | OK |
| B07 | Which numbers belong: Zhaohui's call | GDD.md:434-435 | OK |
| B08 | Flow; start menu with focus added; rematch with no menu; Esc → pause menu with Quit to Title | GDD.md §3, A.4 :442-443, A.1 G-04; capture | OK |
| B08 | Modes, ladders, best of three proposed | GDD.md A.1 X-01 | OK |
| B09 | Silhouettes, one skeleton; test checks every state's art; art generated; provenance listed | GDD.md:98-100, A.1 P-01, A.3 | OK |
| B10 | Once per event; duck/stop/restart tested; mutes saved; distinctness a listening question | GDD.md:259-260, A.1 P-03, P-04, S-01, P-06 | OK |
| B12 | Custom kinematics; resolves once; tested at 30/60/144 and realtime | GDD.md:295-297, A.1 G-05, C-06 | OK |
| B12 | P2 on the FSM; tests through a wrapper; Zhaohui played all three levels | GDD.md A.4 :447-448 | OK |
| B13 | Ladder, two guardians, four stages, Ki moves, versus: not built; only stage 1 | GDD.md §5-§7.4, A.1 X-01–X-06, S-07 | OK |
| B13 | "rematch prompt is already waiting" true | GDD.md:125; A.1 G-04 | OK |
| B13 | Scope: Zhaohui's decision | GDD.md A.5 :454-455 | OK |
| B14 | Four gates need person, date, revision; none recorded; briefs are decisions, not sign-offs | GDD.md:389-393 | OK |
| B14 | No out-of-scope, risks, open questions; writing them is Zhaohui's | GDD.md:413-418 | OK |
| B15 | v1 CPU 55/50/40/10; normal 45/55/12/10; menus, props, effects, Web | GDD.md A.4 :439-446 | OK |
| B16 | Five A8 items; predictions (decision 8; Revision 2 A1); results confirmed (Revision 4) | pitch/PROJECT-BRIEF.md:475-480; CHANGE-BRIEF.md decision 8, Revision 2, Revision 4; README "Pitch ledger" | OK |
| B17 | Zhaohui's account, original and translation; "No browser was tried" | FRICTIONAL.md:1527-1559 | OK, quoted as given |
| B18 | v1 CPU every 10 frames, fixed chances; FSM five states; lines 30/90 with buffer | GDD.md:159-161; cpu_fsm.gd:17-29, :50-52 | OK |
| B18 | Known limitation accepted: P1 still, slightly over the limit | TEST-REPORT A10 (3.1 flips per 600 against 3, A9 N32) | OK |
| B19 | Level table; low HP +0.2 / -0.2; normal default | cpu_fsm.gd:59-62; CHANGE-BRIEF Revisions 2-3 | OK |
| B19 | Test checks shares, not feel | TEST-REPORT A10 L4-L6, margins ± 0.14-0.15 | OK |
| B20 | Easy counts down from 13, hard from 6 | log decision events (`next` 13 at easy, 6 at hard); capture | OK |
| B20 | Same script: 44 left at easy; lost with Aotake on 50 | log `round_over` (A: 44-0; B: 0-50) | OK |
| B21 | `current_state` read-only; assignment ignored and logged | cpu_fsm.gd:75-79; TEST-REPORT S2/S3 | OK |
| B21 | Prediction 9; eight cases; 799 of 799 reads equal | CHANGE-BRIEF prediction 9; audit log (8 × "all 799 reads equal") | OK |
| B22 | Pause held 2.5 s, no decision, no health change | log: pause held 150 ticks; driver PAUSE check | OK |
| B22 | A9 tests never paused; no bug; mutation fails 16 times | TEST-REPORT A10 pause audit; mutation log 16 FAIL lines | OK |
| B23 | Mutes and level in user://settings.json; version read first | settings_store.gd:6-11, :47-48; README A10 | OK |
| B23 | Cut-off file planted; orange warning; not overwritten; press saves | capture/settings-0 (33 bytes); log checks A1-A3 | OK |
| B24 | Three predicted failures, each as predicted | CHANGE-BRIEF Revision 2 A3; TEST-REPORT T3-T6 | OK |
| B24 | Newer-file overwrite mutation fails T4 | TEST-REPORT; mutation log | OK |
| B24 | Prediction 10 wrong; a test's main gets no save path | TEST-REPORT "Prediction 10", T8 | OK |
| B25 | Run B: music off, hard, no warning | log check B1; capture | OK |
| B25 | Zhaohui's relaunch: "对，和之前一样" (yes, the same as before) | TEST-REPORT A10 "Settings survive a restart" | OK, quoted with date |
| B26 | Preset: Compatibility, tests and previews excluded | export_presets.cfg exclude_filter; project renderer gl_compatibility | OK |
| B26 | Pack exit 0, 173 files, 0 from tests; release fails, two templates missing | logs a10r7_* (grep output shown); TEST-REPORT run 7 | OK |
| B26 | Source-ready, not export-ready; nothing in a browser | README A10; TEST-REPORT "Environment" | OK |
| B27 | Prediction 11 three parts and their results; ZIP not PCK | CHANGE-BRIEF Revision 3 (A2), A14; TEST-REPORT A10 | OK |
| B27 | Clean clone reproduced every count, one known failure, 173 = 173 | logs/a10r8_clone summary | OK |
| B28 | Five capacities, moments and commits; TO plan proposed by Claude Code, approved by Zhaohui; PA change by Claude Code under approval | FRICTIONAL.md:1561-1645 (Record notes kept) | OK, not upgraded |
| B29 | Counts; implemented four = G-02, C-03, S-05, S-06 | GDD.md:383-385 | OK |
| B30 | A-05 is human decision pending | GDD.md:362 | OK |
| B31 | Title and channel | OUTRO-LOCK | OK |

Names: Zhaohui voiced "Jow-hway", Akaken "Ah-kah-ken", Aotake "Ah-oh-tah-keh" (respellings); on-screen text uses the
real spellings.
