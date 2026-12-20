# GDD-COVERAGE — "Dusk Duel, Specified"

Document: `GDD.md` at the repository root, version 1 (2026-10-22) plus Appendix A (added by Claude Code in A10
run 8b, 2026-12-17). SHA-256 `98195d42a7219922b1da80cefb96e8902a4421fc4367e3538834a4a9b4e3bfa2`, the same before
and after this build (BUILD-LOG §1). Source revision shown: `f08a0bf`. Machine-readable ledger: `gdd-evidence.json`.

Every top-level `## ` section is narrated; none is excluded. Labels on screen and in `design_status` follow GDD
A.1: proposed, implemented, tested (`observed`), human decision pending (`pending`), and `comparison` where a
beat puts two of them side by side.

| GDD section | Beats | What the narration explains | Exact excerpt on screen |
|---|---|---|---|
| 1. Name of the Game | B03 | the title, as the promise's name; no rule to test | B03 lines 25-28 (§2) |
| 2. Concept | B03, B04 | concept and the four pillars, each against its A.1 label; the core loop in the capture | B03 lines 25-28 |
| 3. Game Flow | B08, B22 | title → round → K.O. → result → rematch; the start menu added (A.4); pause | — (footage) |
| 4. Game Elements / Assets | B06, B13, B15 | effects now A5-A7 work (A.4); planned assets proposed; menus and 3D props, planned → built | — |
| 5. Main Character(s) | B09, B13 | silhouettes, one image per state (tested); readability pending; roster proposed | B09 lines 98-100 |
| 6. Story | B13 | story cards and ending: proposed, diagram only | B13 lines 122-125 |
| 7. Gameplay | B04, B05, B07, B18, B19, B20 | loop and whiff; hitstun causal chain; kick 7/5/16 vs 8/5/15; CPU v1 vs FSM; levels | B05 152-153, B07 144, B18 159-161, B19 190-191 |
| 8. Graphics and Styling | B09, B06 | style, generated art and its provenance (A.3); hit feedback | B09 lines 98-100 |
| 9. Music and Sound Effects | B10 (+ B11 game audio) | once per event, duck / stop / restart (tested); distinctness pending | B10 lines 259-260 |
| 10. Technical Description | B12, B26 | custom kinematics and determinism (tested); CpuController → CpuFsm; target Windows → Web | B12 lines 295-297 |
| Appendix A — A10 feature status | B02, B14, B15, B29 | the four labels and totals; four gates pending, three sections missing; A.4 table; verdict | B02 383-385, B14 391-393 |

## The causal chain (B05)

Experience "Every hit is felt" (§2, line 42) → rule: 4-frame hitstop, 18 frames of hitstun, pushed away
(§7.2, lines 152-153) → owner: `main.gd` skips the step during hitstop (CLAUDE.md, `main.gd:56-62`), the
fighter's hurt state → feedback: the freeze, the red hurt flash, the white spark (seen in B06; colours checked on
stills) → acceptance test: `test_hurt_pushes_away_from_attacker`, hitstop hold in `test_hit_spark_state` (A.1 C-07).

## Version 1 reconciled with the build (A.4), never edited

B07 (kick frames), B15 (seven A.4 rows: kick, CPU numbers, difficulty, menus, props, effects, Web target), B18
(CPU paragraph of version 1 against the FSM), B12 (§10). Each says the text was kept and that changing it is
Zhaohui's decision (GDD lines 434-435).

## Not claimed

No beat presents a proposed feature as gameplay (B13 is a labelled diagram). No test pass is narrated as an
approval. The four human gates (A.2) are pending and unsigned. Fairness and fun (A-05) and distinct hits (P-06)
stay human decision pending.
