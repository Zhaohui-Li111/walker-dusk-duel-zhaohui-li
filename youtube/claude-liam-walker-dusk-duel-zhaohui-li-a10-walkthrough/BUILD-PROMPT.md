# BUILD-PROMPT — rebuild this film end to end

Paste into Claude Code from the repo root `walker-dusk-duel-zhaohui-li/`. The Brutalist toolkit is at
`D:\courses\7270\brutalist.art-main\brutalist.art-main` (skill `godot-waikthrough`, walker mode).

**Host setup (Windows 11, Git Bash):** `export PYTHONUTF8=1`; the `python3` shim first on `PATH`
(`D:\tmp\py3shim`); Godot console build at
`~/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe`; `TEMP`/`TMP`/`TMPDIR` on
`D:\tmp\remotion` for every Remotion step (`tools/render_queue.sh` sets them). Keep the PC awake during takes.

```text
Rebuild youtube/claude-liam-walker-dusk-duel-zhaohui-li-a10-walkthrough, a godot-waikthrough walker film
("Dusk Duel, Finished"), from game source f08a0bf (godot/, clean). Do not edit godot/, teach/, scripts/,
the toolkit or earlier reels (never godot/shaders/). Every Godot command runs with APPDATA pointed at a
scratch folder under D:/tmp/a10-film1-appdata/, never the player's real save folder. No paid calls, no
publishing, no commit, no push.

1. Capture (isolated copy, scripted keyboard input; P2 is the game's own CpuFsm):
   - bash tools/make_capture_copy.sh; APPDATA=<scratch> "$GODOT" --headless --path capture/game --import
   - headless dry runs: bash tools/dry_run.sh dryrun1; bash tools/dry_run.sh dryrun2 (identical; all checks pass)
   - windowed takes: bash tools/take.sh take3   (run A then run B on one fresh scratch user://; writes
     capture/run-{a,b}.avi, run-{a,b}-log.jsonl, run-{a,b}-driver.json, settings-*.json). Both must exit 0.
     Time every beat from these logs, not from the dry run.
2. python tools/source_snapshot.py (build_id); python tools/build_figures.py (needs tools/figures.json);
   python tools/build_beatsheet.py
3. Audio: from the toolkit, python runtime/scripts/generate_audio_kokoro.py <reel>; python tools/pad_audio.py;
   python tools/build_beatsheet.py; python tools/transcribe.py and reword misheard lines.
4. Media: python tools/build_media.py (capture beats, incl. B11's game audio); bash tools/render_queue.sh <all
   Remotion beats> in ONE queue (two queues race on beat_sheet.json render stamps, A9 BUILD-LOG).
5. python tools/build_coverage.py; ./art godot-waikthrough --check <reel> (must PASS);
   python tools/build_shotlist.py; python tools/contact_sheet.py and look at every sheet.
6. ./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape; ./art godot-waikthrough --check
   again. Record the SHA-256.
```
