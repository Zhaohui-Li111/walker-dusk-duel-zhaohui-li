# BUILD-PROMPT — rebuild this film end to end

Paste into Claude Code from the repo root `walker-dusk-duel-zhaohui-li/`. The Brutalist toolkit is at
`D:\courses\7270\brutalist.art-main\brutalist.art-main` (skill `godot-waikthrough`, walker mode).

**Host setup (Windows 11, Git Bash):** `export PYTHONUTF8=1`; the `python3` shim first on `PATH`
(`D:\tmp\py3shim`); `GODOT=~/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe`;
`TEMP`/`TMP`/`TMPDIR` on `D:\tmp\remotion` for every Remotion step (`tools/render_queue.sh` sets them).

```text
Rebuild youtube/claude-liam-walker-dusk-duel-zhaohui-li-a9-gamedev, a godot-waikthrough walker film
("Dusk Duel, State by State"), from game source 195f8eb (godot/) and teach/ at faf7544 (teach/starter unchanged since 83776e3).
Do not edit godot/, teach/, scripts/ or the top-level docs (never godot/shaders/). No paid calls,
no publishing, no git push, no commit.

1. Capture (isolated copy, scripted input; P2 is the game's own CpuFsm):
   - bash tools/make_capture_copy.sh, then "$GODOT" --headless --path capture/game --import
   - dry run: "$GODOT" --headless --path capture/game --fixed-fps 60 --script res://capture_a9.gd > capture/dryrun1.log
   - "$GODOT" --path capture/game --write-movie <ABSOLUTE path>/capture/a9_play.avi --fixed-fps 60
     --disable-vsync --resolution 3840x2160 --script res://capture_a9.gd > capture/a9_play.log
     (the take used ends "capture done, frames 2906; P1 health 44, P2 health 0; low since tick 2077";
     its lines match the dry run up to tick 1549, where P1's block press registered late in the windowed
     run; the film times every beat from capture/a9_play.log, see BUILD-LOG)
2. Try runs: copy scripts/run-test.sh and teach/starter into D:\tmp\a9-film-try (byte-identical), import,
   then from that folder run GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_state_structure.gd 60
   three times: untouched; with capture/try/diff_attempt1.txt applied; with diff_fix.txt applied.
   Save each output as capture/try/run{1_starter,2_attempt1,3_fixed}.txt.
3. python tools/build_figures.py (fig_overlay needs tools/overlay.json and the capture), then
   python tools/build_beatsheet.py.
4. Audio: from the toolkit, python runtime/scripts/generate_audio_kokoro.py <reel>; python tools/pad_audio.py;
   python tools/build_beatsheet.py; read back with python tools/transcribe.py and reword misheard lines.
5. Media: python tools/build_media.py (capture beats); bash tools/render_queue.sh <Remotion beats>
   (two queues, started a minute apart). Never rebuild beat_sheet.json during a render or TTS run.
6. python tools/build_coverage.py; ./art godot-waikthrough --check <reel> (must PASS);
   python tools/build_shotlist.py; python tools/contact_sheet.py and look at every sheet.
7. ./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape. Record the SHA-256.
```
