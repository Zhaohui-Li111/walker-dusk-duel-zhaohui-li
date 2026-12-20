#!/usr/bin/env python3
"""Write beat_sheet.json for the A10 walkthrough film ("Dusk Duel, Finished"). Adapted from the A9 reel's builder.

walker mode: B00 ask (reconstructed, labelled) -> B01 what was built (hesitant writer) -> gameplay body with riffs
(B02-B19) -> B20 Verdict -> B21 Your Turn -> B22 regular outro.
Footage: capture/run-a.avi and capture/run-b.avi (tools/capture_a10.gd, scripted keyboard input, Movie Maker,
native 3840x2160, 60 fps). Every footage time is taken from the take's own log (capture/run-*-log.jsonl), by
event, never from the headless dry run. Capture time of driver tick n: n / 60 s, within one frame (CAPTURE.md, measured on the probe).
File cards quote the settings.json bytes the driver read during the takes (logged) and the copies taken between
the runs (capture/settings-*.json). Cue times are fractions of each beat's measured narration once
mp3/beat-Bxx.mp3 exists (audio is the clock), estimates before that.
"""
import base64
import json
import pathlib
import subprocess

REEL = pathlib.Path(__file__).resolve().parent.parent
REPO = REEL.parent.parent
SLUG = REEL.name
TITLE = "Dusk Duel, Finished"
SOURCE_REV = "f08a0bf"
PROJECT = "walker-dusk-duel"
FIG = REEL / "figures"
HANDLE = "@NikBearBrown"
OLD = json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8")) if (REEL / "beat_sheet.json").exists() else None
CROPS = json.loads((REEL / "tools" / "crops.json").read_text(encoding="utf-8"))
LAB = "SCRIPTED-INPUT CAPTURE · Godot 4.7.2 · copy of f08a0bf · keys sent by script, not a playtest"
LAB_A = LAB + " · run A"
LAB_B = LAB + " · run B, a fresh process"


import os
LOGDIR = pathlib.Path(os.environ["A10_LOGDIR"]) if os.environ.get("A10_LOGDIR") else REEL / "capture"


def load(run):
    return [json.loads(l) for l in (LOGDIR / f"run-{run}-log.jsonl").read_text(encoding="utf-8").splitlines()
            if l.startswith("{")]


EV = {"a": load("a"), "b": load("b")}


def tk(run, event, after=0, nth=1, **kw):
    """Tick of the nth event of that kind (after a tick) whose fields match kw (str: substring for labels)."""
    n = 0
    for d in EV[run]:
        if d["event"] != event or d["tick"] <= after:
            continue
        ok = True
        for k, v in kw.items():
            if k == "label_has":
                ok = ok and v in d.get("label", "")
            else:
                ok = ok and d.get(k) == v
        if ok:
            n += 1
            if n == nth:
                return d["tick"]
    raise KeyError(f"{run}: no event {event} {kw} after {after} (nth {nth})")


def t(tick):
    return round(tick / 60.0, 3)


def measured(bid):
    p = REEL / "mp3" / f"beat-{bid}.mp3"
    if p.is_file():
        out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                              "-of", "default=nw=1:nk=1", str(p)], capture_output=True, text=True)
        return float(out.stdout.strip())
    return None


def dur(bid, est):
    return measured(bid) or est


def data_uri(path):
    if not path.exists():
        return "MISSING:" + path.name     # only before tools/build_figures.py has run; never rendered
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


def footage_beat(bid, act, run, segments, narration, est, show, label=None, **extra):
    shot = {"type": "VIDEO", "class": "SHOW", "source": "capture", "motion": "none", "capture": f"run-{run}",
            "capture_file": f"capture/run-{run}.avi", "segments": segments, "show": show,
            "label": label or (LAB_A if run == "a" else LAB_B), "evidence_media": f"media/{bid}.mp4"}
    return beat(bid, act, narration, est, shot, **extra)


def figure_beat(bid, act, image, title, status, label, cards, cue_fracs, narration, est, source, show, **extra):
    d = dur(bid, est)
    shot = {"type": "STILL", "class": "SHOW", "source": "remotion", "motion": "card-cues", "show": show,
            "remotion": {"pattern": "GodotDesignFigure", "props": {
                "title": title, "status": status, "image": data_uri(FIG / image), "imageLabel": label,
                "source": source, "cards": cards,
                "cues": [{"at": round(f * d, 2), "card": c} for f, c in cue_fracs],
                "durationSeconds": round(d + 0.2, 2)}},
            "figure": f"figures/{image}"}
    return beat(bid, act, narration, est, shot, **extra)


def file_beat(bid, title, command, lines, selected, cue_fracs, narration, est, source, spark):
    d = dur(bid, est)
    shot = {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "line-reveal",
            "show": [{"at": f"{f:.2f}", "event": f"file line {i} reveals"} for i, f in enumerate(cue_fracs)],
            "remotion": {"pattern": "WalkerGodotSetup", "props": {
                "mode": "terminal", "title": title, "command": command, "lines": lines, "selected": selected,
                "cueSeconds": [round(f * d, 2) for f in cue_fracs], "source": source, "sparkLine": spark,
                "durationSeconds": round(d + 0.2, 2)}}}
    return beat(bid, "SHOW", narration, est, shot)


def cards4(*pairs):
    return [{"label": a, "text": b} for a, b in pairs]


def show4(first, labels):
    return [{"at": "0.05", "event": f"{first}; {labels[0]} card lights"}] + \
           [{"at": f"{tt:.2f}", "event": f"{lab} card lights"} for tt, lab in zip((0.3, 0.55, 0.8), labels[1:])]


def settings_lines(text):
    return text.rstrip("\n").split("\n")


def build():
    A, B = "a", "b"
    C = CROPS
    # ---- run A events (from the take's log)
    a_down1 = tk(A, "input", key="Down", down=True)
    a_enter1 = tk(A, "input", key="Enter", down=True)
    a_enter2 = tk(A, "input", key="Enter", down=True, nth=2)
    a_down_prop = tk(A, "input", label_has="focus to Prop Room")
    a_props = tk(A, "phase", phase="props")
    a_d_down = tk(A, "input", key="D", down=True)
    a_d_up = tk(A, "input", key="D", down=False)
    a_esc_room = tk(A, "input", label_has="back to the title")
    a_title_back = tk(A, "phase", phase="title", after=a_props)
    a_start = tk(A, "input", label_has="Enter: Start")
    a_intro1 = tk(A, "phase", phase="intro")
    a_f2_on = tk(A, "input", label_has="debug view on")
    a_fight1 = tk(A, "phase", phase="fight")
    a_whiff = tk(A, "attack", result="whiff")
    a_bot = tk(A, "bot")
    a_pause = tk(A, "input", label_has="Esc: pause", down=True)
    a_resume = tk(A, "input", label_has="Enter: Resume", down=True)
    a_ko = tk(A, "round_over")
    a_result1 = tk(A, "phase", phase="result")
    a_f2_off = tk(A, "input", label_has="debug view off")
    a_rematch = tk(A, "input", label_has="Enter: rematch", down=True)
    a_esc_call = tk(A, "input", label_has="pause in the round call", down=True)
    a_to_title = tk(A, "input", label_has="Enter: Quit to Title", down=True)
    a_title2 = tk(A, "phase", phase="title", after=a_to_title - 1)
    a_m = tk(A, "input", key="M", down=True)
    a_quit = tk(A, "input", label_has="Enter: Quit", down=True, after=a_m)
    a_last = EV[A][-1]["tick"]
    # first P1 hit on P2 after the bot starts, and first P2 hit on P1
    a_p1hit = tk(A, "attack", after=a_bot, by="P1", result="hit")
    a_p2hit = tk(A, "attack", after=a_bot, by="P2", result="hit")
    a_p2blocked = tk(A, "attack", after=a_bot, by="P2", result="blocked")
    # ---- run B events
    b_start = tk(B, "input", label_has="Enter: Start", down=True)
    b_f2_on = tk(B, "input", label_has="debug view on")
    b_fight1 = tk(B, "phase", phase="fight")
    b_ko = tk(B, "round_over")
    b_result1 = tk(B, "phase", phase="result")
    b_rematch = tk(B, "input", label_has="Enter: rematch", down=True)
    b_fight2 = tk(B, "phase", phase="fight", after=b_rematch)
    b_esc = tk(B, "input", label_has="Esc: pause", down=True, after=b_rematch)
    b_quit = tk(B, "input", label_has="Enter: Quit", down=True, after=b_esc)
    b_last = EV[B][-1]["tick"]
    sa = {d["why"]: d for d in EV[A] if d["event"] == "settings_file"}
    s_corrupt = next(d["text"] for d in EV[A] if d["event"] == "settings_file")
    s_first = next(d["text"] for d in EV[A] if d["event"] == "settings_file" and d["why"].startswith("after the first"))
    s_between = next(d["text"] for d in EV[B] if d["event"] == "settings_file")
    ko_a = next(d for d in EV[A] if d["event"] == "round_over")
    ko_b = next(d for d in EV[B] if d["event"] == "round_over")

    beats = []
    # ------------------------------------------------------------------ walker opening
    beats.append(beat("B00", "ASK",
        "Hola, this is Liam, in for Bear. Zhaohui Lee's Dusk Duel is a one-on-one martial-arts duel at dusk: you play "
        "Akaken, and the computer plays Aotake. Assignment ten finishes it, with menus, saved settings, three difficulty "
        "levels and a prop room. Zhaohui made the design decisions; Claude Code built it, checked it, and played this "
        "film by script.", 24,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "type-on",
         "show": [{"at": "0.02", "event": "composer card fades in on the cream page"},
                  {"at": "0.12", "event": "greeting 'Hola, Liam' above the composer"},
                  {"at": "0.3", "event": "the reconstructed Walker ask types in"},
                  {"at": "0.66", "event": "send button arms terracotta"},
                  {"at": "0.78", "event": "three RESULT lines land beneath the card"}],
         "remotion": {"pattern": "ClaudeComposerAsk", "props": {
             "greeting": "Hola, Liam", "topic": "WALKER · FINAL PROJECT", "segment": TITLE,
             "command": "Please use Walker to convert my game design document about Dusk Duel, a one-on-one martial-arts "
                        "duel at dusk against a CPU opponent run by a state machine, into a finished Godot game: start "
                        "and pause menus by keyboard, saved settings, three difficulty levels, the 3D prop room, and a "
                        "Web export preset. I make the design decisions; you build and check.",
             "runningText": "reconstructed ask · illustrative · A10 was built in eight runs, each plan approved by Zhaohui",
             "folderLabel": HANDLE, "modelLabel": "Claude", "effortLabel": "High",
             "output": ["Clean clone: every check passes; chatter C3 is the 1 known failure.",
                        "Web pack: 173 files. Release export: fails, no templates.",
                        "Claimed: source-ready, not export-ready."]}}},
        role_note="COLD OPEN LAW, walker B00. ILLUSTRATIVE RECONSTRUCTION: A10 was built in runs 1-8 over one day "
                  "(HANDOFF.md, FRICTIONAL.md A10), not from one Walker prompt. RESULT lines: TEST-REPORT A10 "
                  "('Clean clone', 'Export (run 7)')."))

    beats.append(beat("B01", "BLUF",
        "Dusk Duel is finished: menus, saves, three levels, and a prop room. It plays on the desktop, from source. "
        "There's no Web build, because the export templates were never downloaded. And whether the computer "
        "opponent is fair, or fun, is still a human call.", 11,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "type-on-correct",
         "show": [{"at": "0.0", "event": "cream page; typing begins during the lead silence"},
                  {"at": "0.2", "event": "'It plays on the Web.' types, then pauses"},
                  {"at": "0.45", "event": "'Web' struck through in terracotta"},
                  {"at": "0.6", "event": "'desktop' types in its place"},
                  {"at": "0.85", "event": "corrected overview settles before the cut"}],
         "remotion": {"pattern": "BrutalistHesitantWriter", "props": {
             "contextTitle": "BLUF",
             "text": "Dusk Duel is finished:\nmenus, saves, three levels, a prop room.\nIt plays on the Web.\nFair and fun: a human call.",
             "triggerWords": "Web", "replacementWords": "desktop",
             "fontSize": 72, "lineSpacing": 2.2, "align": "center", "seed": "7270-a10",
             "mistakeRate": 0, "hesitateWithin": 0, "hesitateBetween": 0, "charMs": 8,
             "ink": "#3D3929", "accent": "#D97757", "bg": "#FAF9F5", "brandLabel": HANDLE}}},
        lead_silence_s=0.8,
        role_note="EXECUTIVE-SUMMARY LAW. Corrected misconception: 'finished' does not mean a Web build exists; the "
                  "claimed state is source-ready, not export-ready (README A10). 'Web' appears once before the fix."))

    # ------------------------------------------------------------------ run A: front door
    beats.append(footage_beat("B02", "PLAY", A,
        [{"start": 0.0, "end": t(a_down1), "speed": 1},
         {"start": t(a_down1 - 20), "hold": True, "crop": C["menu"]}],
        "This is the real game, recorded with Godot's Movie Maker from an isolated copy, every key sent by script. "
        "Before launch, a cut-off settings file was put in the copy's scratch save folder. The game says so in "
        "orange, falls back to the defaults, and leaves the file alone. Keyboard focus starts on Start, as the "
        "script checked; in this take, its outline only shows once a key is pressed.", 18,
        [{"at": "0.02", "event": "launch: DUSK DUEL title, orange warning, start menu (focus on Start, outline not yet drawn)"},
         {"at": "0.25", "event": "HELD FRAME, cropped: the warning and the start menu"}],
        role_note=f"Run A ticks 1-{a_down1} real speed, then a held frame (tick {a_down1 - 20}). Log: settings status "
                  f"'corrupt', notice 'settings file is not a JSON object; using defaults'; focus Start (checks A1, A2)."))

    beats.append(footage_beat("B03", "PLAY", A,
        [{"start": t(a_down1 - 10), "end": t(a_down_prop - 5), "speed": 1},
         {"start": t(a_enter1 - 15), "end": t(a_enter1 + 30), "speed": 0.25, "crop": C["menu"]},
         {"start": t(a_down_prop - 6), "hold": True, "crop": C["menu"]}],
        "Down arrow, then Enter. Difficulty goes from normal to hard, and the warning disappears: that press saved a "
        "valid file over the broken one. Enter again, and it's easy. Again, at a quarter speed: the warning goes on "
        "the same press that changes the level.", 14,
        [{"at": "0.02", "event": "Down: focus to Difficulty; Enter: Normal -> Hard, warning gone; Enter: Easy"},
         {"at": "0.35", "event": "REPLAY 1/4, cropped: the press that changes the level and clears the warning"},
         {"at": "0.75", "event": "HELD FRAME: Difficulty: Easy"}],
        role_note=f"Ticks {a_down1 - 10}-{a_down_prop - 5} real speed (Down {a_down1}, Enter {a_enter1}, Enter {a_enter2}); "
                  f"replay of {a_enter1 - 15}-{a_enter1 + 30} at 1/4. Checks A3."))

    beats.append(file_beat("B04", "The Save File, Before And After",
        "$ cat user://settings.json   # scratch APPDATA, read by the capture driver",
        ["# before run A (planted):"] + settings_lines(s_corrupt) + ["", "# after the first Enter on Difficulty:"] +
        settings_lines(s_first), 1, [0.05, 0.12, 0.3, 0.4, 0.5, 0.58, 0.64, 0.7, 0.76, 0.82],
        "Here are the bytes. Before: thirty-three characters of cut-off JSON. After one press: version one, both "
        "mutes off, difficulty hard. That's Zhaohui's save rule: a broken file is never overwritten until the "
        "player changes a setting, and the whole file is checked before anything changes.", 18,
        "RECORDED FILE · scratch user:// D:/tmp/a10-film1-appdata/take4, never the player's · capture/run-a-log.jsonl",
        "Corrupt in, valid out, on the player's press"))

    beats.append(footage_beat("B05", "PLAY", A,
        [{"start": t(a_down_prop - 5), "end": t(a_title_back + 45), "speed": 1},
         {"start": t(a_d_down + 20), "speed": 0.25}],
        "Down to Prop Room, Enter. These are the three Blender props from assignment three, in their granite room, "
        "in a 3D world of their own. Holding D orbits the camera at sixty degrees a second, so three seconds is half "
        "a turn; the A key brings it back. Escape returns to the title. It's view-only: assignment four specified no 3D "
        "collision, so there's nothing to hit. Again, at a quarter speed: the orbit.", 22,
        [{"at": "0.02", "event": "Prop Room opens: taiko, makiwara, lantern props in the granite room"},
         {"at": "0.15", "event": "D held: the camera orbits 180 degrees; A held: back 90"},
         {"at": "0.35", "event": "Esc: back to the title, focus on Prop Room"},
         {"at": "0.45", "event": "REPLAY 1/4: the orbit"}],
        role_note=f"Ticks {a_down_prop - 5}-{a_title_back + 45} real speed: Enter {a_down_prop + 45}, props {a_props}, D held "
                  f"{a_d_down}-{a_d_up} (angle 179.0 deg logged), A held 90 ticks (91.0 deg), Esc {a_esc_room}. Then "
                  f"replay from {a_d_down + 20} at 1/4. Checks A4. View-only: brief R6-1."))

    # ------------------------------------------------------------------ run A: round 1 at easy
    beats.append(footage_beat("B06", "PLAY", A,
        [{"start": t(a_title_back + 40), "end": t(a_pause - 2), "speed": 1},
         {"start": t(a_whiff - 14), "speed": 0.25, "crop": C["easy_open"]}],
        "Up to Start, Enter: round one, at easy. In the round call, F2 turns on the A.I. debug view. The opening punch "
        "is thrown from nearly two hundred pixels away: a whiff. Then the scripted player walks in, kicks and punches, "
        "and blocks every second kick Aotake starts. Again, at a quarter speed: the whiff.", 20,
        [{"at": "0.02", "event": "Up, Up, Enter: ROUND 1 - FIGHT; F2: debug text above Aotake"},
         {"at": "0.2", "event": "P1's punch from 177 px whiffs; P1 walks in; first exchanges"},
         {"at": "0.55", "event": "REPLAY 1/4, cropped: the whiff"}],
        role_note=f"Ticks {a_title_back + 40}-{a_pause - 2} real speed: Start {a_start}, intro {a_intro1}, F2 {a_f2_on}, "
                  f"fight {a_fight1}, whiff {a_whiff}, bot on {a_bot}. Replay of the whiff at 1/4."))

    beats.append(footage_beat("B07", "PLAY", A,
        [{"start": t(a_p2blocked - 16), "end": t(a_p1hit + 78), "speed": 0.25, "crop": C["easy_hits"]},
         {"start": t(a_p1hit + 78), "end": t(a_pause - 12), "speed": 0.25},
         {"start": t(a_p1hit + 2), "hold": True, "crop": C["easy_hits"]}],
        "Now the earlier layers, in play, at a quarter speed. Aotake's kick is blocked. Akaken's kick lands: four "
        "frames of hitstop, the red hurt flash from assignment five, and the spark burst from assignment six. The "
        "pale arc is assignment seven's kick, keyed in an animation clip; the lanterns flicker on their own clip, "
        "and embers drift up. All of it sits on assignment two's generated art.", 22,
        [{"at": "0.05", "event": "REPLAY 1/4, cropped: P2 kick blocked; P1 kick hits: hitstop, red hurt flash, spark, kick arc"},
         {"at": "0.4", "event": "REPLAY 1/4, full frame: lanterns flicker, embers rise; P1 punch, kicks"},
         {"at": "0.75", "event": "HELD FRAME, cropped: the hit (flash, spark, arc)"}],
        role_note=f"Replays at 1/4: ticks {a_p2blocked - 16}-{a_p1hit + 78} cropped (P2 kick blocked {a_p2blocked}, P1 kick "
                  f"hit {a_p1hit}), {a_p1hit + 78}-{a_pause - 12} full frame; then a held frame at tick {a_p1hit + 2}."))

    beats.append(footage_beat("B08", "PLAY", A,
        [{"start": t(a_p1hit + 20), "end": t(a_pause - 12), "speed": 0.25, "crop": C["easy_debug"]},
         {"start": t(a_whiff - 8), "speed": 0.25, "crop": C["easy_debug"]}],
        "Above Aotake: the state and the rule that chose it, then ticks to the next decision, and the kick cooldown. "
        "This is the state machine from assignment nine, with easy's numbers from Zhaohui's table: a decision every "
        "fourteen ticks, a kick cooldown of eighteen, and a twenty-five percent block chance. Watch next count down from "
        "thirteen.", 18,
        [{"at": "0.05", "event": "REPLAY 1/4, cropped: debug text 'APPROACH 3 buffer...', 'next 13 cd 0'; counting down"}],
        role_note=f"Replays at 1/4, cropped on Aotake's debug text: ticks {a_p1hit + 20}-{a_pause - 12}, then from {a_whiff - 8} (an earlier stretch, replayed). Easy: block 0.25, kick 0.35, "
                  f"cooldown 18, decision 14 (cpu_fsm.gd LEVELS; brief Revisions 2-3)."))

    beats.append(footage_beat("B09", "PLAY", A,
        [{"start": t(a_pause - 20), "end": t(a_resume + 40), "speed": 1},
         {"start": t(a_pause + 60), "hold": True, "crop": C["pause"]}],
        "Escape. The fight freezes and the pause menu opens with focus on Resume: Resume, Quit to Title, Quit. For two "
        "and a half seconds the computer makes no decision and nobody's health changes. Enter on Resume, and the "
        "round carries on from the same tick.", 14,
        [{"at": "0.02", "event": "Esc: PAUSED, pause menu, Resume focused; Enter: the fight resumes"},
         {"at": "0.5", "event": "HELD FRAME, cropped: the pause menu"}],
        role_note=f"Ticks {a_pause - 20}-{a_resume + 40} real speed: Esc {a_pause}, Enter {a_resume}. Driver checks: paused, "
                  f"menu shown, Resume focused, CPU reads unchanged while paused (PAUSE)."))

    beats.append(footage_beat("B10", "PLAY", A,
        [{"start": t(a_resume + 40), "end": t(a_ko - 420), "speed": 1}],
        "The round goes on at real speed. Hits, blocks, a couple of whiffs from just out of reach, and Aotake's kicks "
        "landing on the turns the script doesn't block. None of this is a person playing: the script reads the "
        "distance and presses keys.", 15,
        [{"at": "0.02", "event": "real-speed exchange: hits, blocks, whiffs; HP bars fall"}],
        role_note=f"Ticks {a_resume + 40}-{a_ko - 420} real speed; the last segment runs on until the narration ends."))

    gstart = a_ko - 300
    beats.append(footage_beat("B11", "GAME AUDIO", A,
        [{"start": t(gstart), "end": t(a_result1 + 60), "speed": 1}],
        "", 0,
        [{"at": "0.0", "event": "label: the game's own sound, no narration"},
         {"at": "0.5", "event": "final hits; K.O. sound; music stops; AKAKEN WINS"}],
        label="GAME AUDIO, NO NARRATION · SCRIPTED-INPUT CAPTURE · Godot 4.7.2 · copy of f08a0bf · not a playtest · run A",
        role_note=f"The game's own sound (Movie Maker records the game's mix in the AVI), unnarrated, for the A2 art and "
                  f"sound in context: ticks {gstart}-{a_result1 + 60}, K.O. at {a_ko}, result {a_result1}. audio_file is "
                  f"that interval of the capture's audio, 20 ms fades at the cuts, nothing else (as in the first film, B13).",
        audio_file=f"audio/B11-game.wav", actual_duration_s=round(t(a_result1 + 60) - t(gstart), 3)))
    beats[-1]["shot"]["game_audio"] = True

    beats.append(footage_beat("B12", "PLAY", A,
        [{"start": t(a_result1 + 50), "end": t(a_f2_off + 20), "speed": 1},
         {"start": t(a_ko - 4), "speed": 0.25, "crop": C["ko"]}],
        f"Completion. Akaken wins with forty-four health; Aotake is on zero. K.O., then the result screen, with Enter "
        f"for a rematch. F2 turns the debug view off. Again, at a quarter speed: the final kick.", 12,
        [{"at": "0.02", "event": "result screen: AKAKEN WINS, 'Enter: rematch  Esc: quit'; F2: debug view off"},
         {"at": "0.4", "event": "REPLAY 1/4, cropped: the final kick, K.O."}],
        role_note=f"Ticks {a_result1 + 50}-{a_f2_off + 20} real speed; replay of the K.O. ({a_ko}) at 1/4. "
                  f"Round over: winner P1, P1 {ko_a['p1_hp']} HP, P2 {ko_a['p2_hp']} (check A6)."))

    beats.append(footage_beat("B13", "PLAY", A,
        [{"start": t(a_f2_off + 20), "end": t(a_last) - 0.05, "speed": 1},
         {"start": t(a_quit - 6), "hold": True, "crop": C["title_end"]}],
        "Enter: a rematch, round two, both back at full health. Escape in the round call, down to Quit to Title. On "
        "the title, Difficulty: easy, normal, hard. The M key mutes the music, and the title says so. Down twice to Quit, "
        "Enter, and the game closes itself. Every change was saved the moment it was made.", 18,
        [{"at": "0.02", "event": "Enter: ROUND 2; Esc: pause menu; Down, Enter: Quit to Title"},
         {"at": "0.4", "event": "Difficulty: Easy -> Normal -> Hard; M: 'music off (M)'; Down, Down: Quit; Enter"},
         {"at": "0.8", "event": "HELD FRAME: the last title frame before Quit"}],
        role_note=f"Ticks {a_f2_off + 20}-{a_last} real speed: rematch {a_rematch}, Esc {a_esc_call}, Quit to Title "
                  f"{a_to_title}, M {a_m}, Quit {a_quit}; the movie ends when the game quits. Checks A7-A9."))

    beats.append(file_beat("B14", "Between The Two Runs",
        "$ cat user://settings.json   # after run A, before the second run",
        settings_lines(s_between), 2, [0.08, 0.2, 0.35, 0.5, 0.65, 0.78],
        "Between the two runs the scratch file reads: version one, music muted, effects on, difficulty hard. Same "
        "folder for both runs. The player's real save folder was never used, and its bytes were the same before and "
        "after the build.", 14,
        "RECORDED FILE · capture/settings-1-after-run-a.json (copied from the scratch user:// after run A exited 0)",
        "Saved: music off, hard"))

    # ------------------------------------------------------------------ run B: restart, hard, loss, rematch
    beats.append(footage_beat("B15", "PLAY", B,
        [{"start": 0.0, "end": t(b_start - 5), "speed": 1},
         {"start": t(b_start - 30), "hold": True, "crop": C["title_b"]}],
        "The second run: a fresh process on the same save folder. The title says music off, and Difficulty reads hard. No "
        "warning this time: the file was valid.", 10,
        [{"at": "0.02", "event": "relaunch: title with 'music off (M)' and 'Difficulty: Hard', no warning"},
         {"at": "0.4", "event": "HELD FRAME, cropped: music off, Difficulty: Hard"}],
        role_note=f"Run B ticks 1-{b_start - 5} real speed, then a held frame. Checks B1 (status ok, Music muted, hard)."))

    beats.append(footage_beat("B16", "PLAY", B,
        [{"start": t(b_start - 5), "end": t(b_start + 150), "speed": 1},
         {"start": t(b_ko - 480), "end": t(b_result1 + 20), "speed": 1},
         {"start": t(b_fight1 + 70), "speed": 0.25, "crop": C["hard_debug"]}],
        "Start, at hard. Same scripted player, same rules for it. Now decisions come every seven ticks, the kick "
        "cooldown starts at eight, and Aotake blocks far more. Akaken's health drains, and this time he loses: zero "
        "against fifty. K.O., Aotake wins. Again, at a quarter speed: hard's debug text.", 20,
        [{"at": "0.02", "event": "Enter: ROUND 1 at hard; F2; the round call"},
         {"at": "0.17", "event": "CUT to the last 8 s of the round: P1 HP falls; K.O.; AOTAKE WINS"},
         {"at": "0.6", "event": "REPLAY 1/4, cropped: debug text at hard, next from 6, cd 8"}],
        role_note=f"Run B ticks {b_start - 5}-{b_start + 150} and {b_ko - 480}-{b_result1 + 20} real speed (one cut, nothing retimed): Start {b_start}, F2 {b_f2_on}, fight {b_fight1}, "
                  f"K.O. {b_ko} (P1 {ko_b['p1_hp']}, P2 {ko_b['p2_hp']}), result {b_result1}. Check B3."))

    beats.append(figure_beat("B17", "PLAY", "fig_levels.png", "Easy And Hard, Same Script",
        "HELD FRAMES · capture/run-a.avi (easy) · capture/run-b.avi (hard) · values: CHANGE-BRIEF.md Revisions 2-3",
        "one frame of each take, cropped; one round each",
        cards4(("Easy", "every 14 ticks · cd 18"), ("Hard", "every 7 ticks · cd 8"),
               ("Same script", f"won {ko_a['p1_hp']}–0 · lost 0–{ko_b['p2_hp']}"), ("Not shown", "fair · fun")),
        [(0.05, 0), (0.25, 1), (0.48, 2), (0.75, 3)],
        "Side by side: easy above, hard below. The same script won at easy with forty-four health left, and lost at "
        "hard, with Aotake on fifty. That's one round each, from a scripted player: it shows the levels behave "
        "differently, not that they're fair. Zhaohui's own play called hard clearly harder.", 18,
        "Sources: capture/run-a-log.jsonl, run-b-log.jsonl (round_over, decisions); godot/fighter/cpu_fsm.gd LEVELS; "
        "TEST-REPORT.md A10 HUMAN CHECK (2026-12-17)",
        show4("two held frames and the level facts", ["Easy", "Hard", "Same script", "Not shown"])))

    beats.append(footage_beat("B18", "PLAY", B,
        [{"start": t(b_rematch - 20), "end": t(b_last) - 0.05, "speed": 1},
         {"start": t(b_quit - 6), "hold": True, "crop": C["pause_b"]}],
        "Losing doesn't end it. Enter: a rematch at hard, both back at full health, and the fight is on again. Escape, "
        "down twice to the pause menu's Quit, and the take ends.", 10,
        [{"at": "0.02", "event": "Enter: ROUND 2 at hard; fighting; Esc: pause menu; Down, Down: Quit"},
         {"at": "0.8", "event": "HELD FRAME: the pause menu with Quit focused"}],
        role_note=f"Run B ticks {b_rematch - 20}-{b_last} real speed: rematch {b_rematch}, fight {b_fight2}, Esc {b_esc}, "
                  f"Quit {b_quit}. Checks B4, B5 (file unchanged by run B)."))

    # ------------------------------------------------------------------ close
    beats.append(figure_beat("B19", "CHECK", "fig_checks.png", "What The Checks Prove",
        "HEADLESS · TEST-REPORT.md A10, 'Every check' (clean clone, run 8a) · human checks quoted as given",
        "every new A10 suite, plus the known failure",
        cards4(("Menus", "26 / 0"), ("Saves", "40 / 0"), ("Levels, pause", "25 / 0 · 40 / 0"),
               ("Zhaohui", "“hard版明显难”")),
        [(0.05, 0), (0.22, 1), (0.45, 2), (0.75, 3)],
        "What do the checks prove? In a clean clone: the menus, twenty-six checks; saved settings, forty, across "
        "missing, corrupt, newer and unwritable files; the levels, twenty-five; the pause audit, forty; the prop room, "
        "eighteen. One known failure: the chatter check from assignment nine, accepted by Zhaohui. And Zhaohui's own "
        "play, on December seventeenth: none of these had a problem; hard is clearly harder.", 26,
        "Source: TEST-REPORT.md A10 ('Every check, with its time modes'; 'HUMAN CHECK', Zhaohui, 2026-12-17: "
        "“这些都没有问题，hard版明显难”)",
        show4("suite results", ["Menus", "Saves", "Levels, pause", "Zhaohui"])))

    beats.append(beat("B20", "VERDICT",
        "Verdict. Seen working in this film: the menus by keyboard, the broken file recovered, three levels, the prop "
        "room, pause, a win, a loss, a rematch, and settings that survive a restart. Defects: the debug text has no "
        "clamp at the arena walls, and the chatter check still fails. Untested: the Web. No build exists, so it's "
        "source-ready, not export-ready. Unsettled: whether it's fair, or fun. Zhaohui made the design decisions and "
        "played it; Claude Code built, checked and filmed it. Next step: download the templates, and play it in a "
        "browser.", 40,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "artifact-lines",
         "show": [{"at": "0.05", "event": "verdict page opens"}, {"at": "0.1", "event": "line 1: seen working"},
                  {"at": "0.35", "event": "line 2: defects"}, {"at": "0.5", "event": "line 3: untested, unsettled"},
                  {"at": "0.7", "event": "line 4: who did what"}, {"at": "0.88", "event": "line 5: source, next step"}],
         "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
             "artifactTitle": "Verdict", "artifactHeading": "Finished on the desktop", "brandLabel": HANDLE,
             "artifactLines": [
                 "Seen working: keyboard menus, broken file recovered, 3 levels, prop room, pause, win, loss, rematch, restart.",
                 "Defects: debug text unclamped at the walls (A9, unfixed); test_ai_chatter C3 fails (A9 N32, accepted).",
                 "Untested: Web (no templates, no build): source-ready, not export-ready. Unsettled: fair, fun (GDD A-05).",
                 "Zhaohui: every design decision, the human checks. Claude Code: built, tested, captured, this film.",
                 f"Shown: godot/ {SOURCE_REV}, scripted input. Next: download the templates; play it in a browser."]}}},
        role_note="Verdict -> Your Turn -> outro (walker mode)."))

    beats.append(beat("B21", "HANDOFF",
        "Your turn. Paste this: Please use Walker to add one saved setting to my game. Before any code, write the save "
        "rules into the brief: the file format, what a corrupt or a newer file does, and when the file may be "
        "overwritten. Then build it with a test for each bad file, and let me relaunch the game to check it survives. "
        "Writing the bad-file cases first is what made this one hold up. Watch whether Claude asks you to decide them, "
        "or decides them for you. This was Liam, in for Bear.", 26,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "type-on",
         "show": [{"at": "0.05", "event": "composer opens with greeting 'Your turn.'"},
                  {"at": "0.2", "event": "the prompt types in"}, {"at": "0.6", "event": "send button arms"},
                  {"at": "0.75", "event": "three RESULT lines land"}],
         "remotion": {"pattern": "ClaudeComposerAsk", "props": {
             "greeting": "Your turn.", "topic": "WALKER · ONE SAVED SETTING", "segment": "One Saved Setting",
             "command": "Please use Walker to add one saved setting to my game. Before any code, write the save rules "
                        "into the brief: the file format, what a corrupt or a newer file does, and when the file may be "
                        "overwritten. Then build it with a test for each bad file, and let me relaunch the game to check "
                        "it survives.",
             "runningText": "paste this into Claude…", "folderLabel": HANDLE,
             "modelLabel": "Claude", "effortLabel": "High",
             "output": ["Save rules in the brief first.", "A test for each bad file.",
                        "Your own relaunch."], "animateTyping": True}}}))

    beats.append(beat("B22", "OUTRO", f"{TITLE}. At Nik Bear Brown.", 5,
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
        if b.get("audio_file", "").startswith("mp3/"):
            m = measured(b["beat_id"])
            if m:
                b["actual_duration_s"] = round(m, 2)
    sheet = {"metadata": {
        "title": TITLE, "slug": SLUG,
        "topic": "Dusk Duel, the finished A10 game, played from launch by scripted input: menus, saves, levels, prop room, "
                 "pause, win, loss, rematch, restart",
        "kind": "godot-waikthrough", "mode": "walker", "brand": "claude-liam", "channel": HANDLE,
        "channel_title": "Nik Bear Brown", "folderLabel": HANDLE, "persona": "Liam", "presenter": "Liam",
        "in_for_bear": True, "greeting": "Hola, Liam",
        "greeting_note": "hello lexicon: Hola (Spanish), as in the A9 reel.",
        "tts_respelling": "Narration respells Zhaohui Li as Jow-hway Lee, Akaken and Aotake phonetically for Kokoro "
                          "(checked with faster-whisper base.en). On-screen text always uses the real spellings.",
        "audience": "practitioners and makers following the channel's Claude workflows",
        "register": "Teardown", "engine": "kokoro", "voice": "am_onyx", "voice_kokoro": "am_onyx",
        "palette": "claude", "aspect_ratio": "16:9", "fps": 30, "captions": False,
        "segments": {"Opening": ["B00", "B01"],
                     "Play": [f"B{i:02d}" for i in range(2, 19)],
                     "Close": ["B19", "B20", "B21", "B22"]},
        "game": {"name": PROJECT, "author": "Zhaohui Li", "source_revision": SOURCE_REV,
                 "source_revision_full": "f08a0bf02ed50694c4173341f2f7a25ed2288efd",
                 "game_code_unchanged_since": "1187550 (run 7)",
                 "godot": "4.7.2.stable.official.ed1daf0bf", "project": "godot/project.godot",
                 "renderer": "gl_compatibility"},
        "note": "Engine footage: two real Movie Maker takes of an isolated copy (capture/game), keys sent by a scripted "
                "driver (labelled); P2 is the game's own CpuFsm. Replays are labelled 1/4 speed (frames held, none "
                "added); held frames are labelled. B11 carries the take's own sound with no narration. File cards quote "
                "the scratch settings.json bytes recorded during the takes."},
        "beats": beats}
    (REEL / "beat_sheet.json").write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"wrote {len(beats)} beats; words: " +
          ", ".join(f"{b['beat_id']}:{len(b['narration_text'].split())}" for b in beats))
    print("total words", sum(len(b['narration_text'].split()) for b in beats))


if __name__ == "__main__":
    build()
