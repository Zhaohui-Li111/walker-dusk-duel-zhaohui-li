#!/usr/bin/env python3
"""Lay out the A9 film's figure stills (no new art; adapted from the A7 reel's tool).

Drawn pictures (the Explain segment's "one simple drawn picture per beat"; the show-tell skill is
not in this toolkit checkout, see BUILD-LOG) are boxes, arrows and text written here. Every number,
rule, quote and name is copied from CHANGE-BRIEF.md, TEST-REPORT.md, teach/*.md, SOURCES.md, the
logs, the source files, or the two outside sources in SOURCES.md (Nystrom, Orkin; quoted verbatim).
The held frame (fig_overlay) is one frame of capture/a9_play.avi, unchanged except for cropping
and enlargement; callouts are drawn beside it, never on the game pixels.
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


def font(size, bold=False, mono=False):
    if mono:
        return ImageFont.truetype("C:/Windows/Fonts/consolab.ttf" if bold else "C:/Windows/Fonts/consola.ttf", size)
    return ImageFont.truetype("C:/Windows/Fonts/seguisb.ttf" if bold else "C:/Windows/Fonts/segoeui.ttf", size)


def cjk(s):
    return any("\u3000" <= ch <= "\u9fff" or "\uff00" <= ch <= "\uffef" for ch in s)


def note(rel):
    p = REPO / rel
    used[rel] = hashlib.sha256(p.read_bytes()).hexdigest()


def text(d, s, x, y, w, size=50, color=INK, bold=False, mono=False, align="center"):
    if cjk(s):
        f = ImageFont.truetype("C:/Windows/Fonts/msyhbd.ttc" if bold else "C:/Windows/Fonts/msyh.ttc", size)
    else:
        f = font(size, bold, mono)
    tw = d.textlength(s, font=f)
    xx = x + (w - tw) / 2 if align == "center" else x
    d.text((xx, y), s, font=f, fill=color)
    return tw


def card(d, x, y, w, h, outline=RULE, fill=CARD, width=4):
    d.rounded_rectangle([x, y, x + w, y + h], radius=22, fill=fill, outline=outline, width=width)


def arrow(d, a, b, color=INK, width=6, head=26):
    import math
    d.line([a, b], fill=color, width=width)
    ang = math.atan2(b[1] - a[1], b[0] - a[0])
    p1 = (b[0] - head * math.cos(ang - 0.4), b[1] - head * math.sin(ang - 0.4))
    p2 = (b[0] - head * math.cos(ang + 0.4), b[1] - head * math.sin(ang + 0.4))
    d.polygon([b, p1, p2], fill=color)


def new():
    page = Image.new("RGB", (W, H), PAGE)
    return page, ImageDraw.Draw(page)


def save(page, name):
    page.save(OUT / name)
    print("wrote", name)


# ------------------------------------------------------------------------------ Explain

def fig_fsm():
    """What an FSM is: five states, one current, transitions; Nystrom's four properties."""
    page, d = new()
    note("godot/fighter/cpu_fsm.gd")
    note("teach/TUTORIAL.md")
    boxes = {"IDLE": (120, 470), "APPROACH": (620, 470), "BLOCK": (1240, 130), "KICK": (1240, 810),
             "RETREAT": (1240, 470)}
    bw, bh = 420, 150
    centers = {}
    for name, (x, y) in boxes.items():
        cur = name == "APPROACH"
        card(d, x, y, bw, bh, outline=ACCENT if cur else INK, fill=(250, 232, 220) if cur else CARD, width=8 if cur else 4)
        text(d, name, x, y + 40, bw, 62, ACCENT if cur else INK, bold=True, mono=True)
        centers[name] = (x + bw // 2, y + bh // 2)
    text(d, "current state", 620, 640, bw, 44, ACCENT, bold=True)
    arrow(d, (540, 545), (615, 545))
    text(d, "decision at read 10", 280, 400, 500, 36, SOFT)
    # APPROACH -> BLOCK / KICK / RETREAT
    arrow(d, (1040, 500), (1235, 260))
    arrow(d, (1040, 590), (1235, 830))
    arrow(d, (1040, 545), (1235, 545))
    text(d, "opponent attacks", 640, 300, 420, 40, SOFT)
    text(d, "kick ready", 700, 760, 420, 40, SOFT)
    # RETREAT -> APPROACH (back), BLOCK held 20
    arrow(d, (1235, 590), (1045, 590), color=SOFT, width=4)
    text(d, "one state at a time · re-decided every 10 ticks", 120, 1040, 1560, 44, INK, bold=True, align="left")
    text(d, "simplified: the full priority is cpu_fsm.gd:17-27", 120, 1100, 1560, 36, SOFT, align="left")
    # right: the definition, quoted
    x0 = 1760
    card(d, x0, 40, 1400, 1080)
    text(d, "A finite state machine", x0, 70, 1400, 56, ACCENT, bold=True)
    qs = ["“You have a fixed set of states",
          "  that the machine can be in.”",
          "“The machine can only be in one",
          "  state at a time.”",
          "“A sequence of inputs or events is",
          "  sent to the machine.”",
          "“Each state has a set of transitions,",
          "  each associated with an input and",
          "  pointing to a state.”"]
    for i, q in enumerate(qs):
        text(d, q, x0 + 60, 190 + i * 78, 1300, 48, INK, align="left")
    text(d, "Robert Nystrom, Game Programming Patterns,", x0 + 60, 930, 1300, 38, SOFT, align="left")
    text(d, "chapter “State” (gameprogrammingpatterns.com/state.html)", x0 + 60, 980, 1300, 38, SOFT, align="left")
    save(page, "fig_fsm.png")


def fig_why():
    """Why games use it: Zhaohui's four problems with one if/elif chain; two cited sources."""
    page, d = new()
    note("CHANGE-BRIEF.md")
    card(d, 40, 30, 1520, 1100)
    text(d, "One if/elif chain, as the game grows", 40, 60, 1520, 52, ACCENT, bold=True)
    probs = ["conditions for different actions conflict",
             "hard to tell which behaviour mode it is in",
             "a new behaviour means editing old branches",
             "hard to test one behaviour, or a switch, alone"]
    for i, s in enumerate(probs):
        y = 190 + i * 170
        card(d, 90, y, 1420, 140)
        text(d, s, 130, y + 42, 1360, 48, INK, align="left")
    text(d, "Zhaohui, CHANGE-BRIEF.md “The technique”", 90, 900, 1420, 40, SOFT, align="left")
    text(d, "CpuController: no variable names its behaviour", 90, 980, 1420, 44, INK, bold=True, align="left")
    text(d, "(cpu_controller.gd:41-59)", 90, 1045, 1420, 40, SOFT, align="left")
    card(d, 1620, 30, 1540, 1100)
    text(d, "A cited example: F.E.A.R.", 1620, 60, 1540, 52, ACCENT, bold=True)
    qs = ["“Nearly every game that exhibits any A.I.",
          "at all uses some form of an FSM to control",
          "character behavior …”",
          "“The FSM for characters in F.E.A.R. has",
          "only three states …”",
          "“… Goto, Animate, and UseSmartObject.”"]
    for i, q in enumerate(qs):
        text(d, q, 1680, 190 + i * 84 + (40 if i >= 3 else 0) + (40 if i >= 5 else 0), 1440, 48, INK, align="left")
    text(d, "planning (A*) does the rest: the FSM stays tiny", 1680, 830, 1440, 44, INK, bold=True, align="left")
    text(d, "Jeff Orkin, “Three States and a Plan: The A.I. of F.E.A.R.”,", 1680, 930, 1440, 38, SOFT, align="left")
    text(d, "Monolith Productions · Game Developers Conference 2006 (paper)", 1680, 980, 1440, 38, SOFT, align="left")
    text(d, "Our project's FSM: Zhaohui's own reading of a fighting game", 1680, 1050, 1440, 38, SOFT, align="left")
    save(page, "fig_why.png")


def fig_learner():
    """The learner and the five objectives (Zhaohui's words), mapped to exercises (answer 11)."""
    page, d = new()
    card(d, 40, 30, 1000, 1100)
    text(d, "The learner", 40, 60, 1000, 54, ACCENT, bold=True)
    rows = ["A Godot learner with beginner", "game-development experience.", "",
            "Knows: GDScript basics, nodes and", "scenes, simple character control.", "",
            "Not yet: FSM design, transition", "conditions, one state at a time,", "repeatable AI, deciding vs acting."]
    for i, s in enumerate(rows):
        text(d, s, 90, 170 + i * 82, 920, 46, INK, align="left")
    text(d, "CHANGE-BRIEF.md “The learner” — Zhaohui", 90, 1050, 920, 36, SOFT, align="left")
    x0 = 1080
    card(d, x0, 30, 2080, 1100)
    text(d, "Learning objectives — Zhaohui", x0, 60, 2080, 54, ACCENT, bold=True)
    objs = [("1", "understand FSMs: states, events, transition conditions", "Ex 1"),
            ("2", "refactor if/elif logic into a clearly structured FSM", "Ex 1"),
            ("3", "design transition rules: distance, attacks, own state", "Ex 2"),
            ("4", "implement repeatable AI decisions in GDScript", "Ex 3"),
            ("5", "verify transitions, behaviour, determinism by tests", "Ex 3")]
    for i, (n, s, ex) in enumerate(objs):
        y = 170 + i * 170
        card(d, x0 + 40, y, 2000, 140)
        text(d, n, x0 + 70, y + 36, 80, 58, ACCENT, bold=True, align="left")
        text(d, s, x0 + 150, y + 42, 1560, 46, INK, align="left")
        card(d, x0 + 1780, y + 25, 230, 90, outline=ACCENT, fill=(250, 232, 220))
        text(d, ex, x0 + 1780, y + 40, 230, 48, ACCENT, bold=True)
    text(d, "objectives abridged on screen; full text in teach/TUTORIAL.md and the brief · map: Revision 2, answer 11",
         x0 + 40, 1050, 2000, 34, SOFT, align="left")
    save(page, "fig_learner.png")


# ------------------------------------------------------------------------------ Show

def fig_overlay():
    """A held frame of the capture, cropped around the fighters, with callouts beside it."""
    src = REEL / "capture" / "a9_play.avi"
    still = REEL / "_qc" / "overlay_frame.png"
    t = OVERLAY_T
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", f"{t:.3f}", "-i", str(src), "-frames:v", "1",
                    str(still)], check=True)
    img = Image.open(still).convert("RGB")
    crop = img.crop(OVERLAY_BOX)
    scale = 1060 / crop.height
    crop = crop.resize((int(crop.width * scale), 1060), Image.LANCZOS)
    page, d = new()
    page.paste(crop, (40, 50))
    d.rectangle([36, 46, 44 + crop.width, 54 + crop.height], outline=INK, width=4)
    x0 = 80 + crop.width
    items = [("Line 1", "state + the rule that chose it"),
             ("Line 2", "ticks to the next decision · kick cooldown"),
             ("LOW HP", "appears below 25 HP"),
             ("Ground marks", "30 · 90 · 150 px from P2, both sides"),
             ("Line to P1", "thin floor line, coloured by band"),
             ("Toggle", "F2 (Fn+F2 on many laptops); off at start")]
    for i, (k, v) in enumerate(items):
        y = 70 + i * 140
        if k:
            text(d, k, x0, y, 3100 - x0, 48, ACCENT, bold=True, align="left")
        text(d, v, x0, y + (60 if k else -80), 3150 - x0, 44, INK, align="left")
    text(d, f"HELD FRAME · capture t = {t:.2f} s · cropped from 3840 × 2160", x0, 1060, 3150 - x0, 34, SOFT,
         align="left")
    used["capture/a9_play.avi (reel)"] = "see coverage.json"
    save(page, "fig_overlay.png")


def fig_tests():
    """What the headless checks proved (TEST-REPORT A9, Revision 8 and the fresh-clone run)."""
    page, d = new()
    note("TEST-REPORT.md")
    rows = [("test_ai_fsm.gd", "32 / 0", "every rule, real loop, 15 rounds; same seed → same decisions"),
            ("test_ai_debug.gd", "10 / 0", "the view shows the FSM's state on all 600 ticks; F2 toggles"),
            ("test_pins_a9.gd", "19 / 0", "the game's CPU pinned; re-pinned in its own commit"),
            ("test_ai_chatter.gd", "9 checks, 1 failed", "C3: 3.1 flips / 600 ticks, limit 3 (P1 still) — N32"),
            ("cost_ai.gd", "21 / 0", "5.5–6.5 µs per agent, 2 agents; budget 500 µs"),
            ("13 earlier suites", "counts unchanged", "baseline b728396 = after; old CpuController kept")]
    for i, (a, b, c) in enumerate(rows):
        y = 30 + i * 182
        bad = "failed" in b
        card(d, 40, y, W - 80, 160, outline=WARN if bad else RULE)
        text(d, a, 80, y + 50, 760, 50, INK, mono=True, bold=True, align="left")
        text(d, b, 860, y + 48, 640, 52, WARN if bad else GOOD, bold=True, align="left")
        text(d, c, 1520, y + 52, 1640, 46, INK, align="left")
    save(page, "fig_tests.png")


# ------------------------------------------------------------------------------ Try and close

def fig_exercise1():
    """What exercise 1 gives and asks (TUTORIAL section 2, starter cpu_fsm.gd regions 1a / 1b)."""
    page, d = new()
    note("teach/starter/ai/cpu_fsm.gd")
    card(d, 40, 30, 1500, 1100)
    text(d, "The starter gives", 40, 60, 1500, 54, ACCENT, bold=True)
    gives = ["the State enum and the constants", "the fighter, its Intent, the scenes",
             "the rules (Ex 2) and actions (Ex 3) as stubs", "the check: tests/ex1_state_structure.gd"]
    for i, s in enumerate(gives):
        text(d, "· " + s, 90, 180 + i * 100, 1420, 48, INK, align="left")
    text(d, "var state: int = -1", 90, 640, 1420, 56, WARN, mono=True, bold=True, align="left")
    text(d, "func read(f): return Intent.new()", 90, 730, 1420, 50, WARN, mono=True, bold=True, align="left")
    text(d, "teach/starter/ai/cpu_fsm.gd:52, :75-76", 90, 830, 1420, 38, SOFT, align="left")
    card(d, 1580, 30, 1580, 1100)
    text(d, "The learner writes", 1580, 60, 1580, 54, ACCENT, bold=True)
    writes = [("1a", "the starting state"), ("1b", "read(), the update function:"),
              ("", "count the call; cool down"), ("", "illegal state → IDLE, error"),
              ("", "decide first, then count down"), ("", "return the state's action")]
    for i, (k, s) in enumerate(writes):
        if k:
            text(d, k, 1640, 180 + i * 110, 120, 52, ACCENT, bold=True, mono=True, align="left")
        text(d, s, 1780, 180 + i * 110, 1340, 48, INK, align="left")
    text(d, "objectives 1–2 · 9 checks · TUTORIAL.md section 2 (E1, E11, E12)", 1640, 1000, 1480, 38, SOFT,
         align="left")
    save(page, "fig_exercise1.png")


def fig_challenge():
    """The challenge from TUTORIAL.md section 6 (Zhaohui's text, abridged)."""
    page, d = new()
    card(d, 40, 30, W - 80, 1100)
    text(d, "Challenge: add a CROUCH state", 40, 60, W - 80, 62, ACCENT, bold=True)
    steps = ["1  Add the new state to the State enum.",
             "2  Design a clear entry condition for it.",
             "3  Put it at a sensible place in the rule priority.",
             "4  Implement entering the state and its action (Intent has a crouch field).",
             "5  Write an automated test: the AI enters it under given conditions."]
    for i, s in enumerate(steps):
        text(d, s, 140, 200 + i * 120, 2900, 52, INK, align="left")
    text(d, "Too high a priority: does it change behaviour too often? Too low: does it never run?", 140, 850,
         2900, 48, INK, bold=True, align="left")
    text(d, "teach/TUTORIAL.md section 6 — Zhaohui (E7: the challenge may change code outside the regions)", 140,
         980, 2900, 38, SOFT, align="left")
    save(page, "fig_challenge.png")


def fig_proves():
    """What the checks prove, what they don't; the tryout as recorded."""
    page, d = new()
    note("teach/TRYOUT-RECORD.md")
    card(d, 40, 30, 1020, 1100, outline=GOOD)
    text(d, "The checks prove", 40, 60, 1020, 52, GOOD, bold=True)
    for i, s in enumerate(["the rules, in the real loop", "one decision per 10 ticks", "same seed → same fight",
                           "the view shows the FSM", "cost far under budget", "starter fails, solution passes"]):
        text(d, "· " + s, 80, 170 + i * 96, 960, 46, INK, align="left")
    card(d, 1090, 30, 1020, 1100, outline=WARN)
    text(d, "They don't prove", 1090, 60, 1020, 52, WARN, bold=True)
    for i, s in enumerate(["that it feels fair or natural", "small shifts in a chance", "(margins ± 0.12 or more)",
                           "that a learner understood", "chatter: fails Zhaohui's limit", "(3.1 vs 3; accepted, N32)"]):
        text(d, ("· " if not s.startswith("(") else "  ") + s, 1130, 170 + i * 96, 960, 46, INK, align="left")
    card(d, 2140, 30, 1020, 1100)
    text(d, "The tryout", 2140, 60, 1020, 52, ACCENT, bold=True)
    rows = ["one CSYE 7270 classmate,", "2026-12-12, exercises 1–3,", "about 30 minutes;",
            "reported by Zhaohui, in summary", "", "stuck: IDLE as the start state;", "the ticks_to_decision order",
            "", "change: tutorial E11, E12"]
    for i, s in enumerate(rows):
        text(d, s, 2180, 170 + i * 86, 960, 44, INK, bold=s.startswith("change"), align="left")
    text(d, "teach/TRYOUT-RECORD.md", 2180, 1000, 960, 36, SOFT, align="left")
    save(page, "fig_proves.png")


OVERLAY_T = 0.0
OVERLAY_BOX = (0, 0, 1, 1)

if __name__ == "__main__":
    import sys
    cfg = json.loads((REEL / "tools" / "overlay.json").read_text()) if (REEL / "tools" / "overlay.json").exists() else None
    for fn in (fig_fsm, fig_why, fig_learner, fig_tests, fig_exercise1, fig_challenge, fig_proves):
        fn()
    if cfg and (REEL / "capture" / "a9_play.avi").exists():
        OVERLAY_T = cfg["t"]
        OVERLAY_BOX = tuple(cfg["box"])
        fig_overlay()
    (OUT / "figures.json").write_text(json.dumps(used, indent=1), encoding="utf-8")
