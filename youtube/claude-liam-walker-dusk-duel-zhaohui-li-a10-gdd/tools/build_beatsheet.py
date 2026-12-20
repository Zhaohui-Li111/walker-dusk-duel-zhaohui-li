#!/usr/bin/env python3
"""Write beat_sheet.json and gdd-evidence.json's excerpt list for "Dusk Duel, Specified" (godot-gdd, walker mode).

Adapted from film 1's tools/build_beatsheet.py (helpers beat/footage_beat/figure_beat/file_beat).
Spine: B00 ask (reconstructed) -> B01 hesitant writer -> GDD walk (B02-B15) -> pitch ledger (B16-B17) -> technique
(B18-B22) -> saves (B23-B25) -> export (B26-B27) -> capacities + verdict (B28-B29) -> Your Turn (B30) -> outro (B31).
Footage: film 1's take-4 AVIs, copied byte for byte into capture/ (hashes in CAPTURE-REUSE.md); times come from the
take's own driver log by event (tools/events.py). Every GDD excerpt is cut from GDD.md by line number here, so the
on-screen text and the ledger are the same bytes.
"""
import base64
import json
import pathlib
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from events import EV, tk, t  # noqa: E402

REEL = pathlib.Path(__file__).resolve().parent.parent
REPO = REEL.parent.parent
SLUG = REEL.name
TITLE = "Dusk Duel, Specified"
HANDLE = "@NikBearBrown"
GDD_PATH = REPO / "GDD.md"
GDD = GDD_PATH.read_text(encoding="utf-8").splitlines()
FIG = REEL / "figures"
OLD = json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8")) if (REEL / "beat_sheet.json").exists() else None
CROPS = json.loads((REEL / "tools" / "crops.json").read_text(encoding="utf-8"))
LAB = "SCRIPTED-INPUT CAPTURE · film 1, take 4 · Godot 4.7.2 · copy of f08a0bf · not a playtest"
EXCERPTS = []


def lab(run, extra):
    return f"{LAB} · run {run.upper()} · {extra}"


def ex(bid, a, b):
    text = "\n".join(GDD[a - 1:b])
    EXCERPTS.append({"beat_id": bid, "start_line": a, "end_line": b, "text": text})
    return text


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
        return "MISSING:" + path.name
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


def footage(bid, run, segments, narration, est, show, label, status, act="BODY", **extra):
    shot = {"type": "VIDEO", "class": "SHOW", "source": "capture", "motion": "none", "capture": f"run-{run}",
            "capture_file": f"capture/run-{run}.avi", "segments": segments, "show": show,
            "label": label, "evidence_media": f"media/{bid}.mp4"}
    return beat(bid, act, narration, est, shot, design_status=status, **extra)


def cues(d, fracs):
    return [{"at": round(f * d, 2), "card": i} for i, f in enumerate(fracs)]


def board(bid, title, section, lines, status, label, cards, fracs, narration, est, source, dstatus,
          layout="cards", image=None, act="BODY"):
    d = dur(bid, est)
    props = {"title": title, "section": section, "excerpt": ex(bid, *lines), "source": source,
             "status": status, "visualLabel": label, "layout": layout,
             "cards": [{"label": a, "text": b} for a, b in cards], "cues": cues(d, fracs),
             "durationSeconds": round(d + 0.2, 2)}
    if image:
        img = FIG / image if (FIG / image).exists() else REEL / "evidence" / "images" / image   # repository images
        props["image"] = data_uri(img)
    show = [{"at": "0.0", "event": f"GodotDesignBoard: exact GDD excerpt, lines {lines[0]}-{lines[1]}, at left; "
                                   f"status banner '{status}'" + (f"; diagram {image}" if image else "")}]
    show += [{"at": f"{f:.2f}", "event": f"card '{a}' lights as it is spoken"} for f, (a, _) in zip(fracs, cards)]
    shot = {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "card-cues", "show": show,
            "remotion": {"pattern": "GodotDesignBoard", "props": props}}
    if image:
        shot["figure"] = f"figures/{image}" if (FIG / image).exists() else f"evidence/images/{image}"
    return beat(bid, act, narration, est, shot, design_status=dstatus)


def figure(bid, title, image, status, label, cards, fracs, narration, est, source, dstatus, act="BODY"):
    d = dur(bid, est)
    props = {"title": title, "status": status, "image": data_uri(FIG / image), "imageLabel": label,
             "source": source, "cards": [{"label": a, "text": b} for a, b in cards], "cues": cues(d, fracs),
             "durationSeconds": round(d + 0.2, 2)}
    show = [{"at": "0.0", "event": f"GodotDesignFigure: {image} with banner '{status}'"}]
    show += [{"at": f"{f:.2f}", "event": f"card '{a}' lights"} for f, (a, _) in zip(fracs, cards)]
    shot = {"type": "STILL", "class": "SHOW", "source": "remotion", "motion": "card-cues", "show": show,
            "remotion": {"pattern": "GodotDesignFigure", "props": props}, "figure": f"figures/{image}"}
    return beat(bid, act, narration, est, shot, design_status=dstatus)


def terminal(bid, title, command, lines, selected, fracs, narration, est, source, spark, dstatus):
    d = dur(bid, est)
    shot = {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "line-reveal",
            "show": [{"at": f"{f:.2f}", "event": f"output line {i} reveals"} for i, f in enumerate(fracs)],
            "remotion": {"pattern": "WalkerGodotSetup", "props": {
                "mode": "terminal", "title": title, "command": command, "lines": lines, "selected": selected,
                "cueSeconds": [round(f * d, 2) for f in fracs], "source": source, "sparkLine": spark,
                "durationSeconds": round(d + 0.2, 2)}}}
    return beat(bid, "BODY", narration, est, shot, design_status=dstatus)


def cmd_out(cmd):
    """Run a read-only command on the reel's evidence copies; return its stdout lines (shown as recorded output)."""
    r = subprocess.run(["C:/Program Files/Git/usr/bin/bash.exe", "-c", cmd], cwd=REEL / "evidence", capture_output=True, text=True, encoding="utf-8")
    return r.stdout.rstrip("\n").split("\n")


def build():
    A, B = "a", "b"
    C = CROPS
    a_down1 = tk(A, "input", key="Down", down=True)
    a_enter1 = tk(A, "input", key="Enter", down=True)
    a_down_prop = tk(A, "input", label_has="focus to Prop Room")
    a_fight1 = tk(A, "phase", phase="fight")
    a_whiff = tk(A, "attack", result="whiff")
    a_bot = tk(A, "bot")
    a_pause = tk(A, "input", label_has="Esc: pause", down=True)
    a_resume = tk(A, "input", label_has="Enter: Resume", down=True)
    a_ko = tk(A, "round_over")
    a_result1 = tk(A, "phase", phase="result")
    a_rematch = tk(A, "input", label_has="Enter: rematch", down=True)
    a_p1hit = tk(A, "attack", after=a_bot, by="P1", result="hit")
    a_p2blocked = tk(A, "attack", after=a_bot, by="P2", result="blocked")
    b_start = tk(B, "input", label_has="Enter: Start", down=True)
    b_fight1 = tk(B, "phase", phase="fight")
    b_rematch = tk(B, "input", label_has="Enter: rematch", down=True)
    b_esc = tk(B, "input", label_has="Esc: pause", down=True, after=b_rematch)
    ko_a = next(d for d in EV[A] if d["event"] == "round_over")
    ko_b = next(d for d in EV[B] if d["event"] == "round_over")
    assert (ko_a["p1_hp"], ko_a["p2_hp"], ko_b["p1_hp"], ko_b["p2_hp"]) == (44, 0, 0, 50)

    beats = []
    # ------------------------------------------------------------------ walker opening
    beats.append(beat("B00", "ASK",
        "Ciao, this is Liam, in for Bear. Zhaohui Lee's Dusk Duel is a one-on-one martial-arts duel at dusk. The "
        "first film played the finished game. This one reads its design document, section by section, against that "
        "game, and keeps four labels apart: proposed, implemented, tested, and human decision pending. The ask on "
        "screen is a reconstruction, for illustration.", 22,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "type-on",
         "show": [{"at": "0.02", "event": "composer card fades in on the cream page"},
                  {"at": "0.12", "event": "greeting 'Ciao, Liam' above the composer"},
                  {"at": "0.3", "event": "the reconstructed Walker ask types in"},
                  {"at": "0.66", "event": "send button arms terracotta"},
                  {"at": "0.78", "event": "three RESULT lines land beneath the card"}],
         "remotion": {"pattern": "ClaudeComposerAsk", "props": {
             "greeting": "Ciao, Liam", "topic": "WALKER · GAME DESIGN DOCUMENT", "segment": TITLE,
             "command": "Please use Walker to convert my game design document about Dusk Duel, a one-on-one "
                        "martial-arts duel at dusk against a CPU opponent run by a state machine, into a film that "
                        "walks every section against the finished game and keeps proposed, implemented, tested and "
                        "human decision pending apart.",
             "runningText": "illustrative reconstruction · not a prompt Zhaohui typed",
             "folderLabel": HANDLE, "modelLabel": "Claude", "effortLabel": "High",
             "output": ["11 top-level GDD sections, each mapped to a beat.",
                        "37 features: 24 tested, 4 implemented, 7 proposed, 2 pending.",
                        "4 human gates: pending, unsigned."]}}},
        role_note="COLD OPEN LAW, walker B00. ILLUSTRATIVE RECONSTRUCTION: Zhaohui did not type this prompt; the film "
                  "was requested in a chat session. RESULT lines: GDD.md A.1 totals (lines 383-385), A.2 (all four "
                  "gates pending)."))

    beats.append(beat("B01", "BLUF",
        "Dusk Duel is built, and most of it is tested. Seven features are still only proposed. Passing tests check "
        "the design; they don't approve it. So we go back to the design document, and read it against the game.", 11,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "type-on-correct",
         "show": [{"at": "0.0", "event": "cream page; typing begins during the lead silence"},
                  {"at": "0.3", "event": "'Passing tests approve the design.' types, then pauses"},
                  {"at": "0.5", "event": "'approve' struck through in terracotta"},
                  {"at": "0.6", "event": "'check' types in its place"},
                  {"at": "0.85", "event": "corrected overview settles before the cut"}],
         "remotion": {"pattern": "BrutalistHesitantWriter", "props": {
             "contextTitle": "BLUF",
             "text": "Dusk Duel is built, mostly tested.\nSeven features are still proposed.\n"
                     "Passing tests approve the design.\nSo: back to the GDD.",
             "triggerWords": "approve", "replacementWords": "check",
             "fontSize": 72, "lineSpacing": 2.2, "align": "center", "seed": "7270-a10-gdd",
             "mistakeRate": 0, "hesitateWithin": 0, "hesitateBetween": 0, "charMs": 8,
             "ink": "#3D3929", "accent": "#D97757", "bg": "#FAF9F5", "brandLabel": HANDLE}}},
        lead_silence_s=0.8,
        role_note="EXECUTIVE-SUMMARY LAW. Corrected misconception: a passing test is an approval. Final line reads "
                  "'Passing tests check the design.' (GDD A.1 label 'human decision pending': 'Automated checks cannot "
                  "close it')."))

    # ------------------------------------------------------------------ Part 1: the GDD, section by section
    beats.append(board("B02", "Four Labels, Kept Apart", "Appendix A — A10 feature status · A.1", (383, 385),
        "COMPARISON · 37 features, each counted once by its first label",
        "Appendix A, added by Claude Code, run 8b, 2026-12-17; sections 1–10 are version 1 (2026-10-22)",
        [("tested · 24", "a named check exercises it, with its result"),
         ("implemented · 4", "in the game; no automated check"),
         ("proposed · 7", "written down; not in the game"),
         ("human decision pending · 2", "only a person can settle it")],
        [0.22, 0.4, 0.55, 0.7],
        "The document is version one, from October twenty-second. On December seventeenth Claude Code added an "
        "appendix that labels thirty-seven features. Twenty-four are tested: a named check exercises them. Four are "
        "implemented, with no check. Seven are only proposed. And two can only be settled by a person. A feature can "
        "be tested and still carry a pending human decision.", 24,
        "Verbatim: GDD.md lines 383-385 (Appendix A.1, Totals) · labels: GDD.md lines 326-331", "comparison"))

    beats.append(board("B03", "One Promise, Four Pillars", "§1 Title · §2 Concept", (25, 28),
        "COMPARISON · each pillar against its evidence (A.1)",
        "Pillars from §2 (lines 40-45), labelled from Appendix A.1",
        [("Every hit is felt", "tested: P-02, C-07 · reads distinct? pending, P-06"),
         ("Read the opponent", "fair, readable, fun: human decision pending, A-05"),
         ("Dusk ritual", "music stops at K.O.: tested, P-04"),
         ("One more round", "rematch on one key, no menu: tested, G-04")],
        [0.3, 0.48, 0.62, 0.74],
        "Section one is the name: Dusk Duel. Section two is the promise: read your opponent, and decide when to "
        "strike, block or back off; button mashing doesn't win. Four pillars hold it up. The felt hit, the music "
        "stopping at the knockout, and the one-key rematch all have checks behind them. Read the opponent is a "
        "feeling, and no test can sign it.", 24,
        "Verbatim: GDD.md lines 25-28 (§2 Concept) · labels: GDD.md A.1 rows P-02, C-07, P-06, A-05, P-04, G-04",
        "comparison"))

    beats.append(footage("B04", A,
        [{"start": t(a_fight1 - 14), "end": t(a_pause - 12), "speed": 1},
         {"start": t(a_resume + 40), "end": t(a_ko - 420), "speed": 1},
         {"start": t(a_whiff - 14), "speed": 0.25, "crop": C["easy_open"]}],
        "Here's section two's core loop in the game, played by a script: step in, choose punch, kick or block, see "
        "the result, reset the spacing. Aotake is set to easy. Then, again at a quarter speed: the opening punch, thrown "
        "from almost two hundred pixels away, whiffs. Only active frames, in range, can land. This is a capture, "
        "not a playtest.", 20,
        [{"at": "0.02", "event": "ROUND 1 at easy, real speed: walk-ins, hits, blocks"},
         {"at": "0.3", "event": "CUT (after the pause, not shown here): more real-speed exchanges"},
         {"at": "0.55", "event": "REPLAY 1/4, cropped: P1's punch from 177.5 px whiffs"}],
        lab(A, "GDD §2 core loop"), "observed",
        role_note=f"Run A ticks {a_fight1 - 14}-{a_pause - 12} and {a_resume + 40}-{a_ko - 420} real speed (one cut over "
                  f"the pause, shown in B22), replay of the whiff ({a_whiff}, gap 177.5 px in the log) at 1/4."))

    beats.append(board("B05", "From Pillar To Test", "§7.2 Decision rules (hitstun)", (152, 153),
        "TESTED · one causal chain, experience to acceptance test",
        "Player experience: “Every hit is felt” (pillar, §2, line 42)",
        [("Rule", "4-frame hitstop, then 18 frames of hitstun, pushed away"),
         ("System owner", "main.gd skips the step in hitstop; fighter.gd's hurt state"),
         ("Visible feedback", "the freeze, the red hurt flash, the white spark"),
         ("Acceptance test", "test_hurt_pushes_away_from_attacker; hitstop in test_hit_spark_state")],
        [0.2, 0.4, 0.62, 0.8],
        "Here's the chain the document implies. The experience: every hit is felt. The rule: a clean hit freezes "
        "both fighters for four frames, then stuns the victim and pushes them away. The owner: main dot G D skips "
        "the fight step during hitstop, and the fighter's hurt state does the push. The feedback is what you see. "
        "And the acceptance test is named: the push and the hitstop hold are both checked.", 24,
        "Verbatim: GDD.md lines 152-153 · owner: CLAUDE.md 'State machine' (main.gd:56-62) · tests: GDD.md A.1 C-07",
        "observed", layout="flow"))

    beats.append(footage("B06", A,
        [{"start": t(a_p2blocked - 16), "end": t(a_p1hit + 78), "speed": 0.25, "crop": C["easy_hits"]},
         {"start": t(a_p1hit + 78), "end": t(a_pause - 12), "speed": 0.25},
         {"start": t(a_p1hit + 2), "hold": True, "crop": C["easy_hits"]}],
        "At a quarter speed: Aotake's kick is blocked, then Akaken's kick lands. The freeze, the red hurt flash, the "
        "white spark. Version one listed the effects as drawn in code. The appendix records that the build has since "
        "added assignment five's flash shader, assignment six's particles and assignment seven's clips. It records "
        "the change; it doesn't rewrite section four.", 22,
        [{"at": "0.05", "event": "REPLAY 1/4, cropped: P2 kick blocked; P1 kick hits: freeze, red flash, white spark"},
         {"at": "0.45", "event": "REPLAY 1/4, full frame: lanterns, embers, more exchanges"},
         {"at": "0.75", "event": "HELD FRAME, cropped: the hit"}],
        lab(A, "GDD §7.2 hitstun, §4 effects"), "observed",
        role_note=f"Replays at 1/4: ticks {a_p2blocked - 16}-{a_p1hit + 78} cropped (P2 blocked {a_p2blocked}, P1 kick hit "
                  f"{a_p1hit}), {a_p1hit + 78}-{a_pause - 12} full; held frame at {a_p1hit + 2}. Colours checked on stills "
                  f"(_qc/probe/hit_1139.png: red flash, white spark). A.4 row 'effects drawn in code'."))

    beats.append(board("B07", "The Kick: Version 1 And The Build", "§7.2 Kick, version 1", (144, 144),
        "COMPARISON · version 1 text kept; build measured (A.4)",
        "Diagram from the numbers in §7.2 and A.4 · one square = one frame at 60 Hz",
        [("Version 1", "startup 7 · active 5 · recovery 16"),
         ("Build, since A7", "frames 0–7 · 8–12 · 13–27 = 8 · 5 · 15")],
        [0.15, 0.4],
        "Section seven's table gives the kick seven frames of startup, five active, and sixteen of recovery. The "
        "code, read back since assignment seven, runs frames zero to seven, eight to twelve, thirteen to "
        "twenty-seven: eight, five, fifteen. Both add up to twenty-eight, so a whiffed kick costs the same. The "
        "appendix reports the gap and leaves the text alone. Which numbers belong in the document is Zhaohui's call.",
        24,
        "Verbatim: GDD.md line 144 · build: GDD.md line 439 (A.4) and A.1 C-04 (test_kick_readback, test_anim_states, "
        "test_kick_edges)", "comparison", layout="image", image="fig_kick.png"))

    beats.append(footage("B08", A,
        [{"start": 0.0, "end": t(a_enter1 + 40), "speed": 1},
         {"start": t(a_ko - 40), "end": t(a_rematch + 30), "speed": 1},
         {"start": t(a_rematch + 30), "end": t(EV[A][-1]["tick"]) - 0.1, "speed": 1},
         {"start": t(EV[A][-1]["tick"] - 12), "hold": True, "crop": C["title_end"]}],
        "Section three draws the flow: title, round call, fight, knockout, result, and a rematch on Enter. Version "
        "one started from the title with Enter; the build adds a start menu with keyboard focus, a change the "
        "appendix lists. After the knockout, the rematch still needs no menu, so the pillar holds. Escape in a round "
        "opens the pause menu, with Quit to Title. Modes, ladders and best of three stay proposed.", 22,
        [{"at": "0.02", "event": "title with the start menu; Down, Enter: Difficulty changes"},
         {"at": "0.2", "event": "CUT: K.O., AKAKEN WINS, Enter: ROUND 2 at full health"},
         {"at": "0.55", "event": "Esc in the round call: pause menu, Quit to Title; Difficulty; M; Quit"},
         {"at": "0.9", "event": "HELD FRAME: the last title frame before the game quits"}],
        lab(A, "GDD §3 game flow, §7.5"), "observed",
        role_note=f"Run A ticks 0-{a_enter1 + 40}, then {a_ko - 40}-{a_rematch + 30} and on (one cut), real speed. "
                  f"A.4 rows on the start menu and Esc; X-01 proposed."))

    beats.append(board("B09", "Two Silhouettes, One Skeleton", "§5 Main Character(s) · §8 Graphics and Styling",
        (98, 100), "IMPLEMENTED AND TESTED · readability: human decision pending (P-06)",
        "MOCK-UP · design/character/silhouette.png (drawn by tools/, not generated; A.3)",
        [("Built", "one static image per state, facing the opponent: tested, P-01"),
         ("Art", "generated with SDXL + ControlNet; provenance in A.3")],
        [0.35, 0.62],
        "Sections five and eight are the look. Two silhouettes that can't be confused: a short brawler with a "
        "topknot, a tall kicker under a straw hat, warm against cool, every pose on one skeleton. That's built, and "
        "a test checks every state has its art. The art itself is generated, and the appendix lists where each "
        "image came from. Whether it reads clearly is still a judgment for Zhaohui.", 24,
        "Verbatim: GDD.md lines 98-100 · GDD.md A.1 P-01, P-06; A.3 art provenance", "comparison",
        layout="image", image="silhouette.png"))
    # Gate V (2026-12-19): the toolkit board mats a repository image on #e7e6dc, 28 from the page plate, so
    # compression decides whether the mat counts as ink. Text contrast is measured where the text is;
    # every region must pass. The image itself is the repository file, unchanged.
    beats[-1]["qc"] = {"contrast_reason": "The image mat (#e7e6dc) and the white mock-up are flat image areas, not text; contrast is measured on the title, excerpt card, status line and each card.",
        "contrast_regions": [{"label": "title", "box": [0.05, 0.03, 0.6, 0.12]},
            {"label": "excerpt card", "box": [0.05, 0.14, 0.43, 0.885]},
            {"label": "status and label", "box": [0.435, 0.14, 0.95, 0.245]},
            {"label": "card 1", "box": [0.445, 0.62, 0.94, 0.715]},
            {"label": "card 2", "box": [0.445, 0.75, 0.94, 0.845]}]}

    beats.append(board("B10", "One Sound Per Event", "§9 Music and Sound Effects", (259, 260),
        "TESTED · distinct to the ear: human decision pending (P-06)",
        "§9's audio rules, against the A10 checks",
        [("Once per event", "test_one_sound_per_event (P-03)"),
         ("Duck, stop, restart", "test_music_follows_the_round (P-04)"),
         ("M / N mute", "now saved with the level (S-01)"),
         ("Generated audio", "non-commercial licences (A.3)")],
        [0.2, 0.42, 0.62, 0.78],
        "Section nine's rule is strict: each sound plays exactly once per event, and the audio director only "
        "listens. That's tested. So is the music ducking on pause, stopping at the knockout, and restarting on a "
        "rematch. The mute keys now survive a restart. Whether a hit and a block sound different enough is a "
        "listening question. Here's the knockout, with the game's own sound.", 22,
        "Verbatim: GDD.md lines 259-260 · GDD.md A.1 P-03, P-04, S-01, P-06; A.3", "comparison"))

    gstart = a_ko - 300
    beats.append(footage("B11", A, [{"start": t(gstart), "end": t(a_result1 + 60), "speed": 1}], "", 0,
        [{"at": "0.0", "event": "label: the game's own sound, no narration"},
         {"at": "0.5", "event": "final hits; K.O. sound; music stops; AKAKEN WINS"}],
        "GAME AUDIO, NO NARRATION · SCRIPTED-INPUT CAPTURE · film 1, take 4 · copy of f08a0bf · not a playtest · run A",
        "observed", act="GAME AUDIO",
        role_note=f"The capture's own sound, ticks {gstart}-{a_result1 + 60} (K.O. {a_ko}), lowered 10 dB as in film 1, "
                  f"20 ms fades. Evidence for §9 (SFX-KO, music stops at K.O.); not listed as section coverage because "
                  f"it is unnarrated.",
        audio_file="audio/B11-game.wav", actual_duration_s=round(t(a_result1 + 60) - t(gstart), 3)))
    beats[-1]["shot"]["game_audio"] = True

    beats.append(board("B12", "The Engineering Contract", "§10 Technical Description", (295, 297),
        "COMPARISON · architecture kept, two parts replaced (A.4)",
        "Version 1's architecture against the build at f08a0bf",
        [("Kinematics", "fixed 60 Hz, deterministic: tested at 30, 60, 144 and real time (G-05)"),
         ("P2 controller", "CpuController → CpuFsm, since A9"),
         ("Tests", "now through scripts/run-test.sh"),
         ("Known limit", "“tuned by tests” → Zhaohui played all three levels")],
        [0.2, 0.45, 0.6, 0.75],
        "Section ten is the engineering contract. Custom kinematics, not the physics engine: step both fighters, "
        "then check hits, then push apart, and every attack resolves exactly once. That holds, and it's tested at "
        "three frame rates and in real time. Two parts moved on: P2 now runs the state machine, and tests run "
        "through a wrapper script. Version one said the CPU was tuned by tests, not play. Zhaohui has since played "
        "all three levels.", 26,
        "Verbatim: GDD.md lines 295-297 · GDD.md A.1 G-05, C-06; A.4 rows on §10", "comparison"))

    beats.append(board("B13", "Written, Not Built", "§6 Story · §5 roster · §7.3–7.4 · §9 planned", (122, 125),
        "PROPOSED · a diagram, not gameplay",
        "PROPOSED DIAGRAM · stages from §7.4 (lines 182-188); only stage 1 exists",
        [("Proposed (X-01 to X-06, S-07)", "ladder, two guardians, Ki moves, story cards, versus"),
         ("Scope (A.5)", "keep or cut: Zhaohui's decision")],
        [0.3, 0.8],
        "Much of the document is still a plan: the temple ladder told in short story cards, two more guardians, "
        "four more stages, a Ki meter and special moves, local versus. None of it is built, so this is a diagram, "
        "not footage. Only stage one, the courtyard against Aotake, exists. One line has come true anyway: when you "
        "lose, the rematch prompt is already waiting. Whether the rest stays in scope is Zhaohui's decision.", 26,
        "Verbatim: GDD.md lines 122-125 (§6 Story) · GDD.md A.1 X-01 to X-06, S-07; A.5", "proposed",
        layout="image", image="fig_ladder.png"))

    beats.append(board("B14", "Four Gates, Unsigned", "Appendix A — A.2 gates · A.3", (391, 393),
        "HUMAN DECISION PENDING · no agent signs a gate",
        "The prompt's four gates, and the sections this GDD does not have",
        [("Vision", "pending: no named reviewer, date or revision"),
         ("Systems", "pending: unsigned"),
         ("World", "pending: unsigned"),
         ("Scope", "pending · missing: out of scope, risks, open questions")],
        [0.18, 0.3, 0.4, 0.62],
        "The course prompt names four human gates: vision, systems, world, and scope. Each needs a person, a date "
        "and a revision. This repository has none for the GDD. Zhaohui's decisions live in the briefs, and those "
        "are decisions, not gate sign-offs. So all four gates are pending. The document also has no out-of-scope "
        "list, no risks and no open questions. Writing them is design work, and it's Zhaohui's.", 24,
        "Verbatim: GDD.md lines 391-393 (A.2) · missing sections: GDD.md lines 413-418 (A.3)", "pending"))

    beats.append(figure("B15", "What Version 1 Says, What The Build Does", "fig_a4.png",
        "COMPARISON · A.4, sections 1–10 kept as written",
        "Appendix A.4, abridged to seven rows; numbers exact",
        [("Kept", "§1–10 as written"), ("Reported", "A.4, ten rows"), ("Not decided", "which text is right"),
         ("Whose call", "Zhaohui's")],
        [0.1, 0.25, 0.8, 0.9],
        "The appendix's table of mismatches is the honest part. The kick frames. The CPU: version one blocks "
        "fifty-five percent, kicks fifty, with a forty-frame cooldown; normal is now forty-five, fifty-five and "
        "twelve, still deciding every ten frames. Menus and the prop room: planned, now built. Effects: no longer "
        "only code. The target: Windows, now Web, source-ready. The text of sections one to ten was kept. Changing "
        "it is Zhaohui's decision.", 26,
        "Source: GDD.md A.4 (lines 432-448): “Which text is right for the GDD is Zhaohui's decision.”", "comparison"))

    # ------------------------------------------------------------------ Part 2: the pitch ledger
    beats.append(figure("B16", "The Pitch Ledger", "fig_ledger.png",
        "COMPARISON · predictions by Zhaohui · results confirmed by Zhaohui (Revision 4)",
        "A8 'will exist' list, pitch/PROJECT-BRIEF.md lines 475-480",
        [("Delivered", "2 · 4"), ("Changed", "1 · 3 · 5"), ("Predicted first", "decision 8, Revision 2"),
         ("Confirmed", "“确认” (Revision 4)")],
        [0.3, 0.55, 0.15, 0.85],
        "Now the pitch. In assignment eight, Zhaohui listed five things that would exist. The predictions came "
        "first: the benchmark comparison would change, and the rest would be delivered. Then, choosing not to "
        "download the export templates, Zhaohui moved items one and five to changed as well. The results, which "
        "Zhaohui confirmed: the smarter, adjustable CPU and the wider tests were delivered. The Edge build, the "
        "desktop-against-Web benchmarks, and a report naming the browser changed.", 26,
        "Sources: README.md 'Pitch ledger'; CHANGE-BRIEF.md decision 8, Revision 2 (A1), Revision 4", "comparison"))

    beats.append(figure("B17", "In Zhaohui's Words", "fig_account.png",
        "ZHAOHUI'S ACCOUNT · as given · translation by Claude Code",
        "FRICTIONAL.md, A10, 'Pitch ledger items 1, 3 and 5 changed'",
        [("Item 1", "no longer promised"), ("Item 3", "no comparison"), ("Item 5", "“No browser was tried”"),
         ("Evidence", "release fails · pack builds")],
        [0.45, 0.55, 0.72, 0.88],
        "Zhaohui's own account, in Chinese, with Claude Code's translation. Zhaohui expected Godot's export to run "
        "the whole game in Edge, and to make performance easy to compare. Considering compatibility and the test "
        "environment, Zhaohui decided not to count it as done. One line says item five records the browser that "
        "was tried. No browser was tried, and Zhaohui confirmed it. So the report names no browser.", 24,
        "Source: FRICTIONAL.md lines 1527-1559 (original as given, translation in brackets, Claude Code's notes)",
        "comparison"))

    # ------------------------------------------------------------------ Part 3: the technique in the finished game
    beats.append(board("B18", "The State Machine Behind Aotake", "§7.2 CPU opponent (built), version 1", (159, 161),
        "TESTED · CpuFsm replaced CpuController in A9",
        "Diagram from cpu_fsm.gd: RETREAT_LINE 30, APPROACH_LINE 90, FAR 150 (lines 50-52)",
        [("Five states", "IDLE, APPROACH, RETREAT, BLOCK, KICK; one decision per period"),
         ("Checks", "test_ai_fsm 32 / 0 · pins 21 / 0 · chatter C3 fails, accepted")],
        [0.3, 0.75],
        "Version one's CPU decided every ten frames, with fixed chances. In assignment nine it became a state "
        "machine with five states: idle, approach, retreat, block and kick. Two lines, at thirty and ninety pixels, "
        "with a buffer between them, so it doesn't flip back and forth at a single distance. Its tests pass, with "
        "one known limitation Zhaohui accepted: with the player standing still, it flips a little more often than "
        "the limit.", 24,
        "Verbatim: GDD.md lines 159-161 · GDD.md A.1 A-01; TEST-REPORT A10 'Every check'", "comparison",
        layout="image", image="fig_fsm.png"))

    beats.append(board("B19", "Zhaohui's Three Levels", "§7.4 Levels and Challenges", (190, 191),
        "TESTED · the values are Zhaohui's (brief Revisions 2–3)",
        "cpu_fsm.gd LEVELS (lines 59-62), as Zhaohui gave them",
        [("Check", "test_ai_difficulty 25 / 0 · margins ± 0.14–0.15"),
         ("Zhaohui, in play", "“hard版明显难” (hard is clearly harder)")],
        [0.72, 0.88],
        "Section seven-four promised difficulty through the CPU's settings. Zhaohui gave the numbers. Block chance: "
        "twenty-five, forty-five, sixty-five percent. Kick chance: thirty-five, fifty-five, seventy-five. Cooldown "
        "eighteen, twelve, eight; a decision every fourteen, ten, seven ticks. Below a quarter health, block goes up "
        "point two and kick down point two. Normal is the default. The test checks the shares; it can't say whether "
        "hard feels fair.", 26,
        "Verbatim: GDD.md lines 190-191 · CHANGE-BRIEF.md Revisions 2-3 · TEST-REPORT A10 HUMAN CHECK (2026-12-17)",
        "comparison", layout="image", image="fig_levels.png"))

    beats.append(footage("B20", A,
        [{"start": t(a_p1hit + 20), "end": t(a_pause - 12), "speed": 0.25, "crop": C["easy_debug"]},
         {"start": t(b_fight1 + 70), "speed": 0.25, "crop": C["hard_debug"], "capture_file": "capture/run-b.avi",
          "label": lab(B, "hard, F2 debug view")}],
        "Film one's footage, with the F2 debug view, at a quarter speed. At easy, the text above Aotake counts down "
        "to the next decision from thirteen. At hard, from six. The same scripted player won at easy with "
        "forty-four health left, and lost at hard, with Aotake on fifty. One round each, from a script: that shows "
        "the levels behave differently. It doesn't show they're fair.", 20,
        [{"at": "0.02", "event": "REPLAY 1/4, cropped: easy, debug text 'next' counting down from 13"},
         {"at": "0.45", "event": "REPLAY 1/4, cropped: hard (run B), 'next' from 6, cd 8"}],
        lab(A, "easy, F2 debug view"), "observed",
        role_note=f"Run A ticks {a_p1hit + 20}-{a_pause - 12} at 1/4 (easy); run B from {b_fight1 + 70} at 1/4 (hard). "
                  f"Round results from the logs: A 44-0 (P1 wins), B 0-50 (P2 wins)."))

    code = (REEL / "evidence" / "repo" / "cpu_fsm.gd").read_text(encoding="utf-8").splitlines()[74:79]
    audit = cmd_out("grep -m1 'reference:' logs/godot_audit_pause_fsm_60fps.log | sed 's/^ *//'; "
                    "grep -c 'all 799 reads equal' logs/godot_audit_pause_fsm_60fps.log | sed 's/$/ of 8 cases: all 799 reads equal the reference round/'; "
                    "grep -c '^FAIL' logs/godot_mutation_a10_pause_reads_60fps.log | sed 's/$/ FAIL lines when the paused branch reads the controllers (mutation)/'")
    assert audit[1].startswith("8 of 8"), audit
    beats.append(terminal("B21", "Read-Only State, And The Pause Audit",
        "$ sed -n 75,79p repo/cpu_fsm.gd   ·   then the pause audit's own log",
        [c.replace("\t", "    ") for c in code] + audit, 4,
        [0.08, 0.12, 0.16, 0.2, 0.24, 0.5, 0.65, 0.86],
        "Two A10 changes to the state machine. First, current state: a read-only property beside the old writable "
        "one, so tests can read the machine without changing it; assigning to it does nothing and logs an error. "
        "Second, Zhaohui's prediction nine: pause and the state machine might not be covered. The audit paused in "
        "each state, around a decision, and in hitstop. In all eight cases, all seven hundred ninety-nine reads "
        "matched an unpaused round.", 24,
        "RECORDED · evidence/repo/cpu_fsm.gd (godot/fighter/cpu_fsm.gd at f08a0bf) · logs/godot_audit_pause_fsm_60fps.log",
        "No gap found", "observed"))

    beats.append(footage("B22", A,
        [{"start": t(a_pause - 20), "end": t(a_resume + 40), "speed": 1},
         {"start": t(a_pause + 60), "hold": True, "end_out": 5.0, "crop": C["pause"]},
         {"start": t(b_esc - 30), "end": t(EV[B][-1]["tick"]) - 0.05, "speed": 1, "capture_file": "capture/run-b.avi",
          "label": lab(B, "hard, pause menu")},
         {"start": t(EV[B][-1]["tick"] - 8), "hold": True, "crop": C["pause_b"], "capture_file": "capture/run-b.avi",
          "label": lab(B, "hard, pause menu")}],
        "Here's pause in the capture: Escape, the pause menu with focus on Resume, two and a half seconds with no "
        "decision and no health change, then Resume. The audit's finding: no gap. The assignment-nine tests never "
        "paused, so the prediction named a real hole in the tests, but not a bug in the game. Making the paused "
        "branch read the controllers fails the audit sixteen times.", 20,
        [{"at": "0.02", "event": "run A: Esc, PAUSED, Resume focused; 150 ticks; Enter: the fight resumes"},
         {"at": "0.25", "event": "HELD FRAME, cropped: the pause menu"},
         {"at": "0.5", "event": "run B, hard: Esc, the pause menu again; Down, Down: Quit"},
         {"at": "0.85", "event": "HELD FRAME, cropped: run B's pause menu with Quit focused"}],
        lab(A, "pause, GDD §3"), "observed",
        role_note=f"Run A ticks {a_pause - 20}-{a_resume + 40} real speed (pause held 150 ticks; driver check: CPU reads "
                  f"and health unchanged), held frame; run B from {b_esc - 30} real speed. TEST-REPORT A10 pause audit."))

    # ------------------------------------------------------------------ Part 4: the save rules
    beats.append(footage("B23", A,
        [{"start": 0.0, "end": t(a_down_prop - 5), "speed": 1},
         {"start": t(a_enter1 - 15), "end": t(a_enter1 + 30), "speed": 0.25, "crop": C["menu"]},
         {"start": t(a_down_prop - 6), "hold": True, "crop": C["menu"]}],
        "Assignment ten added saved settings: music mute, effects mute and the level, in user settings dot json, a "
        "JSON object whose version field is read first. For this capture, a cut-off file was planted. The game "
        "warns in orange, uses the defaults, and doesn't overwrite it. One press on Difficulty saves a valid file, "
        "and the warning goes. Again at a quarter speed: the same press.", 22,
        [{"at": "0.02", "event": "launch: orange settings warning; Down, Enter: Hard, warning gone; Enter: Easy"},
         {"at": "0.3", "event": "REPLAY 1/4, cropped: the press that saves and clears the warning"},
         {"at": "0.6", "event": "HELD FRAME: Difficulty: Easy"}],
        lab(A, "saved settings"), "observed",
        role_note=f"Run A ticks 0-{a_down_prop - 5} real speed (Down {a_down1}, Enter {a_enter1}); replay at 1/4. Seeded "
                  f"33-byte file capture/settings-0-before-run-a.json; driver checks A1-A3."))

    beats.append(figure("B24", "Three Predicted Failures, Three Tests", "fig_saves.png",
        "TESTED · the predictions are Zhaohui's (brief Revision 2, A3; prediction 10)",
        "CHANGE-BRIEF 'Save rules', A13 · TEST-REPORT A10 'Saved settings'",
        [("Checks", "test_settings_store 40 / 0"), ("Time modes", "30 · 60 · 144 · realtime"),
         ("Mutation", "newer file overwritable → T4 fails"), ("Prediction 10", "wrong")],
        [0.2, 0.3, 0.72, 0.85],
        "Before any save code existed, Zhaohui wrote down three failures to handle: a corrupt file, a newer-version "
        "file, and an unwritable folder. Each became a test, and each behaved as predicted: recover and continue, "
        "refuse to overwrite, tell the player. Letting a newer file be overwritten fails its test. Prediction ten "
        "was wrong: tests don't save runs to a test-runs folder, because a test's game gets no save path unless the "
        "test sets one.", 24,
        "Sources: CHANGE-BRIEF.md 'Save rules', Revision 2 (A3), predictions 10; TEST-REPORT.md A10 T1-T8",
        "observed"))

    beats.append(footage("B25", B,
        [{"start": 0.0, "end": t(b_start - 5), "speed": 1},
         {"start": t(b_start - 30), "hold": True, "crop": C["title_b"]}],
        "Restart. Film one's second run, a fresh process on the same scratch folder: music off, Difficulty hard, no "
        "warning. Zhaohui's own relaunch of the real game, on December seventeenth: after muting the music and "
        "picking hard, Zhaohui was asked if the title matched, and answered: yes, the same as before. That's a human "
        "check, recorded with its words. It isn't a test.", 20,
        [{"at": "0.02", "event": "run B launch: 'music off (M)', 'Difficulty: Hard', no warning"},
         {"at": "0.3", "event": "HELD FRAME, cropped: the restored settings"}],
        lab(B, "a fresh process, same scratch folder"), "observed",
        role_note=f"Run B ticks 0-{b_start - 5} real speed, then a held frame. Human check: TEST-REPORT.md A10 'Settings "
                  f"survive a restart', “对，和之前一样” (yes, the same as before)."))

    # ------------------------------------------------------------------ Part 5: export
    pack = cmd_out("grep -c . logs/a10r7_pack_listing.txt | sed 's/$/ files in the pack listing/'; "
                   "grep -ciE '(^|/)(tests|previews|hint_experiment)/' logs/a10r7_pack_listing.txt | sed 's/$/ of them from tests, previews or hint_experiment/'")
    rel = cmd_out("grep -m1 '^ERROR: Cannot export' logs/a10r7_export_release.log; "
                  "grep -o 'web_nothreads_[a-z]*\\.zip' logs/a10r7_export_release.log | sed 's/^/  missing template: /'")
    assert pack[0].startswith("173") and pack[1].startswith("0 "), pack
    beats.append(terminal("B26", "Export: The Pack Builds, The Release Does Not",
        "$ grep … a10r7_pack_listing.txt a10r7_export_release.log   # run 7",
        ["# --export-pack \"Web\" (no templates needed): exit 0"] + pack +
        ["# --export-release \"Web\": exit 1"] + rel + ["claimed: source-ready, not export-ready"],
        len(pack) + len(rel) + 2, [0.12, 0.24, 0.34, 0.46, 0.58, 0.64, 0.7, 0.85],
        "The export state. The Web preset uses the Compatibility renderer and leaves tests and previews out. Export "
        "pack needs no templates: exit zero, a hundred seventy-three files, none from the tests. Export release "
        "needs the templates, which were never downloaded, so it fails: configuration errors, two Web templates "
        "missing. The claim is source-ready, not export-ready. Nothing has run in a browser.", 22,
        "RECORDED · logs/a10r7_* (run 7, commit 1187550) · exit codes: TEST-REPORT.md A10 'Export (run 7)'", "Source-ready only", "comparison"))

    beats.append(figure("B27", "Prediction Eleven, And A Clean Clone", "fig_pred11.png",
        "COMPARISON · Zhaohui's predictions (Revision 3) against runs 7 and 8a",
        "CHANGE-BRIEF Revision 3 (A2), A14 · TEST-REPORT A10",
        [("Import", "right"), ("Pack", "succeeds; a ZIP, not a PCK"), ("Release", "right"),
         ("Clean clone", "every count reproduced")],
        [0.18, 0.38, 0.6, 0.78],
        "Zhaohui predicted all three outcomes before run seven. A fresh import creates the dot-godot folder: right, "
        "though it also rewrites the import files' line endings. Export pack succeeds and gives a PCK: it succeeds, "
        "but the file is a ZIP, from the handout's command. Export release fails for missing templates: right. Then "
        "a clean clone of the candidate commit reproduced every count, with the one known failure, and the same "
        "hundred seventy-three-file pack.", 26,
        "Sources: CHANGE-BRIEF.md Revision 3, A14; TEST-REPORT.md A10 'Clean clone (run 8a)', 'Export (run 7)'; "
        "logs/a10r8_clone/a10_clone_summary.txt", "comparison"))

    # ------------------------------------------------------------------ close
    beats.append(figure("B28", "Five Supervisory Capacities", "fig_capacities.png",
        "ZHAOHUI'S WORDS · moments chosen by Zhaohui · record notes by Claude Code",
        "FRICTIONAL.md, A10, 'The five Supervisory Capacities (Zhaohui's words)'",
        [("PA · PF", "play check · failures first"), ("TO", "eight approved runs"), ("IJ", "hard, played"),
         ("EI", "one game")],
        [0.1, 0.45, 0.68, 0.84],
        "The five supervisory capacities, each a moment Zhaohui chose. Plausibility auditing: in play, the "
        "assignment-six spark looked like a ring, though the code had looked fine; Claude Code made the change, with "
        "Zhaohui's approval. Problem formulation: the three save failures, written before any code. Tool "
        "orchestration: eight runs, tests first, a handoff at the end; Claude Code proposed that plan, and Zhaohui "
        "approved each run. Interpretive judgment: playing hard after the tests passed, because a test can't judge "
        "feel. Executive integration: six assignments, one game.", 36,
        "Source: FRICTIONAL.md lines 1561-1645 (Zhaohui's accounts as given; translations and record notes by "
        "Claude Code); commits 1a1e60e, 1fa6370, bd65450, 7f32f57, 1f56775, 2d55115", "comparison", act="VERDICT"))

    beats.append(beat("B29", "VERDICT",
        "Verdict. Twenty-four features are tested, each by a named check, with one known failure accepted. Four are "
        "built with no check. Seven are proposed, and stayed diagrams. Still pending: whether the CPU is fair and "
        "fun, whether hits read distinctly, all four gates, and three missing sections. The document's text is still "
        "version one, and its appendix lists where the build moved on. Claude Code labelled, traced and checked. "
        "What the document should say is Zhaohui's call.", 30,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "artifact-lines",
         "show": [{"at": "0.05", "event": "verdict page opens"}, {"at": "0.1", "event": "line 1: tested"},
                  {"at": "0.25", "event": "line 2: built, no check"}, {"at": "0.35", "event": "line 3: proposed"},
                  {"at": "0.5", "event": "line 4: pending"}, {"at": "0.75", "event": "line 5: the text, and whose call"}],
         "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
             "artifactTitle": "Verdict", "artifactHeading": "Labelled, not approved", "brandLabel": HANDLE,
             "artifactLines": [
                 "Tested: 24 of 37 features, each by a named check; one known failure (chatter C3, accepted).",
                 "Built, no check: double K.O., crouch, gamepad, the Web preset and pack.",
                 "Proposed: ladder, roster, story, Ki moves, versus (7), shown only as diagrams.",
                 "Pending: fair and fun (A-05), distinct hits (P-06), 4 gates, 3 missing sections.",
                 "GDD text kept as version 1; A.4 lists the gaps. What it should say: Zhaohui's call."]}}},
        role_note="Verdict -> Your Turn -> outro (walker mode). Counts: GDD.md A.1 totals."))

    yt = ("Please use Walker to revise one hypothesis in my game design document: “the CPU opponent feels fair and "
          "fun to play against.” Rewrite it as a claim a playtest could reject: who plays, how many rounds at each "
          "level, what we record, and which result would make me change the levels. Don't run it and don't mark it "
          "approved; it stays human decision pending until I've played it with someone else.")
    beats.append(beat("B30", "HANDOFF",
        "Your turn. Paste this: " + yt.replace("“", "").replace("”", "") + " Why this one? It's the hypothesis in "
        "this document no test can close. Watch whether Claude gives you a result that could actually fail, and "
        "whether it leaves the verdict to you. This was Liam, in for Bear.", 34,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "type-on",
         "show": [{"at": "0.05", "event": "composer opens with greeting 'Your turn.'"},
                  {"at": "0.2", "event": "the prompt types in"}, {"at": "0.6", "event": "send button arms"},
                  {"at": "0.75", "event": "three RESULT lines land"}],
         "remotion": {"pattern": "ClaudeComposerAsk", "props": {
             "greeting": "Your turn.", "topic": "WALKER · ONE DESIGN HYPOTHESIS", "segment": "One Hypothesis, One Test",
             "command": yt, "runningText": "paste this into Claude…", "folderLabel": HANDLE,
             "modelLabel": "Claude", "effortLabel": "High",
             "output": ["A claim that can fail.", "A playtest you run.", "Your verdict, not Claude's."],
             "animateTyping": True}}},
        role_note="HANDOFF LAW: read aloud, then discussed. Hypothesis: GDD.md A.1 A-05 (human decision pending)."))

    beats.append(beat("B31", "OUTRO", f"{TITLE}. At Nik Bear Brown.", 5,
        {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "motion": "mascot-title",
         "show": [{"at": "0.0", "event": f"title '{TITLE}.' on cream"}, {"at": "0.3", "event": "@NikBearBrown beneath"},
                  {"at": "0.5", "event": "slug-seeded crisp-safe mascot under the handle"},
                  {"at": "0.85", "event": "1 s silent tail hold"}],
         "remotion": {"pattern": "ClaudeTitleOutro", "props": {"title": TITLE, "slug": SLUG}}},
        kind="outro_voice", tail_hold_s=1.0,
        role_note="OUTRO LOCK: exact title, hardcoded @NikBearBrown, slug-seeded mascot, no subline, spoken, no jingle, "
                  "no game audio."))

    for b in beats:
        if b.get("audio_file", "").startswith("mp3/"):
            m = measured(b["beat_id"])
            if m:
                b["actual_duration_s"] = round(m, 2)
    sheet = {"metadata": {
        "title": TITLE, "slug": SLUG,
        "topic": "Dusk Duel's game design document, walked section by section against the finished A10 game, with "
                 "proposed, implemented, tested and human decision pending kept apart",
        "kind": "godot-gdd", "mode": "walker", "brand": "claude-liam", "channel": HANDLE,
        "channel_title": "Nik Bear Brown", "folderLabel": HANDLE, "persona": "Liam", "presenter": "Liam",
        "in_for_bear": True, "greeting": "Ciao, Liam",
        "greeting_note": "hello lexicon: Ciao (Italian); film 1 and the A9 reel used Hola. Wagwan is Bear's only.",
        "tts_respelling": "Narration respells Zhaohui as Jow-hway, Akaken and Aotake phonetically for Kokoro. On-screen "
                          "text always uses the real spellings.",
        "audience": "practitioners and makers following the channel's Claude workflows",
        "register": "Teardown", "engine": "kokoro", "voice": "am_onyx", "voice_kokoro": "am_onyx",
        "palette": "claude", "aspect_ratio": "16:9", "fps": 30, "captions": False,
        "segments": {"Opening": ["B00", "B01"], "The GDD": [f"B{i:02d}" for i in range(2, 16)],
                     "The pitch ledger": ["B16", "B17"], "The technique": [f"B{i:02d}" for i in range(18, 23)],
                     "Saves": ["B23", "B24", "B25"], "Export": ["B26", "B27"],
                     "Close": ["B28", "B29", "B30", "B31"]},
        "gdd": {"path": "GDD.md", "version": "1 (2026-10-22) + Appendix A (2026-12-17, run 8b)",
                "sha256": __import__("hashlib").sha256(GDD_PATH.read_bytes()).hexdigest()},
        "game": {"name": "walker-dusk-duel", "author": "Zhaohui Li", "source_revision": "f08a0bf",
                 "source_revision_full": "f08a0bf02ed50694c4173341f2f7a25ed2288efd",
                 "godot": "4.7.2.stable.official.ed1daf0bf", "renderer": "gl_compatibility"},
        "note": "Engine footage is film 1's take 4 (scripted input, Movie Maker, native 3840x2160), copied into "
                "capture/ with identical hashes; no new capture was made. Replays and held frames are labelled. "
                "GDD excerpts are cut from GDD.md by line number. Proposed features appear only as labelled diagrams."},
        "beats": beats}
    (REEL / "beat_sheet.json").write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    (REEL / "_qc" / "excerpts.json").write_text(json.dumps(EXCERPTS, indent=1, ensure_ascii=False), encoding="utf-8")
    words = [(b["beat_id"], len(b["narration_text"].split())) for b in beats]
    print(f"wrote {len(beats)} beats; words:", ", ".join(f"{a}:{n}" for a, n in words))
    print("total words", sum(n for _, n in words))


if __name__ == "__main__":
    build()
