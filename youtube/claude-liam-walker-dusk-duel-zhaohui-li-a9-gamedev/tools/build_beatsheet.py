#!/usr/bin/env python3
"""Write beat_sheet.json for the A9 film ("Dusk Duel, State by State"). Adapted from the A7 reel's builder.

Explain (B00-B05) -> Show (B06-B18) -> Try (B19-B25) -> close (B26-B29: proves, Verdict, Your Turn, outro).
Code excerpts are read from the hashed source files at the line ranges below, so the text on screen is
the file's text byte for byte. Terminal cards quote the recorded runs in capture/try/ (real output of
scripts/run-test.sh in a scratch copy, D:\\tmp\\a9-film-try). Cue times are fractions of each beat's
measured narration once mp3/beat-Bxx.mp3 exists (audio is the clock), estimates before that.
Footage comes from capture/a9_play.avi (tools/capture_a9.gd, scripted input, 60 fps; movie frame n shows
the state after driver tick n + 1). Events (capture/a9_play.log):
Enter 120, F2 on ~140, fight 180, first decision 191 (APPROACH 3 far, 200 px), KICK 321 hits 328,
RETREAT near 375, P1 bot from 480, BLOCK (rule 1) 537 / 571 / 591. The windowed take diverged from the
headless dry run at tick 1549 (P1's block registered late; see BUILD-LOG), so later ticks come from
capture/a9_play.log only: P2 low health at 2077, 2 HP at 2342, K.O. 2665, result 2756, F2 off 2846, end 2906.
Footage beats list `segments` (seconds into the capture; speed 1 or a labelled 1/4 replay; optional
crop [x, y, w, h] in 4K pixels); the last segment absorbs the measured narration (tools/build_media.py).
"""
import base64
import json
import pathlib
import subprocess

REEL = pathlib.Path(__file__).resolve().parent.parent
REPO = REEL.parent.parent
GAME = REPO / "godot"
SLUG = REEL.name
TITLE = "Dusk Duel, State by State"
SOURCE_REV = "195f8eb"            # git log -1 -- godot/ when the film was built (godot/ clean)
TEACH_REV = "faf7544"             # git log -1 -- teach/ (tryout + E11/E12 committed); teach/starter unchanged since 83776e3
STARTER_REV = "83776e3"           # git log -1 -- teach/starter
PROJECT = "walker-dusk-duel"
FIG = REEL / "figures"
OLD = json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8")) if (REEL / "beat_sheet.json").exists() else None
LABEL_PLAY = f"SCRIPTED-INPUT CAPTURE · Godot 4.7.2 · copy of {SOURCE_REV} · keys sent by script · P2 = the game's own CpuFsm"
HANDLE = "@NikBearBrown"
CROP_START = [840, 690, 2160, 1215]     # viewport x 140-500, y 115-317.5: both fighters, the debug text and marks
CROP_WALL = [1920, 900, 1920, 1080]     # viewport x 320-640, y 150-330: P2 cornered at the right wall


def t(tick):
    return round((tick - 1) / 60.0, 3)


def measured(bid):
    p = REEL / "mp3" / f"beat-{bid}.mp3"
    if p.is_file():
        out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                              "-of", "default=nw=1:nk=1", str(p)], capture_output=True, text=True)
        return float(out.stdout.strip())
    return None


def dur(bid, est):
    return measured(bid) or est


def excerpt(path, start, end):
    lines = path.read_text(encoding="utf-8").splitlines()
    return "\n".join(lines[start - 1:end])


def data_uri(path):
    return "data:image/png;base64," + base64.b64encode(path.read_bytes()).decode()


RESPELL = {"Zhaohui": "Jow-hway", "Akaken": "Ah-kah-ken", "Aotake": "Ah-oh-tah-keh"}


def respell(text):
    for word, say in RESPELL.items():
        text = text.replace(word, say)
    return text


def beat(bid, act, narration, est, shot, **extra):
    narration = respell(narration)
    b = {"beat_id": bid, "act": act, "narration_text": narration, "voice": "am_onyx",
         "engine": "kokoro", "estimated_duration_s": est, "shot": shot}
    b.update(extra)
    if OLD:
        prev = next((o for o in OLD["beats"] if o["beat_id"] == bid), None)
        if prev and prev.get("narration_text") == narration:
            for k in ("audio_file", "actual_duration_s"):
                if k in prev:
                    b[k] = prev[k]
        pr = (prev or {}).get("shot", {}).get("remotion") or {}
        nr = shot.get("remotion") or {}
        if pr.get("rendered") and pr.get("props") == nr.get("props") and pr.get("pattern") == nr.get("pattern"):
            nr["rendered"] = pr["rendered"]
    return b


def code_beat(bid, act, path, rel_label, start, end, title, narration, est, notes, cue_fracs, output, author,
              project=PROJECT, excerpt_meta=None):
    d = dur(bid, est)
    code = excerpt(path, start, end)
    cues = [{"at": round(f * d, 2), "line": line, "label": label} for f, line, label in cue_fracs]
    shot = {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "line-highlight",
            "show": [{"at": f"{f:.2f}", "event": f"line {line} highlights: {label}"} for f, line, label in cue_fracs],
            "remotion": {"pattern": "GodotDevWorkbench", "props": {
                "mode": "code", "title": title, "project": project, "path": rel_label,
                "source": author, "code": code, "startLine": start, "codeFontSize": 25,
                "inspectorLabel": "Source notes — not Inspector values",
                "notes": notes, "cues": cues, "output": output, "durationSeconds": round(d + 0.2, 2)}}}
    return beat(bid, act, narration, est, shot, excerpt=excerpt_meta or {"path": rel_label, "start_line": start, "end_line": end})


def figure_beat(bid, act, image, title, status, label, cards, cue_fracs, narration, est, source, show, still=True, **extra):
    d = dur(bid, est)
    shot = {"type": "STILL" if still else "GRAPHIC", "class": "SHOW", "source": "remotion",
            "motion": "card-cues", "show": show,
            "remotion": {"pattern": "GodotDesignFigure", "props": {
                "title": title, "status": status, "image": data_uri(FIG / image), "imageLabel": label,
                "source": source, "cards": cards,
                "cues": [{"at": round(f * d, 2), "card": c} for f, c in cue_fracs],
                "durationSeconds": round(d + 0.2, 2)}},
            "figure": f"figures/{image}"}
    return beat(bid, act, narration, est, shot, **extra)


def footage_beat(bid, act, segments, narration, est, show, **extra):
    shot = {"type": "VIDEO", "class": "SHOW", "source": "capture", "motion": "none", "capture": "a9_play",
            "capture_file": "capture/a9_play.avi", "segments": segments, "show": show,
            "label": LABEL_PLAY, "evidence_media": f"media/{bid}.mp4"}
    return beat(bid, act, narration, est, shot, **extra)


def terminal_beat(bid, title, command, lines, selected, cue_fracs, narration, est, source, spark):
    d = dur(bid, est)
    shot = {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "line-reveal",
            "show": [{"at": f"{f:.2f}", "event": f"output line {i} reveals"} for i, f in enumerate(cue_fracs)],
            "remotion": {"pattern": "WalkerGodotSetup", "props": {
                "mode": "terminal", "title": title, "command": command, "lines": lines, "selected": selected,
                "cueSeconds": [round(f * d, 2) for f in cue_fracs], "source": source, "sparkLine": spark,
                "durationSeconds": round(d + 0.2, 2)}}}
    return beat(bid, "TRY", narration, est, shot)


def cards4(*pairs):
    return [{"label": a, "text": b} for a, b in pairs]


def show4(first, labels):
    return [{"at": "0.05", "event": f"{first}; {labels[0]} card lights"}] + \
           [{"at": f"{tt:.2f}", "event": f"{lab} card lights"} for tt, lab in zip((0.3, 0.55, 0.8), labels[1:])]


def run_lines(name, keep):
    """Lines of a recorded run (capture/try/<name>.txt), only those whose index is in keep; '…' marks a gap."""
    raw = (REEL / "capture" / "try" / f"{name}.txt").read_text(encoding="utf-8").splitlines()
    out, last = [], None
    for i in keep:
        if last is not None and i != last + 1:
            out.append("…")
        out.append(raw[i].replace("      HINT:", "  HINT:"))
        last = i
    return out


FSM = GAME / "fighter" / "cpu_fsm.gd"
FSM_SRC = f"godot/fighter/cpu_fsm.gd · source {SOURCE_REV} · Claude Code agent; rules Zhaohui's (brief Revisions 2-8)"


def build():
    beats = []
    # ------------------------------------------------------------------ Explain
    beats.append(beat("B00", "ASK",
        "Hola, this is Liam, in for Bear. Zhaohui Lee's Dusk Duel is a 2D fighting game, and assignment nine teaches "
        "one game-AI technique: a finite state machine for the CPU opponent, Aotake. Zhaohui chose the technique and "
        "wrote the rules, the learner, the objectives and the tutorial. Claude Code built the machine, its debug view, "
        "the tests, and the two teaching projects.", 24,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "type-on",
         "show": [{"at": "0.02", "event": "composer card fades in on the cream page"},
                  {"at": "0.12", "event": "greeting 'Hola, Liam' appears above the composer"},
                  {"at": "0.3", "event": "the reconstructed Walker ask types in"},
                  {"at": "0.66", "event": "send button arms terracotta"},
                  {"at": "0.78", "event": "three RESULT lines land beneath the card"}],
         "remotion": {"pattern": "ClaudeComposerAsk", "props": {
             "greeting": "Hola, Liam", "topic": "WALKER · GAME AI", "segment": TITLE,
             "command": "Please use Walker to convert my game design document about Dusk Duel's CPU opponent into a "
                        "finite state machine with five states, a debug view I can toggle, real-loop tests, and a "
                        "three-exercise tutorial with a starter and a solution. I write the rules and the tutorial; "
                        "you build and check.",
             "runningText": "reconstructed ask · illustrative · A9 was built step by step in one day of sessions",
             "folderLabel": HANDLE, "modelLabel": "Claude", "effortLabel": "High",
             "output": ["Rules 32 / 0 · debug view 10 / 0 · pins 19 / 0.",
                        "Chatter: 9 checks, 1 failed (3.1 vs 3; accepted, N32).",
                        "Cost 5.5–6.5 µs per agent; budget 500 µs."]}}},
        role_note="COLD OPEN LAW, walker B00. ILLUSTRATIVE RECONSTRUCTION: the A9 work was done in steps in one "
                  "desktop session (SOURCES.md A9), not one Walker run. RESULT lines are real (TEST-REPORT A9, Revision 8)."))

    beats.append(beat("B01", "BLUF",
        "One state at a time, re-decided every ten ticks. The headless tests prove the rules, not the fun. Whether "
        "it plays fair took Zhaohui's own play.", 11,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "type-on-correct",
         "show": [{"at": "0.0", "event": "cream page; typing begins during the lead silence"},
                  {"at": "0.2", "event": "'The tests prove the fun.' types, then pauses"},
                  {"at": "0.45", "event": "'fun' struck through in terracotta"},
                  {"at": "0.6", "event": "'rules' types in its place"},
                  {"at": "0.85", "event": "corrected overview settles before the cut"}],
         "remotion": {"pattern": "BrutalistHesitantWriter", "props": {
             "contextTitle": "BLUF",
             "text": "One state at a time, every 10 ticks.\nThe tests prove the fun.\nOnly play judged the feel.",
             "triggerWords": "fun", "replacementWords": "rules",
             "fontSize": 76, "lineSpacing": 2.4, "align": "center", "seed": "7270-a9",
             "mistakeRate": 0, "hesitateWithin": 0, "hesitateBetween": 0, "charMs": 8,
             "ink": "#3D3929", "accent": "#D97757", "bg": "#FAF9F5", "brandLabel": HANDLE}}},
        lead_silence_s=0.8,
        role_note="EXECUTIVE-SUMMARY LAW. Corrected misconception: passing checks prove the rules, not that the CPU "
                  "is fun or fair. 'fun' appears once in the typed text before the correction."))

    beats.append(figure_beat("B02", "EXPLAIN", "fig_fsm.png", "What A State Machine Is",
        "EXPLAIN · drawn picture · definition quoted from Nystrom, Game Programming Patterns", "five states, one current",
        cards4(("States", "a fixed set of five"), ("Current", "exactly one"), ("Events", "distance, attacks, health"),
               ("Transitions", "point to the next")),
        [(0.05, 0), (0.3, 1), (0.55, 2), (0.75, 3)],
        "What's a finite state machine? A fixed set of states, and at any moment the machine is in just one of them. "
        "Inputs or events arrive, and each state has transitions that point to the next. That's Robert Nystrom's "
        "definition, in Game Programming Patterns. This one has five states: idle, approach, retreat, block and kick. "
        "In this picture, approach is the current state; an attack, or a ready kick, sends it somewhere else.", 26,
        "Sources: gameprogrammingpatterns.com/state.html (quoted); godot/fighter/cpu_fsm.gd:10-35; teach/TUTORIAL.md §1, §5",
        show4("the five-state diagram and the definition", ["States", "Current", "Events", "Transitions"])))

    beats.append(figure_beat("B03", "EXPLAIN", "fig_why.png", "Why Games Use One",
        "EXPLAIN · sources quoted: Orkin (GDC 2006), Nystrom; problems: Zhaohui, CHANGE-BRIEF.md", "the if/elif problem, and a cited example",
        cards4(("Nystrom", "best known in game AI"), ("Orkin, F.E.A.R.", "only three states"), ("This game", "Zhaohui's reading"),
               ("if/elif", "no named mode")),
        [(0.05, 0), (0.18, 1), (0.55, 2), (0.8, 3)],
        "Why do games use one? Nystrom writes that in games they're best known for AI. Jeff Orkin, in a 2006 Game "
        "Developers Conference paper, wrote that nearly every game with any AI uses some form of one, and that the "
        "characters in Fear had only three states, with planning doing the rest. For this game, the reason is "
        "Zhaohui's own reading: one long if, else-if chain lets conditions conflict, hides which mode the CPU is in, "
        "and makes one behaviour hard to test on its own.", 28,
        "Sources: Orkin, “Three States and a Plan: The A.I. of F.E.A.R.”, GDC 2006, p. 1; Nystrom “State”; CHANGE-BRIEF.md “The technique”",
        show4("two quotes and four problems", ["Nystrom", "Orkin, F.E.A.R.", "This game", "if/elif"])))

    beats.append(code_beat("B04", "EXPLAIN", GAME / "fighter" / "cpu_controller.gd", "res://fighter/cpu_controller.gd",
        41, 62, "The Old Chain",
        "Here's that chain: the old CPU, kept in the source for its own tests. Line fifty: an attacking opponent, so "
        "block, on a coin flip. Fifty-three: too far, walk in. Fifty-five: too close, step back. Fifty-seven: kick. "
        "It works. But no variable names what the CPU is doing. The mode is just whichever branch came out on top.", 20,
        [{"label": "Decides", "value": "every 10 ticks (REACTION)"},
         {"label": "Mode", "value": "implicit: the plan Intent"},
         {"label": "Status", "value": "kept unchanged (option B); not P2 any more"}],
        [(0.1, 50, "opponent attacking: block, with BLOCK_CHANCE"), (0.35, 53, "too far: walk in"),
         (0.5, 55, "too close: step back"), (0.65, 57, "cooled down: kick, with KICK_CHANCE")],
        ["godot/fighter/cpu_controller.gd", "the A2-era CPU; brief option B keeps it for its tests"],
        f"godot/fighter/cpu_controller.gd lines 41-62 · source {SOURCE_REV} · unchanged in A9 (CHANGE-BRIEF option B)"))

    beats.append(figure_beat("B05", "LEARNER", "fig_learner.png", "The Learner And The Objectives",
        "EXPLAIN · CHANGE-BRIEF.md “The learner”, “Learning objectives” — Zhaohui's words", "objectives mapped to exercises",
        cards4(("Learner", "Godot beginner"), ("Ex 1", "objectives 1, 2"), ("Ex 2", "objective 3"), ("Ex 3", "objectives 4, 5")),
        [(0.05, 0), (0.62, 1), (0.8, 2), (0.9, 3)],
        "The tutorial is for Zhaohui's learner: a Godot beginner who knows GDScript, nodes and scenes, but not yet "
        "how to design a state machine, set priorities, keep AI repeatable, or separate deciding from acting. Five "
        "objectives, in Zhaohui's words: understand states, events and transitions; refactor if, else-if logic into "
        "a state machine; design transition rules from distance, attacks and the fighter's own state; implement "
        "repeatable decisions; and verify them with automated tests. One and two are exercise one, three is exercise "
        "two, four and five are exercise three.", 34,
        "Source: CHANGE-BRIEF.md “The learner”, “Learning objectives”, Revision 2 answer 11; teach/TUTORIAL.md (E6)",
        show4("the learner and five objectives", ["Learner", "Ex 1", "Ex 2", "Ex 3"])))

    # ------------------------------------------------------------------ Show
    beats.append(footage_beat("B06", "SHOW",
        [{"start": t(110), "end": t(340), "speed": 1},
         {"start": t(176), "speed": 0.25, "crop": CROP_START}],
        "Now the real game: a Movie Maker capture of an isolated copy, with scripted keys. Enter, then F2 turns on the "
        "debug view, which starts off. Akaken, player one, stands still. Scenario one, the far opening: the fighters "
        "start two hundred pixels apart. Now again, at a quarter speed. For ten ticks, Aotake is idle. Then the first "
        "decision: approach, rule three, far. Past one-fifty it reads middle; inside ninety, the buffer, a ready kick "
        "is rolled. It whiffs, then the next one lands.", 26,
        [{"at": "0.02", "event": "title, Enter, ROUND 1 FIGHT; F2: debug text appears above P2"},
         {"at": "0.15", "event": "P2 walks in from 200 px; whiff, then a kick lands"},
         {"at": "0.3", "event": "REPLAY 1/4, cropped: IDLE round start, next 9..0, APPROACH 3 far, 3 middle, KICK 3 buffer"}],
        role_note="Capture ticks 110-340 at real speed, then ticks 176-~490 replayed at 1/4 (labelled). Decisions "
                  "191 APPROACH 3 far (200.0), 231 3 middle (140.0), 271 KICK buffer (80.0, whiff 283), 321 KICK (48.5, hit 328)."))

    beats.append(figure_beat("B07", "SHOW", "fig_overlay.png", "Reading The Debug View",
        "HELD FRAME · capture/a9_play.avi · godot/game/ai_debug.gd", "one frame, cropped; callouts beside it",
        cards4(("State + rule", "line 1"), ("Clock", "next · cd"), ("Lines", "30 · 90 · 150 px"), ("Read-only", "10 / 0")),
        [(0.05, 0), (0.25, 1), (0.45, 2), (0.75, 3)],
        "One held frame. Above Aotake, line one is the state, and the rule that picked it. Line two: ticks to the "
        "next decision, and the kick cooldown; below twenty-five health it adds LOW HP. On the ground, marks at "
        "thirty, ninety and one-fifty pixels on both sides, and a line to the opponent coloured by band. It only reads "
        "the machine. A test checks it shows the same state on all six hundred ticks, and that turning it on changes "
        "no decision.", 26,
        "Source: godot/game/ai_debug.gd:1-11, 52-89; TEST-REPORT.md A9 “Debug view” D1-D6; README controls (Fn+F2)",
        show4("held frame and callouts", ["State + rule", "Clock", "Lines", "Read-only"])))

    beats.append(footage_beat("B08", "SHOW",
        [{"start": t(470), "end": t(1100), "speed": 1},
         {"start": t(520), "speed": 0.25, "crop": CROP_START}],
        "Scenario two, the close exchange. Now Akaken walks in and kicks, and blocks Aotake's kicks, all by script. "
        "Again, at a quarter speed. Akaken kicks inside one-fifty, so the block chance is rolled, point five five. The "
        "first kick lands before a decision tick comes round. On the next one: block, rule one. A block is held twenty "
        "ticks, two decisions. When the roll fails, the buffer keeps the last movement.", 26,
        [{"at": "0.02", "event": "P1 (scripted) walks in, kicks; P2 blocks, kicks, retreats"},
         {"at": "0.45", "event": "REPLAY 1/4, cropped: P1 kick lands (P2 86), then BLOCK 1 opponent attacking"}],
        role_note="Ticks 470-1100 real speed; replay of 520-~720 at 1/4. Log: P1 hit 529 (P2 86), BLOCK 537, APPROACH "
                  "keep moving 557, hit 562 (72), BLOCK 571 and 591, BLOCKED 595."))

    beats.append(footage_beat("B09", "SHOW",
        [{"start": t(1990), "end": t(2700), "speed": 1, "crop": CROP_WALL},
         {"start": t(2700), "end": t(2906), "speed": 1},
         {"start": t(2070), "speed": 0.25, "crop": CROP_WALL}],
        "Scenario three, low health. Akaken's kicks land, and Aotake drops to sixteen, then two. Now the block chance "
        "is point seven five, and the kick chance drops to point three. Cornered at the arena's edge, it blocks again "
        "and again, until a kick gets through. On the result screen, F2 turns the view off. One flaw shows here: at "
        "the wall, the debug text runs off the screen, so LOW HP is cut off. Again, at a quarter speed: "
        "the hit that crosses twenty-five.", 30,
        [{"at": "0.02", "event": "P2 at 30 HP, cornered; hit to 16 (LOW HP, text clipped at the right edge); hit to 2; runs of BLOCK 1 opponent attacking"},
         {"at": "0.5", "event": "full frame: K.O., AKAKEN WINS; F2: debug view off"},
         {"at": "0.75", "event": "REPLAY 1/4, cropped: the hit to 16 HP"}],
        role_note="Ticks 1990-2700 real speed cropped to the right wall, 2700-2906 real speed full frame, then 2070-~2095 "
                  "at 1/4. Log (a9_play.log, the take diverged from the dry run at tick 1549, BUILD-LOG): HP 16 at 2077 "
                  "(low), 2 at 2342, 23 BLOCK decisions after 2077, K.O. 2665, result 2756, F2 off 2846."))

    beats.append(code_beat("B10", "SHOW", FSM, "res://fighter/cpu_fsm.gd", 66, 82, "Key Line: The Update Function",
        "Now the key lines, each followed by what it does. Read is called once per fight tick. Line sixty-nine counts "
        "the call; seventy cools the kick down. Seventy-one: a value outside the list of states is illegal, so it logs an error, "
        "goes back to idle, and never runs an unknown state. Seventy-nine and eighty-one: decide first, then count "
        "down. So a decision comes every ten ticks, and between them the state just repeats its action.", 26,
        [{"label": "Clock", "value": "physics tick; decide every 10"},
         {"label": "Order", "value": "decide first, then count down"},
         {"label": "Illegal state", "value": "error, IDLE, empty Intent"}],
        [(0.1, 68, "called once per fight tick"), (0.22, 69, "count the call"), (0.3, 70, "cool the kick down"),
         (0.42, 71, "illegal state: back to IDLE"), (0.68, 79, "decide when the countdown is 0"),
         (0.78, 81, "then count down")],
        ["godot/fighter/cpu_fsm.gd", "exercise 1b in the starter"], FSM_SRC))

    beats.append(footage_beat("B11", "SHOW",
        [{"start": t(174), "speed": 0.25, "crop": CROP_START}],
        "In play, a quarter speed, at the round start: idle, the next counter runs down to zero, and on read number ten the "
        "first decision lands. Approach.", 9,
        [{"at": "0.05", "event": "REPLAY 1/4: IDLE round start, next counts down"},
         {"at": "0.6", "event": "first decision: APPROACH 3 far"}],
        role_note="Ticks 174-~210 at 1/4: fight starts at 180, first decision at 191 (read 10)."))

    beats.append(code_beat("B12", "SHOW", FSM, "res://fighter/cpu_fsm.gd", 101, 119, "Key Line: Priority",
        "The rules are one function, in a fixed priority. Line one-eleven, priority one: the opponent is attacking "
        "within one-fifty, and the block roll succeeds: block. Line one-fourteen, priority two: low health, kick "
        "cooling down, and nearer than thirty: retreat. Only then does distance decide. The first true branch wins, "
        "and exactly one state is entered.", 22,
        [{"label": "Priority", "value": "1 attack · 2 low HP · 3 distance"},
         {"label": "Block chance", "value": "0.55; 0.75 below 25 HP"},
         {"label": "Kick chance", "value": "0.5; 0.3 below 25 HP"}],
        [(0.1, 104, "low: health below 25 %"), (0.25, 111, "priority 1: opponent attacking, block roll"),
         (0.5, 114, "priority 2: low, cooling down, near"), (0.75, 117, "then distance")],
        ["godot/fighter/cpu_fsm.gd", "exercise 2 in the starter; rules from brief Revisions 2-4"], FSM_SRC))

    beats.append(footage_beat("B13", "SHOW",
        [{"start": t(522), "speed": 0.25, "crop": CROP_START}],
        "In play: Akaken's kick, and on the next decision tick, block, rule one. It's held twenty ticks, then the "
        "machine decides again.", 9,
        [{"at": "0.05", "event": "REPLAY 1/4: P1 kick; BLOCK 1 opponent attacking at tick 537"}],
        role_note="Ticks 522-~560 at 1/4: P1 kick hits at 529, BLOCK decision 537 (held to 557)."))

    beats.append(code_beat("B14", "SHOW", FSM, "res://fighter/cpu_fsm.gd", 117, 139, "Key Line: Two Lines, Not One",
        "Then distance. Line one-seventeen: beyond one-fifty, approach. Between ninety and one-fifty: approach, or "
        "kick a blocking opponent. Between thirty and ninety, the buffer: roll for a kick that's ready, otherwise keep the last "
        "movement. That's Zhaohui's revision eight. It replaced one line at sixty, where the CPU flipped back and "
        "forth. Inside thirty: kick, or retreat.", 24,
        [{"label": "Far", "value": "> 150 px: APPROACH"},
         {"label": "Buffer", "value": "30–90 px: kick roll, else last move"},
         {"label": "Why two lines", "value": "chatter: 18.1 → 3.1 flips / 600"}],
        [(0.1, 117, "far: APPROACH"), (0.25, 120, "middle, 90-150"), (0.45, 127, "buffer, 30-90"),
         (0.55, 132, "keep the last movement"), (0.85, 134, "near, inside 30")],
        ["godot/fighter/cpu_fsm.gd", "two lines: brief Revisions 7-8 (Zhaohui chose 30 / 90)"], FSM_SRC))

    beats.append(footage_beat("B15", "SHOW",
        [{"start": t(360), "speed": 0.25, "crop": CROP_START}],
        "In play: inside thirty pixels it retreats. Back in the buffer it keeps retreating, instead of turning "
        "straight round. Then a ready kick is rolled.", 10,
        [{"at": "0.05", "event": "REPLAY 1/4: RETREAT 3 near (27.7 px), RETREAT 3 buffer keep moving, KICK"}],
        role_note="Ticks 360-~400 at 1/4: 365 APPROACH keep moving (42.7), 375 RETREAT near (27.7), 385 RETREAT "
                  "keep moving (39.4), 395 KICK buffer (51.1)."))

    beats.append(code_beat("B16", "SHOW", FSM, "res://fighter/cpu_fsm.gd", 146, 171, "Key Line: Decide, Then Act",
        "Deciding and acting are separate. The enter function sets the state, the reason, and the next decision: twenty ticks for "
        "block, ten otherwise. Entering kick starts the forty-tick cooldown, and queues one press. Act turns the state "
        "into the intent: walk toward, walk away, hold block, or press kick once. That intent is all the machine "
        "writes.", 22,
        [{"label": "Hold", "value": "BLOCK 20 ticks, others 10"},
         {"label": "Cooldown", "value": "40 ticks after a KICK"},
         {"label": "Writes", "value": "only the returned Intent"}],
        [(0.1, 147, "enter: set the state"), (0.25, 149, "next decision: 20 for BLOCK, else 10"),
         (0.42, 151, "kick: 40-tick cooldown"), (0.6, 157, "act: the state's action"), (0.85, 169, "kick pressed once")],
        ["godot/fighter/cpu_fsm.gd", "exercise 3 in the starter"], FSM_SRC))

    beats.append(footage_beat("B17", "SHOW",
        [{"start": t(316), "speed": 0.25, "crop": CROP_START}],
        "In play: kick is chosen, pressed once, and it lands. The cooldown starts at forty, then counts down.", 8,
        [{"at": "0.05", "event": "REPLAY 1/4: KICK 3 buffer at 321, hit at 328, cd counting down from 39"}],
        role_note="Ticks 316-~350 at 1/4: KICK decision 321, HIT by P2 328 (P1 86)."))

    beats.append(figure_beat("B18", "SHOW", "fig_tests.png", "What The Headless Checks Proved",
        "HEADLESS · recorded output · TEST-REPORT.md A9, Revision 8 · logs/godot_*_60fps.log", "every suite, Revision 8",
        cards4(("Rules", "32 / 0"), ("View, pins", "10 / 0 · 19 / 0"), ("Cost", "5.5–6.5 µs / 500"), ("Chatter", "1 failed: 3.1 vs 3")),
        [(0.05, 0), (0.3, 1), (0.48, 2), (0.65, 3)],
        "What did the headless checks prove? Every rule in the real loop: thirty-two checks, none failed, and the same "
        "seed gives the same decisions. The debug view, ten. The game's CPU, pinned, nineteen. The earlier suites keep "
        "their counts. Cost: five and a half to six and a half microseconds per agent, against a budget of five "
        "hundred. And one check fails: chatter. With the player standing still, three point one flips between approach "
        "and retreat per six hundred ticks, against Zhaohui's limit of three. Zhaohui accepted that as a known "
        "limitation.", 32,
        "Source: TEST-REPORT.md A9 (Baseline; Revision 8; Fresh clone, machine part; Honest limitations); CHANGE-BRIEF N32",
        show4("suite results", ["Rules", "View, pins", "Cost", "Chatter"])))

    # ------------------------------------------------------------------ Try
    beats.append(figure_beat("B19", "TRY", "fig_exercise1.png", "Try It: Exercise 1",
        f"TRY · teach/starter at {STARTER_REV} (clean) · teach/TUTORIAL.md section 2", "what the starter gives, what the learner writes",
        cards4(("Gives", "enum, fighter, check"), ("1a", "the starting state"), ("1b", "read()"), ("Check", "9 assertions")),
        [(0.05, 0), (0.45, 1), (0.65, 2), (0.85, 3)],
        "Now try it yourself, from the starter. Exercise one. The starter gives the list of states, the fighter, and the check. "
        "The state starts at minus one, which is not a state, and read just returns an empty intent. You write the "
        "starting state, and read, the update function.", 17,
        "Source: teach/starter/ai/cpu_fsm.gd:50-77; teach/TUTORIAL.md §2 (E1, E2, E11, E12); teach/REPORT.md",
        show4("exercise 1", ["Gives", "1a", "1b", "Check"])))

    cmd = "$ GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_state_structure.gd 60"
    tsrc = ("RECORDED OUTPUT · scratch copy D:\\tmp\\a9-film-try (teach/starter + scripts/run-test.sh, byte-identical) · "
            "Godot 4.7.2 · excerpt; full text in capture/try/")
    beats.append(terminal_beat("B20", "Run 1: The Untouched Starter", cmd,
        run_lines("run1_starter", [6, 7, 10, 11, 25, 26]), 0, [0.08, 0.2, 0.4, 0.5, 0.6, 0.7, 0.82, 0.88],
        "Run the check on the untouched starter, in a scratch copy of the repository. Eight of nine checks fail, each "
        "on an assertion, each with a hint. Check one: the machine starts in minus one, an illegal state.", 13,
        tsrc, "8 of 9 failed · on assertions · 0 SCRIPT ERROR"))

    TRY = REEL / "capture" / "try"
    beats.append(code_beat("B21", "TRY", TRY / "cpu_fsm_attempt1.gd", "res://ai/cpu_fsm.gd (scratch copy)", 75, 87,
        "A First Attempt",
        "Now a first attempt: idle as the start, and read written out. But in this order: count down, then decide. "
        "That is the misreading Zhaohui made twice in the fresh-clone walkthrough, typed here into a scratch copy.", 14,
        [{"label": "1a", "value": "state = State.IDLE"},
         {"label": "Order", "value": "count down, then decide"},
         {"label": "Reproduces", "value": "DEBUGGING.md 5.3, misreading A"}],
        [(0.15, 76, "count the call"), (0.55, 83, "count down first"), (0.75, 84, "then decide")],
        ["capture/try/cpu_fsm_attempt1.gd", "diff: capture/try/diff_attempt1.txt"],
        "LEARNER ATTEMPT, reconstructed · typed by Claude Code into D:\\tmp\\a9-film-try to reproduce teach/DEBUGGING.md 5.3 · not a learner's file",
        project="fsm-tutorial-starter",
        excerpt_meta={"path": "capture/try/cpu_fsm_attempt1.gd", "start_line": 75, "end_line": 87}))

    beats.append(terminal_beat("B22", "Run 2: The Check Teaches", cmd,
        run_lines("run2_attempt1", [6, 7, 8, 9, 10, 11, 26, 27]), 2, [0.04, 0.08, 0.12, 0.2, 0.5, 0.55, 0.6, 0.66, 0.72],
        "Check three fails: the first decision lands on read nine, counted from zero, not ten. The hint says: decide "
        "first, then count down. That hint was rewritten after Zhaohui's walkthrough, and the tryout's classmate was "
        "unsure of the same order.", 15,
        tsrc, "1 of 9 failed · FAIL [3] with its HINT"))

    beats.append(code_beat("B23", "TRY", TRY / "cpu_fsm_fixed.gd", "res://ai/cpu_fsm.gd (scratch copy)", 75, 87,
        "The Fix",
        "The fix moves one line: decide first, then count down.", 5,
        [{"label": "Change", "value": "one line moved"},
         {"label": "Order", "value": "decide first, then count down"},
         {"label": "Diff", "value": "capture/try/diff_fix.txt"}],
        [(0.2, 83, "decide first"), (0.6, 85, "then count down")],
        ["capture/try/cpu_fsm_fixed.gd", "diff: capture/try/diff_fix.txt"],
        "LEARNER FIX, reconstructed · typed by Claude Code into D:\\tmp\\a9-film-try · not a learner's file",
        project="fsm-tutorial-starter",
        excerpt_meta={"path": "capture/try/cpu_fsm_fixed.gd", "start_line": 75, "end_line": 87}))

    beats.append(terminal_beat("B24", "Run 3: The Check Passes", cmd,
        run_lines("run3_fixed", [6, 7, 8, 9, 10, 25, 26]), 6, [0.05, 0.1, 0.15, 0.2, 0.25, 0.3, 0.4, 0.5],
        "Run it again: nine checks, none failed, exit zero. A pass shows the code meets the check. It doesn't show that "
        "a learner understood it.", 9,
        tsrc, "9 checks, 0 failed · exit 0"))

    beats.append(figure_beat("B25", "TRY", "fig_challenge.png", "Your Challenge",
        "TRY · teach/TUTORIAL.md section 6 — Zhaohui's challenge", "a sixth state, from the repository",
        cards4(("Enum", "add CROUCH"), ("Rule", "entry condition"), ("Priority", "where it sits"), ("Test", "a check that reaches it")),
        [(0.15, 0), (0.3, 1), (0.45, 2), (0.65, 3)],
        "Then a challenge you can attempt from the repository: add a crouch state. Add it to the list of states, give it an entry "
        "condition, choose its place in the priority, implement its action, and write a test that reaches it. Too "
        "high, and it may change behaviour too often. Too low, and it may never run. It's section six of the tutorial.", 22,
        "Source: teach/TUTORIAL.md §6 (Zhaohui), E7; teach/starter/fighter/intent.gd (crouch field)",
        show4("the challenge", ["Enum", "Rule", "Priority", "Test"])))

    # ------------------------------------------------------------------ Close
    beats.append(figure_beat("B26", "CLOSE", "fig_proves.png", "What The Checks Prove, And The Tryout",
        "CLOSE · TEST-REPORT.md A9 · teach/TRYOUT-RECORD.md (reported by Zhaohui, in summary)", "proves · doesn't · tryout",
        cards4(("Proves", "rules, clock, seed"), ("Doesn't", "fair, understood"), ("Tryout", "1 classmate"), ("Change", "E11, E12")),
        [(0.05, 0), (0.33, 1), (0.55, 2), (0.85, 3)],
        "So what do the checks prove? The rules, in the real loop; one decision every ten ticks; same seed, same fight; "
        "a debug view that shows the machine; cost far under budget; a starter that fails and a solution that passes. "
        "They don't prove the CPU feels fair, they miss small shifts in a chance, and they can't show that a learner "
        "understood. The tryout: one C, S, Y, E seventy-two seventy classmate, exercises one to three, about thirty minutes, "
        "reported second-hand by Zhaohui. The sticking points were idle as the start state, and the countdown order. "
        "In response, Zhaohui adopted two tutorial edits, E eleven and E twelve.", 38,
        "Source: TEST-REPORT.md A9 Honest limitations; teach/TRYOUT-RECORD.md §1-6; SOURCES.md (E11, E12)",
        show4("proves, doesn't, tryout", ["Proves", "Doesn't", "Tryout", "Change"])))

    beats.append(beat("B27", "VERDICT",
        "Verdict. Checked: every rule in the real loop, the debug view, determinism, and cost. Failing: chatter, three "
        "point one against three, accepted by Zhaohui. Uncertain: whether it plays fair beyond Zhaohui's own short play "
        "checks, and what one classmate's tryout, reported in summary, really shows. Zhaohui chose the technique, wrote "
        "the rules, the learner, the objectives and the tutorial, set every threshold, ran the human checks, and held "
        "the tryout. Claude Code built the machine, the debug view, the tests, both teaching projects, and this film. "
        "Game source shown: one nine five f eight e b. Next step: bring the player-still chatter under three, with a "
        "rule change Zhaohui chooses.", 46,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "artifact-lines",
         "show": [{"at": "0.05", "event": "verdict page opens"}, {"at": "0.1", "event": "line 1: checked"},
                  {"at": "0.25", "event": "line 2: failing and uncertain"}, {"at": "0.5", "event": "line 3: Zhaohui"},
                  {"at": "0.72", "event": "line 4: Claude Code"}, {"at": "0.86", "event": "line 5: revision, next step"}],
         "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
             "artifactTitle": "Verdict", "artifactHeading": "Five states, one at a time", "brandLabel": HANDLE,
             "artifactLines": [
                 "Checked: rules 32/0, debug view 10/0, pins 19/0, same seed → same decisions, 5.5–6.5 µs per agent.",
                 "Failing: chatter 3.1 vs 3 per 600 ticks (accepted, N32). Uncertain: fairness beyond short play checks; 1 tryout.",
                 "Zhaohui: technique, rules, learner, objectives, tutorial, thresholds 30/90/150, human checks, tryout.",
                 "Claude Code: cpu_fsm.gd, ai_debug.gd, tests, cost script, teach/ projects and checks, this film.",
                 f"Shown: godot/ {SOURCE_REV}, teach/ {TEACH_REV}. Next: player-still chatter under 3, Zhaohui's rule."]}}},
        role_note="Verdict → Your Turn → outro (walker mode)."))

    beats.append(beat("B28", "HANDOFF",
        "Your turn. Paste this: Please use Walker to add one state to my game's AI state machine. Write its entry rule "
        "and its priority into the brief first, predict which decisions change, then build it with a real-loop test "
        "that reaches it, and let me play it with the debug view on. This was Liam, in for Bear.", 22,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "type-on",
         "show": [{"at": "0.05", "event": "composer opens with greeting 'Your turn.'"},
                  {"at": "0.2", "event": "the prompt types in"}, {"at": "0.6", "event": "send button arms"},
                  {"at": "0.75", "event": "three RESULT lines land"}],
         "remotion": {"pattern": "ClaudeComposerAsk", "props": {
             "greeting": "Your turn.", "topic": "WALKER · YOUR STATE", "segment": "One More State",
             "command": "Please use Walker to add one state to my game's AI state machine. Write its entry rule and its "
                        "priority into the brief first, predict which decisions change, then build it with a real-loop "
                        "test that reaches it, and let me play it with the debug view on.",
             "runningText": "paste this into Claude…", "folderLabel": HANDLE,
             "modelLabel": "Claude", "effortLabel": "High",
             "output": ["Rule and priority in the brief first.", "A real-loop test that reaches it.",
                        "Your own play, with the debug view on."], "animateTyping": True}}}))

    beats.append(beat("B29", "OUTRO", f"{TITLE}. At Nik Bear Brown.", 5,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "mascot-title",
         "show": [{"at": "0.0", "event": f"title '{TITLE}.' on cream"},
                  {"at": "0.3", "event": "@NikBearBrown beneath"},
                  {"at": "0.5", "event": "slug-seeded crisp-safe mascot under the handle"},
                  {"at": "0.85", "event": "1 s silent tail hold"}],
         "remotion": {"pattern": "ClaudeTitleOutro", "props": {"title": TITLE, "slug": SLUG}}},
        kind="outro_voice", tail_hold_s=1.0,
        role_note="OUTRO LOCK: exact title, hardcoded @NikBearBrown, slug-seeded mascot, no subline, spoken, "
                  "no jingle, no game audio."))

    for b in beats:
        if b.get("audio_file"):
            m = measured(b["beat_id"])
            if m:
                b["actual_duration_s"] = round(m, 2)
                b["audio_file"] = f"mp3/beat-{b['beat_id']}.mp3"
    sheet = {"metadata": {
        "title": TITLE, "slug": SLUG,
        "topic": "A finite state machine for a Godot fighting game's CPU opponent: explain, show in play, try exercise 1",
        "kind": "godot-waikthrough", "mode": "walker", "brand": "claude-liam", "channel": HANDLE,
        "channel_title": "Nik Bear Brown", "folderLabel": HANDLE, "persona": "Liam", "presenter": "Liam",
        "in_for_bear": True, "greeting": "Hola, Liam",
        "greeting_note": "hello lexicon: Hola (Spanish); the author's A3-A7 reels used Ciao.",
        "tts_respelling": "Narration respells Zhaohui Li as Jow-hway Lee, Akaken and Aotake phonetically for Kokoro "
                          "(checked with faster-whisper base.en). On-screen text always uses the real spellings.",
        "audience": "practitioners and makers following the channel's Claude workflows",
        "register": "Teardown", "engine": "kokoro", "voice": "am_onyx", "voice_kokoro": "am_onyx",
        "palette": "claude", "aspect_ratio": "16:9", "fps": 30, "captions": False,
        "segments": {"Explain": ["B00", "B01", "B02", "B03", "B04", "B05"],
                     "Show": [f"B{i:02d}" for i in range(6, 19)],
                     "Try": [f"B{i:02d}" for i in range(19, 26)],
                     "Close": ["B26", "B27", "B28", "B29"]},
        "game": {"name": PROJECT, "author": "Zhaohui Li", "source_revision": SOURCE_REV, "teach_revision": TEACH_REV,
                 "godot": "4.7.2.stable.official.ed1daf0bf", "project": "godot/project.godot",
                 "renderer": "gl_compatibility",
                 "started_from": "the A7 game; A9 adds godot/fighter/cpu_fsm.gd (P2's controller), godot/game/ai_debug.gd "
                                 "(F2), the A9 tests and cost script, and teach/ (starter, solution, three checks)"},
        "note": "Engine footage is a real Movie Maker capture of an isolated copy with scripted input for P1 and the "
                "keys (labelled); P2 is the game's own CpuFsm, untouched. Replays are labelled 1/4 speed (frames held, "
                "none added). Terminal cards quote recorded runs in a scratch copy; the learner attempt and fix are "
                "reconstructions typed by Claude Code, labelled as such. The show-tell skill was not in this toolkit "
                "checkout; Explain uses ai-explainer components (GodotDesignFigure drawn pictures)."},
        "beats": beats}
    (REEL / "beat_sheet.json").write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"wrote {len(beats)} beats; words: " +
          ", ".join(f"{b['beat_id']}:{len(b['narration_text'].split())}" for b in beats))
    print("total words", sum(len(b['narration_text'].split()) for b in beats))


if __name__ == "__main__":
    build()
