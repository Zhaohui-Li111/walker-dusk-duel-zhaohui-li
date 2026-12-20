# BUILD-LOG — "Dusk Duel, Finished" (godot-waikthrough, walker mode)

Every deviation, workaround and failure in building this reel. Built by Claude Code (Opus 5.5), as a
subagent of the main Claude Code session, for Zhaohui Li, 2026-12-17 to 2026-12-18. The toolkit, the earlier
reels, everything under `godot/`, `teach/`, `scripts/` and the repo's top-level docs were not edited;
nothing was committed, staged or pushed; no upload; no paid call.

Host: Windows 11 Home China 10.0.26300 · Python 3.12 (shim `D:\tmp\py3shim\python3`, `PYTHONUTF8=1`) ·
Godot 4.7.2 (GL Compatibility, Intel UHD Graphics) · ffmpeg · Kokoro `am_onyx` (local) · faster-whisper
`base.en` (local). Source shown: `godot/` at `f08a0bf` (clean; game code unchanged since `1187550`).

## 1. Capture route

- `tools/make_capture_copy.sh` copies `godot/` to `capture/game` with two harness changes only: the driver
  `capture_a10.gd` registered as an autoload (`CaptureDriver`), and the window override raised to
  3840 × 2160. `main.tscn` stays the main scene, so it is the tree's current scene and loads/saves
  `user://settings.json` as the real game does (checked: driver check A1 "main is the current scene and uses
  user://settings.json"). `godot/shaders/` copied byte for byte.
- Every Godot command ran with `APPDATA` pointed at `D:/tmp/a10-film1-appdata/<name>` (one fresh folder
  per take, seeded by `tools/seed_scratch.sh` with a 33-byte truncated `settings.json`).
- The P1 bot was tuned before any windowed take, on headless dry runs only (`capture/dry/`): 60 ticks
  between attacks, block every second kick P2 starts. Chosen so the same script wins at easy and loses at
  hard; it reads positions and states and presses keys only. No game value was changed.
- Headless dry runs of A then B were identical to each other (`capture/dry/dryrun1`, `dryrun2`).

## 2. Windowed takes (Zhaohui agreed that capture windows open on the screen)

| # | Take | Result |
|---|---|---|
| 1 | probe (300 frames, run A start) | complete; native 4K confirmed (crisp HUD glyphs at 3840 × 2160); ticks equal the dry run |
| 2 | take 1, run A | **failed, discarded** (`capture/take1-failed/`). At tick 1814 the game paused with no driver input (outside input to the window, cause unknown), then the process stopped advancing for 17 h 53 min (the PC most likely slept overnight); 1880 frames when the window was closed. |
| 3 | take 1, run B | **failed** after 8 frames: it found the settings run A never wrote (easy, music on), as its checks require. |
| 4 | take 2, run A | **interrupted, discarded** (`capture/take2-failed/`): the session that ran it ended; only 232 ticks in about 80 minutes, AVI header not finalized (ffprobe: no duration). Unusable. |
| 5 | take 3, run A | **frozen picture, discarded** (`capture/take3-frozen/`). The driver finished with exit 0 and 32 / 0 checks, and the log equals the dry run tick for tick, but the movie shows the title screen for all but its first ~170 frames: of 3256 frames, the last 3113 are byte-identical (framemd5). Godot's own summary said "146 frames … recorded", i.e. it drew only 146 frames and Movie Maker repeated the last one. Godot skips drawing while its window is minimized; the window was most likely minimized (or hidden) a minute or so into the take. Nothing in the frozen footage is used. |
| 6 | take 3, run B | **stopped by me, discarded**: the same freeze after 56 frames (679 identical frames when I stopped it at tick ~736). |
| 7 | minimize probe (`capture/probe2/`, 150 ticks) | the driver minimizes its own window at tick 30 and, while minimized, calls `RenderingServer.force_draw(false, 1/60)` each frame. Result: 120 forced draws, and the movie keeps changing after the minimize (the menu focus moves Start → Difficulty → … → Quit in frames 70 and 145, checked as stills). |
| 8–9 | take 4, run A and run B | see §3 |

Changes after the failures: the driver now abandons a take (exit 1) if the game is paused without its own
Esc; the PC is kept awake for the session; the capture window is opened with `--always-on-top`. After take 3: the driver logs every window-mode change (`window_mode` events) and draws the frame itself
while the window is minimized (harness only, `tools/capture_a10.gd` `_process`); every take's AVI is
checked with framemd5 for long identical runs before use.

**Deviation: windowed runs.** Take 4 brings the windowed Godot runs to nine (probe, take 1 A/B, take 2 A,
take 3 A/B, the 150-tick minimize probe, take 4 A/B), against the brief's "about five". Each extra run was
a retake of a failed or frozen one, or the short probe that tested the fix; none was used to change what the
game does.

## 3. Take 4 (used)

- Run A: exit 0, 32 checks / 0 failed, 25 min 25 s; `run-a.avi` 3256 frames (54.267 s). Run B: exit 0,
  10 checks / 0 failed, 13 min 33 s; `run-b.avi` 2055 frames (34.250 s). Hashes in CAPTURE.md.
- The window was minimized again (run A tick 71; run B ticks 162, and 1904 after a restore at 1866). The
  driver's forced draws kept the picture live: framemd5's longest identical run is 56 frames (A) and 7 (B).
  Godot's summary line ("70 frames", "199 frames") counts only the frames Godot drew itself.
- Both logs are event-for-event identical to the headless dry run `capture/dry/dryrun3`; the settings file
  after run A and after run B are byte-identical (92 bytes, SHA-256 `b0afa876…`).
- **Who minimized the window is not known.** It happened in takes 3 and 4 within the first few seconds.

## 4. Misdiagnosis corrected: "the AVI cannot be seeked"

During take 3 I concluded that ffmpeg input seeking on Godot's 1 GB AVI returned frame 0, and remuxed to MKV.
The real cause was the frozen picture (every frame after ~170 was the title). On take 4, input seeking on the
AVI works (stills at ticks 600–3100 all differ and match the log). The MKV route was dropped; the frozen MKV
was deleted (it was also not git-ignored). Media and held frames are cut from the AVIs.

## 5. Observations in the footage (game behaviour, not changed, not claimed as defects)

- **Focus outline.** In take 4 the start menu's focus outline is not drawn until the first key press, though
  the driver's check A2 / B1 confirms focus is on Start; in the probe and take 3 it was drawn from launch.
  Likely tied to the capture window not being the OS-focused window; cause not confirmed. B02's narration
  says so ("in this take, its outline only shows once a key is pressed").
- **Warning over the hat.** The orange settings warning on the title overlaps Aotake's hat ("de[hat]aults").
- **Debug text at the wall (A9 defect, README:460).** At the K.O. in run A, Akaken is at the right wall and
  Aotake's F2 text is cut off by the screen edge ("RETREAT 3 buf… LO"); visible in B12's replay. Narrated in
  the Verdict (B20).

## 6. Narration and beat changes after transcription and contact sheets

- Kokoro respellings (Jow-hway Lee, Ah-kah-ken, Ah-oh-tah-keh); faster-whisper still hears "Arotake",
  "Akakan", "Nick Bear Brown": accepted as recognizer errors, the audio was listened to in spot checks only
  by transcript, not by ear (pending for Zhaohui).
- Re-voiced after rewording: B05, B08, B13, B15, B18 (first session); B02 (focus outline), B07 ("white hurt
  flash" → "red hurt flash": `hurt_flash.gdshader` default `flash_color` is red and the capture shows red;
  "orange arc" → "pale arc": the kick arc is pale in the capture). Both B07 errors were mine, caught on the
  contact sheet.
- B07 first cut from the wrong event (`by="P1"` for "P2 kick blocked"), which ran the replay into the pause
  menu; fixed (`by="P2"`), and B07/B08 replays now end before the pause (12 ticks before Esc).
- B16's real-speed segment (21 s) was longer than its narration (16.8 s): now two real-speed pieces with one
  cut (Start and round call; the last 8 s of the round to AOTAKE WINS). Nothing is retimed; the cut is in the
  shot's `show` list. B18 now starts 20 ticks before the rematch press.
- `tools/build_media.py`: `-t` was an output option and truncated every slowed segment to its source length;
  moved before `-i`, with 3 source frames of slack (`-frames:v` sets the length).
- `tools/build_figures.py`: box is `[left, top, right, bottom]` (PIL), not `[x, y, w, h]`; first fig_levels
  showed the wrong region and was rebuilt.
- B11 label shortened (it ran off the frame).
- Crops (`tools/crops.json`) set from stills of take 4; the K.O. crop widened so "AKAKEN WINS" is whole; the
  end-title crop raised to include the focused Quit.
- B04's recorded-file line named `take1`'s scratch folder; corrected to `take4` and B04 re-rendered.
- Remotion renders, one queue at a time: B00, B01, B04, B14, B19, B20, B21, B22 (first queue, all exit 0),
  B17, B04 again.

## 7. Real save folder

`C:/Users/rockefeller/AppData/Roaming/Godot/app_userdata/walker-dusk-duel/settings.json`: before the build
92 bytes, SHA-256 `b0afa8764e2e57c040e3625707eae8fe81112e410b20c60fe0334069de6de3a0`, modified
2026-12-17 19:41:24.33; after take 4: identical (same bytes, same mtime). Final check in `_qc/REPORT.md`.

## 8. Final assembly

- `./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape`: blocked twice by GATE T §8.9
  (B14's command line ended "… before run B", read as a cut-off word); reworded to "… before the second run"
  and re-rendered. Not suppressed.
- The first master that exported had B11's game audio 10 dB above the narration (true peak +1.9 dBFS);
  B11's audio lowered 10 dB in `tools/build_media.py` and the master rebuilt. The verified master:
  SHA-256 `ccb3d3ec86e32ea8687d6fdd61a541473aa5299d5f34cb56b629c2912b7a2346`, 364.5 s.
- `remotion_scenes.py --only` skips a beat whose media exists; changed beats (B04, B14) were re-rendered
  with `--force`. One earlier "re-render" of B04 had been a silent skip; caught on the contact sheet.
- Walkthrough check PASS before assembly and after export.

## 9. Disk

Reel folder 4.3 GB (3.8 GB of it `capture/`: the take-4 AVIs 1.78 GB, the failed/frozen takes kept as
evidence). Scratch APPDATA 4.9 MB on D:. C: free went from 9.7 GB (coordinator's check) to 9.3 GB: tool
caches (Remotion/Chromium, Python), nothing written there by the build on purpose.
