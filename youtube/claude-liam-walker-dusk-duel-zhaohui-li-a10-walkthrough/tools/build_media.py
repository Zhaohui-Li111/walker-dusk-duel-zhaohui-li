#!/usr/bin/env python3
"""Cut media/Bxx.mp4 for the capture beats from capture/run-a.avi and capture/run-b.avi (A10 walkthrough).

Adapted from the A9 reel's tool (godot-waikthrough capture contract):
  - shot["segments"] = [{"start": s, "end": e, "speed": 1 | 0.25}, ...] in capture seconds; per-segment
    "capture_file" overrides shot["capture_file"].
    speed 1 is real speed: the 60 fps capture is written at 30 fps by dropping alternate frames.
    speed 0.25 is a LABELLED slow replay: each captured frame is held (setpts x 4, fps 30 duplicates
    frames); no frame is interpolated or invented.
    {"start": s, "hold": true[, "end_out": n]}: a LABELLED held frame (the frame at s, frozen).
  - the last segment has no "end": it runs until the beat's measured narration is filled
  - every clip carries a persistent label (what it is) and a top line (REAL SPEED / REPLAY / HELD FRAME,
    with "cropped N×" when seg["crop"] = [x, y, w, h] in 4K source pixels is set)
  - the 4K frame is inset at 0.8 (3072x1728) on the page so the labels sit in the bands
  - silent by default: the narration is the only audio. A beat with shot["game_audio"] (no narration) also
    writes audio/<beat>-game.wav: the capture's own recorded sound for exactly the same interval as its
    frames, with a 20 ms fade at each cut and nothing else; its length is the segment's, not a narration's.
"""
import json
import pathlib
import subprocess
import sys

REEL = pathlib.Path(__file__).resolve().parent.parent
MEDIA = REEL / "media"
TMP = REEL / "_qc" / "clips"
MP3 = REEL / "mp3"
FPS = 30
W, H = 3840, 2160
GAME_W, GAME_H = 3072, 1728
BAND = (H - GAME_H) // 2
PAGE = "0xFAF9F5"
FONT = "C\\:/Windows/Fonts/seguisb.ttf"
LABEL_SIZE = 56
LABEL_Y = BAND + GAME_H + 18
TOP_Y = BAND - 18 - LABEL_SIZE


def run(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(f"ffmpeg failed:\n{' '.join(map(str, cmd))}\n{r.stderr[-1500:]}")


def probe(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                          "-of", "default=nw=1:nk=1", str(path)], capture_output=True, text=True, check=True)
    return float(out.stdout.strip())


def esc(text):
    return text.replace("\\", "\\\\").replace(":", "\\:").replace("'", "’").replace("%", "\\%")


def cut_source(path):
    """Frames are cut from the AVI itself (input seeking checked on take 4). A remux in _qc/capture/run-x.mkv is
    used only if present (none in the final build; see BUILD-LOG on the take-3 misdiagnosis)."""
    mkv = REEL / "_qc" / "capture" / (path.stem + ".mkv")
    return mkv if path.suffix == ".avi" and mkv.exists() else path


def frames(sec):
    """Round a duration to whole output frames (30 fps) so concatenated parts do not drift."""
    return round(sec * FPS) / FPS


def main():
    MEDIA.mkdir(exist_ok=True)
    TMP.mkdir(parents=True, exist_ok=True)
    (REEL / "audio").mkdir(exist_ok=True)
    only = sys.argv[1:]
    sheet = json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8"))
    report = {}
    for b in sheet["beats"]:
        shot = b.get("shot", {})
        if shot.get("source") != "capture" or (only and b["beat_id"] not in only):
            continue
        bid = b["beat_id"]
        if shot.get("game_audio"):
            seg = shot["segments"][0]
            length = frames(seg["end"] - seg["start"])
        else:
            length = frames(probe(MP3 / f"beat-{bid}.mp3"))
        parts, used, log = [], 0.0, []
        for i, seg in enumerate(shot["segments"]):
            src = cut_source(REEL / seg.get("capture_file", shot["capture_file"]))
            total = probe(src)
            crop = seg.get("crop", shot.get("crop"))
            pre = f"crop={crop[2]}:{crop[3]}:{crop[0]}:{crop[1]}," if crop else ""
            last = i == len(shot["segments"]) - 1
            hold = seg.get("hold", False)
            speed = 1 if hold else seg["speed"]
            if last:
                out_len = frames(length - used)
                src_len = 1 / 60 if hold else out_len * speed
            elif hold:
                out_len, src_len = frames(seg["end_out"]), 1 / 60
            else:
                src_len = seg["end"] - seg["start"]
                out_len = frames(src_len / speed)
            if out_len <= 0:
                sys.exit(f"{bid}: segment {i} has no time left (narration {length:.3f}s, used {used:.3f}s)")
            if seg["start"] + src_len > total + 1e-3:
                sys.exit(f"{bid}: segment {i} {seg['start']}+{src_len:.2f}s runs past {src.name} ({total:.2f}s)")
            used += out_len
            if hold:
                top = f"HELD FRAME · capture t = {seg['start']:.2f} s"
            elif speed != 1:
                top = f"REPLAY 1/{round(1 / speed)} SPEED · each captured frame held, none added"
            else:
                top = "REAL SPEED"
            if crop:
                top += f" · cropped {3840 / crop[2]:.1f}×"
            label = seg.get("label", shot["label"])
            if hold:
                timing = f"loop=-1:size=1:start=0,setpts=N/{FPS}/TB,fps={FPS},"
            else:
                timing = f"setpts={1 / speed:.4f}*(PTS-STARTPTS),fps={FPS},"
            vf = (f"{pre}scale={GAME_W}:{GAME_H}:flags=lanczos,{timing}"
                  f"pad={W}:{H}:{(W - GAME_W) // 2}:{BAND}:color={PAGE},"
                  f"drawtext=fontfile='{FONT}':text='{esc(label)}':x=(w-text_w)/2:y={LABEL_Y}:"
                  f"fontsize={LABEL_SIZE}:fontcolor=0x3D3929,"
                  f"drawtext=fontfile='{FONT}':text='{esc(top)}':x=(w-text_w)/2:y={TOP_Y}:"
                  f"fontsize={LABEL_SIZE}:fontcolor={'0x3D3929' if speed == 1 and not hold else '0xA44A32'}")
            part = TMP / f"{bid}_{i}.mp4"
            # -t is an input option here (before -i): it limits the source read, not the slowed output
            inp = ["-ss", f"{seg['start']:.4f}"] + ([] if hold else ["-t", f"{min(src_len + 0.05, total - seg['start']):.4f}"]) + ["-i", str(src)]   # +3 source frames of slack; -frames:v sets the length
            run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", *inp, "-vf", vf, "-frames:v",
                 str(round(out_len * FPS)), "-an", "-c:v", "libx264", "-preset", "medium", "-crf", "16",
                 "-pix_fmt", "yuv420p", "-r", str(FPS), str(part)])
            parts.append(part)
            kind = "hold" if hold else f"{speed}x"
            log.append({"seg": i, "file": src.name, "start": round(seg["start"], 3), "src_len": round(src_len, 4),
                        "kind": kind, "out_len": out_len, "crop": crop})
            print(f"{bid} seg {i}: {src.name} {seg['start']:.3f}s +{src_len:.3f}s {kind} -> {out_len:.3f}s")
        lst = TMP / f"{bid}_list.txt"
        lst.write_text("".join(f"file '{p.as_posix()}'\n" for p in parts), encoding="utf-8")
        run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", str(lst),
             "-c", "copy", str(MEDIA / f"{bid}.mp4")])
        got = probe(MEDIA / f"{bid}.mp4")
        if shot.get("game_audio"):
            seg = shot["segments"][0]
            src = cut_source(REEL / seg.get("capture_file", shot["capture_file"]))
            wav = REEL / "audio" / f"{bid}-game.wav"
            run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-ss", f"{seg['start']:.4f}", "-i", str(src),
                 "-t", f"{length:.4f}", "-vn", "-af", f"volume=-10dB,afade=t=in:d=0.02,afade=t=out:st={length - 0.02:.4f}:d=0.02",   # -14.5 -> ~-24.5 LUFS, the narration's level; peak +0.5 -> -9.5 dBFS
                 "-c:a", "pcm_s16le", "-ar", "48000", "-ac", "2", str(wav)])
            print(f"{bid} game audio -> {wav.name} {probe(wav):.3f}s")
        report[bid] = {"media_s": round(got, 3), "target_s": length, "segments": log}
        print(f"{bid:<6}{got:.3f}s (target {length:.3f}s)")
    rp = REEL / "_qc" / "media_cuts.json"
    old = json.loads(rp.read_text(encoding="utf-8")) if rp.exists() else {}
    old.update(report)
    rp.write_text(json.dumps(old, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main()
