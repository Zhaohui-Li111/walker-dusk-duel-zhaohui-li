# TYPECHECK.md — GATE T

Reel: `claude-liam-walker-dusk-duel-zhaohui-li-a9-gamedev`  |  Checked: 2026-12-12T21:47  |  Overall: PASS  |  Beats checked: 30  |  FAILs: 0

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | ? | light | min-size §8.1: min text-run height 74px >= floor 41px | PASS | — |
| B02 | ? | — | no-wordy-card §8.5: no prose payload found | PASS | — |
| B03 | ? | — | no-wordy-card §8.5: no prose payload found | PASS | — |
| B04 | ? | light | no-wordy-card §8.5: 2 element(s), 12 words — within budget. Detail: 2 output lines (12 wor… | PASS | — |
| B05 | ? | — | no-wordy-card §8.5: no prose payload found | PASS | — |
| B06 | ? | — | no video | SKIP | — |
| B07 | ? | — | no-wordy-card §8.5: no prose payload found | PASS | — |
| B08 | ? | — | no video | SKIP | — |
| B09 | ? | — | no video | SKIP | — |
| B10 | ? | light | no-wordy-card §8.5: 2 element(s), 6 words — within budget. Detail: 2 output lines (6 words… | PASS | — |
| B11 | ? | — | no video | SKIP | — |
| B12 | ? | light | no-wordy-card §8.5: 2 element(s), 11 words — within budget. Detail: 2 output lines (11 wor… | PASS | — |
| B13 | ? | — | no video | SKIP | — |
| B14 | ? | light | no-wordy-card §8.5: 2 element(s), 11 words — within budget. Detail: 2 output lines (11 wor… | PASS | — |
| B15 | ? | — | no video | SKIP | — |
| B16 | ? | light | no-wordy-card §8.5: 2 element(s), 6 words — within budget. Detail: 2 output lines (6 words… | PASS | — |
| B17 | ? | — | no video | SKIP | — |
| B18 | ? | — | no-wordy-card §8.5: no prose payload found | PASS | — |
| B19 | ? | — | no-wordy-card §8.5: no prose payload found | PASS | — |
| B20 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B21 | ? | light | no-wordy-card §8.5: 2 element(s), 3 words — within budget. Detail: 2 output lines (3 words… | PASS | — |
| B22 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B23 | ? | light | no-wordy-card §8.5: 2 element(s), 3 words — within budget. Detail: 2 output lines (3 words… | PASS | — |
| B24 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B25 | ? | — | no-wordy-card §8.5: no prose payload found | PASS | — |
| B26 | ? | — | no-wordy-card §8.5: no prose payload found | PASS | — |
| B27 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B28 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B29 | ? | light | min-size §8.1: min text-run height 49px >= floor 41px | PASS | — |

---

## Failures requiring action before cut

*None — GATE T PASS.*
---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 18 | 0 |
| min-size §8.1 | 15 | 0 |
| overflow §8.2 | 15 | 0 |
| contrast §8.3 | 15 | 0 |
| contrast-local §8.3b | 15 | 0 |
| bbox-overlap §8.6b | 15 | 0 |
| card-clip §8.13 | 15 | 0 |
| kerning §8.4 | 0 | 0 |
| redundancy §8.10 (advisory) | 4 | 0 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
