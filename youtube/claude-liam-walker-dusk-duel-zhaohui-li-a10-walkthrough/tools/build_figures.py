#!/usr/bin/env python3
"""Lay out the A10 film's figure stills (adapted from the A9 reel's tool; no new art).

fig_levels: two HELD FRAMES of the real takes (run A at easy, run B at hard), cropped around Aotake and the
            debug text, unchanged except for cropping and enlargement; facts beside them come from the
            takes' logs (capture/run-*-log.jsonl) and Zhaohui's table (CHANGE-BRIEF.md Revisions 2-3).
fig_checks: what the headless checks proved, copied from TEST-REPORT.md (A10, "Every check").
Every number is copied from those files.
    python tools/build_figures.py
"""
import hashlib
import json
import pathlib
import subprocess

from PIL import Image, ImageDraw, ImageFont

REEL = pathlib.Path(__file__).resolve().parent.parent
REPO = REEL.parent.parent
OUT = REEL / "figures"
OUT.mkdir(exist_ok=True)
PAGE = (255, 253, 248)
CARD = (255, 255, 255)
RULE = (204, 198, 186)
INK = (61, 57, 41)
SOFT = (110, 100, 86)
ACCENT = (217, 119, 87)
WARN = (164, 74, 50)
GOOD = (60, 110, 70)
W, H = 3200, 1160
used = {}
CFG_P = REEL / "tools" / "figures.json"
CFG = json.loads(CFG_P.read_text(encoding="utf-8")) if CFG_P.exists() else None


def font(size, bold=False, mono=False):
    if mono:
        return ImageFont.truetype("C:/Windows/Fonts/consolab.ttf" if bold else "C:/Windows/Fonts/consola.ttf", size)
    return ImageFont.truetype("C:/Windows/Fonts/seguisb.ttf" if bold else "C:/Windows/Fonts/segoeui.ttf", size)


def cjk(s):
    return any("\u3000" <= ch <= "\u9fff" or "\uff00" <= ch <= "\uffef" for ch in s)


def note(rel):
    used[rel] = hashlib.sha256((REPO / rel).read_bytes()).hexdigest()


def text(d, s, x, y, w, size=50, color=INK, bold=False, mono=False, align="center"):
    f = ImageFont.truetype("C:/Windows/Fonts/msyhbd.ttc" if bold else "C:/Windows/Fonts/msyh.ttc", size) if cjk(s) \
        else font(size, bold, mono)
    tw = d.textlength(s, font=f)
    xx = x + (w - tw) / 2 if align == "center" else x
    d.text((xx, y), s, font=f, fill=color)
    return tw


def card(d, x, y, w, h, outline=RULE, fill=CARD, width=4):
    d.rounded_rectangle([x, y, x + w, y + h], radius=22, fill=fill, outline=outline, width=width)


def new():
    page = Image.new("RGB", (W, H), PAGE)
    return page, ImageDraw.Draw(page)


def save(page, name):
    page.save(OUT / name)
    print("wrote", name)


def still(avi, frame, box, height):
    """One captured frame (by index), cropped and enlarged; the pixels are not otherwise changed."""
    png = REEL / "_qc" / f"held_{pathlib.Path(avi).stem}_{frame}.png"
    src = REEL / avi
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", f"{frame / 60:.4f}", "-i", str(src),
                    "-frames:v", "1", str(png)], check=True)
    img = Image.open(png).convert("RGB").crop(tuple(box))
    s = height / img.height
    return img.resize((int(img.width * s), height), Image.LANCZOS)


def fig_levels():
    page, d = new()
    note("CHANGE-BRIEF.md")
    rows = [("easy", CFG["easy"]), ("hard", CFG["hard"])]
    for i, (lvl, c) in enumerate(rows):
        y = 40 + i * 555
        img = still(c["avi"], c["frame"], c["box"], 500)
        page.paste(img, (40, y))
        d.rectangle([36, y - 4, 44 + img.width, y + 504], outline=INK, width=4)
        x0 = 90 + img.width
        text(d, lvl.upper(), x0, y + 10, 900, 64, ACCENT, bold=True, align="left")
        for j, line in enumerate(c["facts"]):
            text(d, line, x0, y + 110 + j * 74, W - x0 - 40, 46, INK, align="left")
        text(d, f"HELD FRAME · {c['avi']} frame {c['frame']} · cropped from 3840 × 2160", x0, y + 440, W - x0 - 40, 32,
             SOFT, align="left")
    save(page, "fig_levels.png")


def fig_checks():
    page, d = new()
    note("TEST-REPORT.md")
    rows = [("test_menu.gd", "26 / 0", "focus on Start, arrows, Esc pause, Quit hidden on Web, accessible names"),
            ("test_settings_store.gd", "40 / 0", "round trip, missing, corrupt, newer, unwritable, restart, isolation"),
            ("test_ai_difficulty.gd", "25 / 0", "14 / 10 / 7-read periods, cooldowns, shares, same seed → same"),
            ("audit_pause_fsm.gd", "40 / 0", "8 pause cases: no read while paused, same states after"),
            ("test_prop_room.gd", "18 / 0", "keyboard entry, own 3D world, orbit, Esc back, fight not stepped"),
            ("test_ai_chatter.gd", "9 checks, 1 failed", "C3, P1 still: 3.1 flips / 600 ticks, limit 3 (A9 N32, accepted)")]
    for i, (a, b, c) in enumerate(rows):
        y = 30 + i * 182
        bad = "failed" in b
        card(d, 40, y, W - 80, 160, outline=WARN if bad else RULE)
        text(d, a, 80, y + 50, 820, 50, INK, mono=True, bold=True, align="left")
        text(d, b, 920, y + 48, 560, 52, WARN if bad else GOOD, bold=True, align="left")
        text(d, c, 1500, y + 52, 1660, 44, INK, align="left")
    save(page, "fig_checks.png")


if __name__ == "__main__":
    fig_checks()
    if CFG:
        fig_levels()
    (OUT / "figures-sources.json").write_text(json.dumps(used, indent=1), encoding="utf-8")
