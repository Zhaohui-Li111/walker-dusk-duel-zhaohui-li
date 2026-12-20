# PERFORMANCE — walker-dusk-duel, A10 build

Written by Claude Code, A10 run 8a, 2026-12-17, at source `1187550` plus the new
`godot/tests/cost_ai_levels.gd`. Every number below is a headless CPU measurement on one machine.
Nothing here was measured in a browser.

## Environment

- Windows 11 Home (10.0.26300), Godot `4.7.2.stable.official.ed1daf0bf`, GL Compatibility.
- `--headless`, so the dummy renderer is used: **CPU time only, no drawing, no GPU**.
- `--fixed-fps 60` through `scripts/run-test.sh <script> 60 300`. Under `--fixed-fps`, frames are
  not throttled to real time, so wall time per frame is CPU work.
- `APPDATA` pointed at a scratch folder (HANDOFF.md preamble). No setting file is read or written
  by these scripts.
- Other programs were running on the machine (the desktop app, a browser). That is why the means
  move between runs. Medians are the figures used.

## Method

Each script is run three times, each run in a fresh process. Each log is copied aside after its
run (`logs/godot_<script>_60fps_a10_run{1,2,3}.log`).

The measured quantity is engine time per frame. It is the wall time between two frames minus the
script's own per-frame code. A case is compared with a control case in the same process, and
"X − Y" means the difference of the medians. This is the A6 method (TEST-REPORT, A6 "Headless CPU
price"), used again by A9's `cost_ai.gd`.

| Script | Author, assignment | What it prices |
|---|---|---|
| `cost_effects.gd` | agent, A6 (unchanged) | Effect A (hit sparks, 4 bursts alive) and Effect B (embers, field full) against the game on its title screen |
| `cost_ai.gd` | agent, A9 (unchanged) | the CPU FSM at 2 agents, **A9 profile** (`CpuFsm.new(seed)`): F2 − N per agent, and `read()` alone |
| `cost_ai_levels.gd` | agent, A10 run 8a (new) | the same at the three levels the game ships (`CpuFsm.new(seed, level)`): L − N per agent, and `read()` alone |

`cost_ai_levels.gd` was added because `cost_ai.gd` builds the A9 profile. Since run 3, that profile
is not a level the game can choose (brief R3-1). `cost_ai.gd` was left unchanged: earlier tests
and counts are out of scope (CLAUDE.md).

## Effects (A6 script), three fresh processes

Pooled medians over both passes, in µs per frame, from the "DIFFERENCES" block of each log:

| | Run 1 | Run 2 | Run 3 | a6 (2026-11-08, two runs) |
|---|---|---|---|---|
| G − E (the game on its title screen) | +35.0 | +37.0 | +35.0 | — |
| **A − G (Effect A)** | **+10.0** | **+9.0** | **+10.0** | +10.0 / +10.0 |
| **B − G (Effect B)** | **+6.0** | **+5.0** | **+6.0** | +6.0 / +6.0 |
| checks | 24 / 0 | 24 / 0 | 24 / 0 | |

- **Result:** Effect A ≈ 0.010 ms and Effect B ≈ 0.006 ms per frame, the same as at a6. The CPU
  budgets were 0.25 / 0.50 ms (A6 brief), so both remain under budget.
- **Means vary between runs; medians do not.** Run 2's B − G mean is −1.4 µs. Its G case had an
  unusually wide spread (G mean 56.3 against a median of 47). The medians agree in all three runs.

## CPU FSM, A9 profile (A9 script), three fresh processes

Medians in µs per frame. 300 measured frames per case, 2 agents. In the T2 case each agent's
`read()` is timed: 556 calls, not 600, because hitstop skips the step.

| | Run 1 | Run 2 | Run 3 | a9 (2026-12-12, three runs) |
|---|---|---|---|---|
| N fight, no AI | 43.0 | 44.0 | 44.0 | 43.0 / 43.0 / 43.0 |
| F2 fight, two FSMs | 58.0 | 55.0 | 57.0 | 68.0 / 54.0 / 54.0 |
| **(F2 − N) / 2, per agent** | **+7.5** | **+5.5** | **+6.5** | +12.5 / +5.5 / +5.5 |
| `read()` alone: mean / max | 2.92 / 10 | 3.56 / **254** | 3.10 / 37 | 2.84–2.98 / 15–32 |
| checks | 21 / 0 | 21 / 0 | 21 / 0 | 21 / 0 each |

- **Result:** 5.5–7.5 µs per agent against the 500 µs budget, about 1–1.5 % of it. These are the
  a9 figures again: run 2 here matches a9 runs 2 and 3.
- **One slow call in run 2.** A single `read()` took 254 µs. That is still under the 500 µs
  budget, but about 8 times the slowest seen at a9. The other 555 calls in that run averaged under
  3.6 µs. The same thing happened at A9 Revision 7 (1585 µs, once in six runs) and in A10 run 3
  (806 µs, once; three reruns gave 155 / 124 / 27 µs). The cause is not established: it is either
  the OS taking the CPU away during that one call or the FSM's own code. A single-call timer
  cannot tell these apart.

## CPU FSM at the game's levels (new script), three fresh processes

Medians in µs per frame. 2 agents, both on the same level. P1 uses seed 9270 and P2 uses seed
7271, as in `cost_ai.gd`. The `read()` count is P1 + P2. Each agent reads once per stepped tick,
and the counts differ by level because hitstop happens at different moments.

| | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| N fight, no AI | 45.0 | 45.0 | 46.0 |
| **easy, (L − N) / 2 per agent** | **+5.0** | **+5.0** | **+4.5** |
| **normal (the default)** | **+5.5** | **+6.0** | **+6.5** |
| **hard** | **+5.5** | **+5.5** | **+5.0** |
| `read()` easy (562 calls): mean / max | 2.91 / 12 | 2.95 / 32 | 2.92 / 35 |
| `read()` normal (556 calls): mean / max | 2.96 / 11 | 3.11 / 17 | 3.26 / 13 |
| `read()` hard (594 calls): mean / max | 3.29 / 52 | 3.21 / 49 | 3.08 / 22 |
| checks | 20 / 0 | 20 / 0 | 20 / 0 |

- **Result:** 4.5–6.5 µs per agent at every level, under 1.5 % of the budget.
- **Hard costs about the same per call as easy.** Hard decides every 7 ticks instead of 14, but a
  `read()` between decisions only counts down, so its per-call mean is within 0.4 µs of easy's.
- **Hard has the highest maximum (49–52 µs) in two of three runs.** Hard makes the most decisions,
  so the slowest of them is likely to be its slowest call. This is not measured further.
- **Harness fix.** The first three runs of this script (kept as
  `logs/godot_cost_ai_levels_60fps_a10_firstharness_run{1,2,3}.log`) ended 20 checks, 3 failed.
  The failure was the script's own call-count check, which expected 600 reads and ignored hitstop.
  The check was corrected to "each agent reads once per stepped tick, both equal, at most 301".
  The budget checks passed in those first runs too, with figures in the same range.

## What was not measured

- **Desktop against Web.** This was pitch ledger item 3. No Web build exists, because the export
  templates are not installed (decision 2, brief A1), so nothing was measured in a browser. The
  item is **changed**: only the desktop (headless) side exists.
- **GPU.** No windowed run was made in A10. The last GPU figures are A6's (Effect A +0.012 ms,
  Effect B +0.004 ms median, windowed, Intel UHD Graphics; TEST-REPORT A6 "GPU price").
- **Three things are not drawn headless and so are not priced:** the A10 menus (Button nodes), the
  prop room (a `SubViewport` with its own 3D world, open only in phase `props` while the fight is
  not stepped), and the notice text.
- **A full match with rounds and rematches.** Only a fight segment of 300 frames was timed.
- **Frame rate at 30 and 144 fps.** The cost scripts run at 60 only. The behaviour tests run at
  30, 60 and 144 and in realtime (TEST-REPORT, A10).

## Reproduce

From the repository root, with `GODOT` set if `godot` is not on PATH (CLAUDE.md, "Tests"):

```bash
export APPDATA="<a scratch folder>"   # Windows: keeps user:// off the real save folder
scripts/run-test.sh cost_effects.gd 60 300      # three times; copy logs/godot_cost_effects_60fps.log aside each time
scripts/run-test.sh cost_ai.gd 60 300           # three times
scripts/run-test.sh cost_ai_levels.gd 60 300    # three times
```

Each run exits 0 when its checks pass, including the budget checks, and 1 when any check fails.
