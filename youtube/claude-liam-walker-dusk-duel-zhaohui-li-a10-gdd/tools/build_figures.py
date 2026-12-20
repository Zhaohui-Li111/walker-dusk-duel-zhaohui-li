#!/usr/bin/env python3
"""Lay out the GDD film's figures ("Dusk Duel, Specified"). Adapted from film 1's tools/build_figures.py.

Every number and quoted phrase is copied from a repository file at f08a0bf (copied into evidence/repo/ and
evidence/logs/); the source of each figure is listed in figures/figures-sources.json. Diagrams encode the
document's relations; dashed boxes are PROPOSED (not built), solid boxes are built. No game art is drawn here.
    python tools/build_figures.py
Two sizes: BOARD (2640 x 1000) fills GodotDesignBoard's image slot (976 x 370 at 1080p); FIG (3200 x 1120)
fills GodotDesignFigure's image area.
"""
import hashlib
import json
import pathlib

from PIL import Image, ImageDraw, ImageFont

REEL = pathlib.Path(__file__).resolve().parent.parent
EVD = REEL / "evidence"
OUT = REEL / "figures"
OUT.mkdir(exist_ok=True)
PAGE = (255, 253, 248)
CARD = (255, 255, 255)
RULE = (204, 198, 186)
INK = (61, 57, 41)
SOFT = (100, 92, 80)
ACCENT = (217, 119, 87)
WARN = (164, 74, 50)
GOOD = (52, 102, 62)
# Gate V fix (2026-12-19): fills lightened so they stay within 28 of the page plate and are not counted
# as ink; the old values (242, 229, 216) and (225, 221, 211) pulled whole-frame contrast below 0.30.
PALE = (249, 238, 228)
GREY = (236, 233, 226)
used = {}


def font(size, bold=False, mono=False, s=""):
    if any("\u3000" <= ch <= "\u9fff" or "\uff00" <= ch <= "\uffef" for ch in s):
        return ImageFont.truetype("C:/Windows/Fonts/msyhbd.ttc" if bold else "C:/Windows/Fonts/msyh.ttc", size)
    if mono:
        return ImageFont.truetype("C:/Windows/Fonts/consolab.ttf" if bold else "C:/Windows/Fonts/consola.ttf", size)
    return ImageFont.truetype("C:/Windows/Fonts/seguisb.ttf" if bold else "C:/Windows/Fonts/segoeui.ttf", size)


def src(rel):
    used.setdefault(CUR, {})[rel] = hashlib.sha256((EVD / rel).read_bytes()).hexdigest()


def text(d, s, x, y, size=50, color=INK, bold=False, mono=False, w=None, align="left"):
    f = font(size, bold, mono, s)
    tw = d.textlength(s, font=f)
    if w is not None and align == "center":
        x = x + (w - tw) / 2
    d.text((x, y), s, font=f, fill=color)
    return tw


def wrap(d, s, size, width, bold=False):
    """Greedy wrap by words (by characters for CJK)."""
    f = font(size, bold, False, s)
    cjk = any("\u3000" <= ch <= "\u9fff" for ch in s)
    tokens = list(s) if cjk else s.split(" ")
    lines, cur = [], ""
    for tok in tokens:
        trial = cur + tok if cjk else (cur + " " + tok if cur else tok)
        if d.textlength(trial, font=f) <= width:
            cur = trial
        else:
            lines.append(cur)
            cur = tok
    if cur:
        lines.append(cur)
    return lines


def box(d, x, y, w, h, outline=RULE, fill=CARD, width=4, dashed=False, r=20):
    if not dashed:
        d.rounded_rectangle([x, y, x + w, y + h], radius=r, fill=fill, outline=outline, width=width)
        return
    d.rounded_rectangle([x, y, x + w, y + h], radius=r, fill=fill)
    step = 28
    for xx in range(int(x), int(x + w), step * 2):
        d.line([xx, y, min(xx + step, x + w), y], fill=outline, width=width)
        d.line([xx, y + h, min(xx + step, x + w), y + h], fill=outline, width=width)
    for yy in range(int(y), int(y + h), step * 2):
        d.line([x, yy, x, min(yy + step, y + h)], fill=outline, width=width)
        d.line([x + w, yy, x + w, min(yy + step, y + h)], fill=outline, width=width)


def new(w, h):
    page = Image.new("RGB", (w, h), PAGE)
    return page, ImageDraw.Draw(page)


def save(page, name):
    page.save(OUT / name)
    print("wrote", name, page.size)


BW, BH = 2640, 1000
FW, FH = 3200, 1120


def fig_kick():
    """GDD.md:144 (version 1) against GDD.md:439 (A.4, the build, from the A7 brief)."""
    page, d = new(BW, BH)
    src("repo/GDD.md")
    rows = [("Version 1, §7.2", (7, 5, 16)), ("Build, A.4", (8, 5, 15))]
    x0, cell, gap = 520, 56, 4
    cols = {0: GREY, 1: ACCENT, 2: PALE}
    names = ("startup", "active", "recovery")
    for r, (label, parts) in enumerate(rows):
        y = 150 + r * 360
        text(d, label, 40, y + 30, 70, INK, bold=True)
        i = 0
        for k, n in enumerate(parts):
            for _ in range(n):
                d.rectangle([x0 + i * cell, y, x0 + i * cell + cell - gap, y + 150], fill=cols[k],
                            outline=INK if k == 1 else RULE, width=3)
                i += 1
        i = 0
        for k, n in enumerate(parts):
            mid = x0 + (i + n / 2) * cell
            lab = f"{n}"
            text(d, lab, mid - 30, y + 160, 72, WARN if k == 1 else INK, bold=True, w=60, align="center")
            i += n
        text(d, f"= {sum(parts)} frames", x0 + 28 * cell + 20, y + 45, 64, INK, bold=True)
    # frame indices of the build row (frames 0-7, 8-12, 13-27)
    y = 150 + 360 + 250
    for f in (0, 8, 13, 27):
        text(d, str(f), x0 + f * cell + 4, y, 56, SOFT)
    text(d, "frame index (build)", 40, y, 56, SOFT)
    lx = 560
    for k in range(3):
        d.rectangle([lx, 40, lx + 60, 100], fill=cols[k], outline=INK if k == 1 else RULE, width=3)
        lx += 80 + text(d, names[k], lx + 75, 34, 64, INK) + 80
    save(page, "fig_kick.png")


def fig_ladder():
    """GDD.md §7.4 (stage table, lines 182-188): only stage 1 is built."""
    page, d = new(BW, BH)
    src("repo/GDD.md")
    stages = [("0", "Training yard", "makiwara post"), ("1", "Temple courtyard", "Aotake"),
              ("2", "Lantern bridge", "Aotake, rematch"), ("3", "Bell tower", "Kuromori"),
              ("4", "Drum hall", "Shirokaze")]
    w, gap, y = 470, 37, 150
    for i, (n, name, opp) in enumerate(stages):
        x = 40 + i * (w + gap)
        built = n == "1"
        box(d, x, y, w, 560, outline=INK if built else SOFT, fill=PALE if built else CARD, width=7 if built else 5,
            dashed=not built)
        text(d, n, x + 30, y + 20, 110, ACCENT if built else SOFT, bold=True)
        for j, line in enumerate(wrap(d, name, 62, w - 60, bold=True)):
            text(d, line, x + 30, y + 170 + j * 78, 62, INK, bold=True)
        for j, line in enumerate(wrap(d, opp, 56, w - 60)):
            text(d, line, x + 30, y + 350 + j * 70, 56, INK)
        text(d, "BUILT · one round" if built else "PROPOSED", x + 30, y + 470, 52, GOOD if built else WARN, bold=True)
    text(d, "Solid: in the game  ·  Dashed: proposed, not built (GDD §7.4)", 40, 40, 64, INK, bold=True)
    text(d, "Also proposed: Ki meter and specials, story cards, versus, best of 3", 40, 790, 62, SOFT)
    text(d, "(X-01 to X-06, S-07: 7 features)", 40, 880, 62, SOFT)
    save(page, "fig_ladder.png")


def fig_fsm():
    """cpu_fsm.gd: RETREAT_LINE 30, APPROACH_LINE 90, FAR 150; transition rules (lines 17-29); BLOCK held 20."""
    page, d = new(BW, BH)
    src("repo/cpu_fsm.gd")
    x0, x1 = 80, 2560
    px = lambda v: x0 + (x1 - x0) * v / 200.0
    y = 620
    d.line([x0, y, x1, y], fill=INK, width=6)
    regions = [(0, 30, "near", "RETREAT", "or KICK by chance"), (30, 90, "buffer", "keep moving", "or KICK by chance"),
               (90, 150, "middle", "APPROACH", "KICK if P1 blocks"), (150, 200, "far", "APPROACH", "")]
    for a, b, name, st, alt in regions:
        xa, xb = px(a), px(b)
        fill = PALE if name == "buffer" else CARD
        box(d, xa + 6, 300, xb - xa - 12, 290, outline=RULE, fill=fill, width=4, r=14)
        text(d, name, xa + 20, 312, 54, SOFT, bold=True)
        text(d, st, xa + 20, 392, 60, INK, bold=True)
        if alt:
            for j, line in enumerate(wrap(d, alt, 50, xb - xa - 50)):
                text(d, line, xa + 20, 472 + j * 58, 50, INK)
    for v in (30, 90, 150):
        d.line([px(v), 280, px(v), y + 30], fill=WARN if v in (30, 90) else INK, width=8 if v in (30, 90) else 4)
        text(d, f"{v} px", px(v) - 70, y + 45, 64, WARN if v in (30, 90) else INK, bold=True)
    text(d, "0", x0 - 10, y + 45, 60, SOFT)
    text(d, "distance between the fighters →", 1300, y + 140, 58, SOFT)
    box(d, 40, 40, x1 - 40 - 20, 200, outline=INK, fill=CARD, width=4, r=14)
    text(d, "First, every decision: P1 attacking within 150 px → BLOCK by chance, held 20 ticks", 80, 62, 58, INK, bold=True)
    text(d, "IDLE at round start, for one decision period", 80, 150, 56, INK)
    save(page, "fig_fsm.png")


def fig_levels():
    """cpu_fsm.gd LEVELS (lines 59-62) = CHANGE-BRIEF Revision 2 (A5) and Revision 3 (low health)."""
    page, d = new(BW, BH)
    src("repo/cpu_fsm.gd")
    src("repo/CHANGE-BRIEF.md")
    head = ["", "easy", "normal (default)", "hard"]
    rows = [("block chance", "25 %", "45 %", "65 %"), ("kick chance", "35 %", "55 %", "75 %"),
            ("kick cooldown", "18", "12", "8"), ("decision every", "14", "10", "7"),
            ("low HP: block", "45 %", "65 %", "85 %"), ("low HP: kick", "15 %", "35 %", "55 %")]
    cw = [760, 560, 760, 560]
    xs = [40]
    for c in cw[:-1]:
        xs.append(xs[-1] + c)
    rh = 128
    d.rectangle([xs[2], 20, xs[2] + cw[2], 20 + rh * 7], fill=PALE)
    for c, h in enumerate(head):
        text(d, h, xs[c] + 20, 40, 62, ACCENT if c == 2 else INK, bold=True)
    for r, row in enumerate(rows):
        y = 20 + rh * (r + 1)
        d.line([40, y, BW - 40, y], fill=RULE, width=3)
        for c, v in enumerate(row):
            text(d, v, xs[c] + 20, y + 26, 64, INK, bold=(c == 0))
    d.line([40, 20 + rh * 5, BW - 40, 20 + rh * 5], fill=INK, width=5)
    text(d, "ticks at 60 Hz · low HP = below 25 % health: block + 0.2, kick − 0.2", 40, 20 + rh * 7 + 14, 54, SOFT)
    save(page, "fig_levels.png")


def table(d, x, y, widths, rows, size=46, rh=112, head_color=INK, colors=None, bold_cols=(0,)):
    xs = [x]
    for w in widths[:-1]:
        xs.append(xs[-1] + w)
    for r, row in enumerate(rows):
        yy = y + r * rh
        if r == 0:
            d.rectangle([x, yy, x + sum(widths), yy + rh], fill=GREY)
        else:
            d.line([x, yy, x + sum(widths), yy], fill=RULE, width=3)
        for c, v in enumerate(row):
            col = head_color if r == 0 else (colors(r, c, v) if colors else INK)
            lines = wrap(d, v, size, widths[c] - 40, bold=(r == 0 or c in bold_cols))
            top = yy + (rh - len(lines) * (size + 10)) / 2
            for j, line in enumerate(lines):
                text(d, line, xs[c] + 20, top + j * (size + 10), size, col, bold=(r == 0 or c in bold_cols))
    d.line([x, y + len(rows) * rh, x + sum(widths), y + len(rows) * rh], fill=RULE, width=3)


def fig_a4():
    """GDD.md A.4 (lines 437-448), abridged to seven rows; wording shortened, numbers exact."""
    page, d = new(FW, FH)
    src("repo/GDD.md")
    rows = [("Version 1 says", "The build now", "Since"),
            ("Kick 7 · 5 · 16 frames (§7.2)", "8 · 5 · 15, also 28 frames", "A7"),
            ("CPU blocks 55 %, kicks 50 %, cooldown 40, decides every 10 (§7.2)", "CpuFsm; normal: 45 %, 55 %, 12, 10", "A9, A10"),
            ("Difficulty from cpu_controller.gd constants (§7.4)", "easy / normal / hard, chosen and saved", "A10"),
            ("Menu screens planned (§4)", "start and pause menus built (S-03)", "A10"),
            ("3D props not yet in the 2D game (§4, §8)", "Prop Room entry, view-only (S-04)", "A10"),
            ("Effects drawn in code (§4)", "A5 hurt-flash shader, A6 particles, A7 clips", "A5–A7"),
            ("Target Windows PC (§2, §10)", "Web: source-ready, not export-ready (S-06)", "A10")]
    table(d, 40, 30, [1500, 1300, 320], rows, size=44, rh=132,
          colors=lambda r, c, v: WARN if c == 1 else INK)
    save(page, "fig_a4.png")


def fig_ledger():
    """README.md 'Pitch ledger' (lines 544-555); pitch/PROJECT-BRIEF.md lines 475-480; CHANGE-BRIEF decision 8,
    Revision 2 (A1), Revision 4."""
    page, d = new(FW, FH)
    src("repo/README.md")
    src("repo/PROJECT-BRIEF.md")
    src("repo/CHANGE-BRIEF.md")
    rows = [("#", "A8 pitch: “will exist”", "Predicted (Zhaohui)", "Result (confirmed by Zhaohui)"),
            ("1", "A Web export that plays a full match and a rematch in Microsoft Edge", "changed (Revision 2)",
             "CHANGED: source-ready Web project, inspected pack; no playable build"),
            ("2", "A CPU with more deliberate decisions, distance-aware attacks, better blocks, adjustable difficulty",
             "delivered", "DELIVERED, with A9's limits"),
            ("3", "Repeatable CPU and GPU benchmarks, desktop against Web", "changed (decision 8)",
             "CHANGED: headless CPU benchmarks, desktop only"),
            ("4", "Wider tests: combat interactions, repeated matches, transitions, edge cases", "delivered",
             "DELIVERED: pause audit, save files, menus, levels, 4 time modes"),
            ("5", "A test report a stranger can re-run, naming the browser", "changed (Revision 2)",
             "CHANGED: re-runnable; names “no browser”")]
    table(d, 30, 20, [110, 1270, 560, 1200], rows, size=42, rh=170,
          colors=lambda r, c, v: (GOOD if v.startswith("DELIVERED") else WARN) if c == 3 else INK, bold_cols=(0,))
    save(page, "fig_ledger.png")


def fig_account():
    """FRICTIONAL.md 'Pitch ledger items 1, 3 and 5 changed (Zhaohui's words)', lines 1539-1544 and 1557-1559."""
    page, d = new(FW, FH)
    src("repo/FRICTIONAL.md")
    lines = (REPO_FR := (EVD / "repo" / "FRICTIONAL.md").read_text(encoding="utf-8").splitlines())
    zh = lines[1538][2:]           # line 1539, the quote block, without "> "
    assert zh.startswith("原本觉得"), zh
    en = " ".join(l.strip() for l in lines[1540:1544]).strip("[]")
    assert en.startswith("I originally thought") and en.endswith("the browser that was tried."), en
    box(d, 30, 20, FW - 60, 430, outline=INK, fill=CARD, width=4)
    text(d, "Zhaohui, as given (chat, 2026-12-17)", 70, 40, 44, SOFT, bold=True)
    for j, l in enumerate(wrap(d, zh, 56, FW - 160)):
        text(d, l, 70, 110 + j * 82, 56, INK)
    box(d, 30, 470, FW - 60, 400, outline=RULE, fill=CARD, width=4)
    text(d, "Claude Code's translation (FRICTIONAL.md)", 70, 490, 44, SOFT, bold=True)
    for j, l in enumerate(wrap(d, en, 46, FW - 160)):
        text(d, l, 70, 555 + j * 62, 46, INK)
    box(d, 30, 890, FW - 60, 200, outline=WARN, fill=PALE, width=5)
    text(d, "Item 5, settled: no browser was tried. Asked which was right, Zhaohui answered", 70, 910, 46, INK, bold=True)
    text(d, "“No browser was tried” (chat, 2026-12-17). The account above is kept as given.", 70, 980, 46, INK)
    save(page, "fig_account.png")


def fig_saves():
    """CHANGE-BRIEF 'Save rules', A13, Revision 2 A3; TEST-REPORT A10 'Saved settings' (T1-T8, prediction 10)."""
    page, d = new(FW, FH)
    src("repo/CHANGE-BRIEF.md")
    src("repo/TEST-REPORT.md")
    src("repo/settings_store.gd")
    text(d, 'user://settings.json  ·  {"version": 1, "music_muted", "effects_muted", "difficulty"}  ·  '
            'version read first  ·  write .tmp, then rename', 30, 20, 40, INK, mono=True)
    rows = [("File", "What the game does", "Zhaohui predicted (translated)", "Check", "Result"),
            ("missing", "defaults, no warning", "—", "T2", "pass"),
            ("corrupt", "warns, uses defaults, keeps the file until a setting changes",
             "“recovers and continues”", "T3", "as predicted"),
            ("newer version", "warns, uses defaults, never writes that file",
             "“refuses to overwrite”", "T4", "as predicted"),
            ("unwritable", "warns: “settings not saved”; the toggle applies; play goes on",
             "“the player is told”", "T5, T6", "as predicted"),
            ("prediction 10", "a test's game gets no save path; no user://test_runs/",
             "runs saved in user://test_runs/", "T8", "wrong")]
    table(d, 30, 90, [420, 1220, 760, 260, 440], rows, size=42, rh=168,
          colors=lambda r, c, v: (WARN if v == "wrong" else GOOD) if c == 4 else INK)
    save(page, "fig_saves.png")


def fig_pred11():
    """CHANGE-BRIEF Revision 3 (A2, prediction 11), A14; TEST-REPORT A10 'Clean clone (run 8a)', 'Export (run 7)'."""
    page, d = new(FW, FH)
    src("repo/CHANGE-BRIEF.md")
    src("repo/TEST-REPORT.md")
    src("logs/a10_clone_summary.txt")
    rows = [("Zhaohui predicted (Revision 3)", "Result"),
            ("A fresh-clone import creates .godot/: import cache and editor cache",
             "RIGHT about .godot/; it also rewrites the .import files (line endings only)"),
            ("--export-pack without templates: succeeds, producing a PCK resource pack",
             "SUCCEEDS, but the file is a ZIP: build/pack/game.zip, 173 files"),
            ("--export-release without templates: fails, missing export templates",
             "RIGHT: exit 1; web_nothreads debug and release templates not found")]
    table(d, 30, 20, [1450, 1690], rows, size=44, rh=170,
          colors=lambda r, c, v: (WARN if v.startswith("SUCCEEDS") else GOOD) if c == 1 else INK)
    box(d, 30, 730, FW - 60, 360, outline=INK, fill=CARD, width=4)
    text(d, "Clean clone of 1187550 (run 8a, logs/a10r8_clone/)", 70, 750, 50, INK, bold=True)
    for j, l in enumerate(["three projects import, 0 ERROR lines  ·  main scene exits 0, 0 SCRIPT ERROR",
                           "every check's count equals the main checkout's run 7 counts",
                           "one known failure: test_ai_chatter C3 (A9 N32, accepted)  ·  pack list 173 = 173"]):
        text(d, l, 70, 830 + j * 80, 46, INK)
    save(page, "fig_pred11.png")


def fig_capacities():
    """FRICTIONAL.md 'The five Supervisory Capacities (Zhaohui's words)', lines 1561-1645: each row quotes one
    exact sentence of Claude Code's translation of Zhaohui's account and one record note, abridged."""
    page, d = new(FW, FH)
    src("repo/FRICTIONAL.md")
    fr = " ".join((EVD / "repo" / "FRICTIONAL.md").read_text(encoding="utf-8").split())   # quotes wrap across lines
    rows = [("PA", "Plausibility Auditing", "A6 · 1a1e60e / 1fa6370",
             "When I actually played the game, I noticed the spark looked like a ring.",
             "Change made by Claude Code under Zhaohui's standing approval"),
            ("PF", "Problem Formulation", "A10 · Revision 2, A3 · bd65450",
             "Before letting the agent write code, I first listed three failure cases",
             "They became T3–T6 in run 4 (7f32f57); each as predicted"),
            ("TO", "Tool Orchestration", "A10 · bd65450 to 1f56775",
             "I split the development work into runs 1–8",
             "Run plan proposed by Claude Code; Zhaohui approved each plan and commit"),
            ("IJ", "Interpretive Judgment", "A10 · HUMAN CHECK · 1f56775",
             "After the tests passed, I played the Hard level myself and found it really is clearly harder.",
             "The test checks the levels' numbers; it cannot check feel"),
            ("EI", "Executive Integration", "tags a3–a9 and A10",
             "I wanted these features to become one complete game, not separate exercises.",
             "All layers in main.tscn; the props joined in run 6 (2d55115)")]
    for code, name, where, quote, note in rows:
        assert quote in fr, quote
    rh = 214
    for i, (code, name, where, quote, note) in enumerate(rows):
        y = 10 + i * rh
        box(d, 20, y, FW - 40, rh - 16, outline=RULE, fill=CARD, width=3, r=16)
        text(d, code, 50, y + 30, 96, ACCENT, bold=True)
        text(d, name, 240, y + 22, 44, INK, bold=True)
        text(d, where, 240, y + 82, 38, SOFT, mono=True)
        text(d, "“" + quote + ("”" if quote.endswith(".") else " …”"), 1000, y + 22, 42, INK)
        text(d, note, 1000, y + 100, 38, SOFT)
    save(page, "fig_capacities.png")


if __name__ == "__main__":
    for fn in (fig_kick, fig_ladder, fig_fsm, fig_levels, fig_a4, fig_ledger, fig_account, fig_saves, fig_pred11,
               fig_capacities):
        CUR = fn.__name__.replace("fig_", "fig_") + ".png"
        fn()
    (OUT / "figures-sources.json").write_text(json.dumps(used, indent=1), encoding="utf-8")
