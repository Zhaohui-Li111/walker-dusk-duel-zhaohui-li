# BUILD-PROMPT — "Dusk Duel, Specified"

Paste-ready rebuild (Git Bash, Windows; no paid calls, no publish, no commits):

```bash
export PATH="/d/tmp/py3shim:$PATH" PYTHONUTF8=1 TEMP='D:\tmp\remotion' TMP='D:\tmp\remotion' TMPDIR=D:/tmp/remotion
R=/d/courses/7270/walker-dusk-duel-zhaohui-li/youtube/claude-liam-walker-dusk-duel-zhaohui-li-a10-gdd
T=/d/courses/7270/brutalist.art-main/brutalist.art-main
cd $R
python tools/build_figures.py            # figures from evidence copies
python tools/build_beatsheet.py          # beat_sheet.json + _qc/excerpts.json (GDD cut by line)
python tools/build_evidence.py           # gdd-evidence.json (hashes)
(cd $T && ./art godot-gdd --check "$(cygpath -m $R)" --gdd D:/courses/7270/walker-dusk-duel-zhaohui-li/GDD.md)
(cd $T && python runtime/scripts/generate_audio_kokoro.py "$(cygpath -m $R)")
python tools/pad_audio.py && python tools/build_beatsheet.py
python tools/build_media.py              # footage beats from capture/*.avi
bash tools/render_queue.sh B00 B01 ...   # ONE queue only; rebuild the sheet after it (renderer rewrites it)
python tools/contact_sheet.py; python tools/transcribe.py; python tools/build_shotlist.py
(cd $T && ./art final "$(cygpath -m $R)" --height 2160 --fps 30 --out "$(cygpath -m $R)/exports/landscape")
(cd $T && ./art godot-gdd --check "$(cygpath -m $R)" --gdd D:/courses/7270/walker-dusk-duel-zhaohui-li/GDD.md)
```

Constraints: GDD.md and the repository are read only; no new windowed captures; never touch the real save folder;
Zhaohui's words only from the repository.
