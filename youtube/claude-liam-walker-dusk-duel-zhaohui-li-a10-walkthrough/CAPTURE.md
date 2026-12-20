# CAPTURE — "Dusk Duel, Finished"

All gameplay in the film is **SCRIPTED-INPUT CAPTURE**: a real Godot run of the real game, with every key
sent by a script. It is not a playtest. The takes used are **take 4, run A and run B** (2026-12-18).

## Source and copy

- Source: `godot/` at `f08a0bf02ed50694c4173341f2f7a25ed2288efd` (clean). `SOURCE-SNAPSHOT.json`:
  build_id `085c9e6898de2c496907028f76b83ac37c83a0518c5737e2a47429301f5e6854` (262 files).
- Copy: `capture/game`, made by `tools/make_capture_copy.sh`. Harness changes only: the autoload
  `CaptureDriver` (`capture_a10.gd`, a copy of `tools/capture_a10.gd`) and the window override set to
  3840 × 2160. Shaders, scenes, scripts and data are byte-identical to `godot/`.
- Godot 4.7.2 stable console build, GL Compatibility, Intel UHD Graphics, Windows 11.

## Command (per run; `tools/take.sh`)

```
APPDATA=D:/tmp/a10-film1-appdata/take4 Godot_v4.7.2-stable_win64_console.exe --path capture/game \
  --resolution 3840x2160 --fixed-fps 60 --disable-vsync --always-on-top \
  --write-movie capture/run-<x>.avi --quit-after 14000 -- --run=<A|B> --out=<capture dir>
```

Movie Maker with `--fixed-fps 60` renders offline: one movie frame per 1/60 s of game time, however long
it takes (run A: 25 min 25 s; run B: 13 min 33 s). It is not a frame-rate measurement. Frame index =
physics tick (probe: an Enter at tick 220 changes frame 221), so capture time t = tick / 60.

## Save folder

`APPDATA` pointed at a scratch folder. Before run A, `tools/seed_scratch.sh` wrote a cut-off, 33-byte
`settings.json` (`{"version": 1, "music_muted": tru`). Snapshots: `capture/settings-0-before-run-a.json`
(SHA-256 `fc3645e5…`), `settings-1-after-run-a.json` and `settings-2-after-run-b.json` (both 92 bytes,
SHA-256 `b0afa876…`, `{"difficulty": "hard", "effects_muted": false, "music_muted": true, "version": 1}`).
The player's real save folder was not used (BUILD-LOG, "Real save folder").

## Takes used

| Run | File | SHA-256 | Size | Frames | Duration | Driver |
|---|---|---|---|---|---|---|
| A | `capture/run-a.avi` | `b059b9b978f2e0ea4b4296fd9ced4fb3996c0131788713e6a0f20a9a6bd6dbaa` | 1,082,584,216 B | 3256 | 54.267 s | exit 0; 32 checks, 0 failed |
| B | `capture/run-b.avi` | `f26706306ba9489ac7153491a67d76e3299caacf613b3172d5041ef1c96f3ca7` | 697,011,888 B | 2055 | 34.250 s | exit 0; 10 checks, 0 failed |

MJPEG 3840 × 2160, 60 fps, PCM audio. Logs: `capture/run-{a,b}-log.jsonl` (every input, phase, CPU
decision, attack, health change, check), `run-{a,b}.log` (Godot output), `run-{a,b}-driver.json`.
Both logs are event-for-event identical to the headless dry run `capture/dry/dryrun3` (ignoring the
`window_mode` events and the scratch path).

## The window was minimized during the take

The `window_mode` events show the capture window minimized at tick 71 of run A and tick 162 of run B
(restored at 1866 and minimized again at 1904 in run B). Godot does not draw a minimized window, so the
driver drew each of those frames itself with `RenderingServer.force_draw` (harness change after take 3,
BUILD-LOG). Godot's own summary line ("70 frames", "199 frames") counts only the frames Godot drew;
ffprobe counts 3256 and 2055. framemd5: the longest run of identical frames is 56 in run A (a held
moment of the game) and 7 in run B; the picture never freezes.

## What each run does

- **Run A** (easy, then settings): corrupt-file warning; Difficulty normal → hard (valid file written) →
  easy; Prop Room, orbit D/A, Esc; Start; F2; round 1 at easy with a pause at fight tick 300 held 150 ticks,
  Resume; Akaken wins 44–0; F2 off; rematch; Esc, Quit to Title; Difficulty easy → normal → hard; M;
  Quit (the game's own button).
- **Run B** (a fresh process, same folder): title shows music off and hard, no warning; Start; F2; round 1
  at hard; Aotake wins 50–0; F2 off; rematch; Esc, pause menu Quit.

The scripted P1 reads positions and states and presses keys; tuned on headless runs only (60 ticks between
attacks, blocks every second kick P2 starts). No game value was changed.
