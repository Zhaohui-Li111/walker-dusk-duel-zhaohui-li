#!/usr/bin/env python3
"""Write coverage.json (godot-waikthrough contract) for the A10 walkthrough film.

build_id: SOURCE-SNAPSHOT.json (tools/source_snapshot.py): SHA-256 over "<relpath>\\0<sha256(file)>\\n" for every
file git tracks under godot/ at f08a0bf, sorted. Capture times are seconds into capture/run-a.avi / run-b.avi;
driver tick n is shown at n / 60 s (CAPTURE.md). Every time comes from the take's own log.
Scope: the film brief's nine required items (Film 1 list). Implemented features outside that list that this
film does not show are listed under not_shown_in_play, so no "complete walkthrough" is claimed.
"""
import hashlib
import json
import pathlib

REEL = pathlib.Path(__file__).resolve().parent.parent
snap = json.loads((REEL / "SOURCE-SNAPSHOT.json").read_text(encoding="utf-8"))
BUILD = snap["build_id"]


def load(run):
    return [json.loads(l) for l in (REEL / "capture" / f"run-{run}-log.jsonl").read_text(encoding="utf-8").splitlines()
            if l.startswith("{")]


EV = {"a": load("a"), "b": load("b")}


def tk(run, event, after=0, nth=1, **kw):
    n = 0
    for d in EV[run]:
        if d["event"] != event or d["tick"] <= after:
            continue
        if all((v in d.get("label", "")) if k == "label_has" else d.get(k) == v for k, v in kw.items()):
            n += 1
            if n == nth:
                return d["tick"]
    raise KeyError((run, event, kw))


def t(tick):
    return round(tick / 60.0, 3)


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for c in iter(lambda: f.read(1 << 20), b""):
            h.update(c)
    return h.hexdigest()


def ev(run, beat, s, a, e, obs, riff):
    return {"capture": f"run-{run}", "beat_id": beat, "start_s": t(s), "action_s": t(a), "end_s": t(e),
            "observation": obs, "riff": riff}


A, B = "a", "b"
a_down1 = tk(A, "input", key="Down", down=True)
a_enter1 = tk(A, "input", key="Enter", down=True)
a_enter2 = tk(A, "input", key="Enter", down=True, nth=2)
a_down_prop = tk(A, "input", label_has="focus to Prop Room")
a_props = tk(A, "phase", phase="props")
a_d_down = tk(A, "input", key="D", down=True)
a_esc_room = tk(A, "input", label_has="back to the title")
a_start = tk(A, "input", label_has="Enter: Start")
a_f2 = tk(A, "input", label_has="debug view on")
a_fight = tk(A, "phase", phase="fight")
a_whiff = tk(A, "attack", result="whiff")
a_bot = tk(A, "bot")
a_p2blocked = tk(A, "attack", after=a_bot, by="P2", result="blocked")
a_p1hit = tk(A, "attack", after=a_bot, by="P1", result="hit")
a_p2hit = tk(A, "attack", after=a_bot, by="P2", result="hit")
a_pause = tk(A, "input", label_has="Esc: pause", down=True)
a_resume = tk(A, "input", label_has="Enter: Resume", down=True)
a_ko = tk(A, "round_over")
a_result = tk(A, "phase", phase="result")
a_f2_off = tk(A, "input", label_has="debug view off")
a_rematch = tk(A, "input", label_has="Enter: rematch", down=True)
a_esc_call = tk(A, "input", label_has="pause in the round call", down=True)
a_to_title = tk(A, "input", label_has="Enter: Quit to Title", down=True)
a_hard = tk(A, "input", key="Enter", down=True, after=a_to_title, nth=2)
a_m = tk(A, "input", key="M", down=True)
a_quit = tk(A, "input", label_has="Enter: Quit", down=True, after=a_m)
a_last = EV[A][-1]["tick"]
b_start = tk(B, "input", label_has="Enter: Start", down=True)
b_f2 = tk(B, "input", label_has="debug view on")
b_fight = tk(B, "phase", phase="fight")
b_ko = tk(B, "round_over")
b_result = tk(B, "phase", phase="result")
b_rematch = tk(B, "input", label_has="Enter: rematch", down=True)
b_fight2 = tk(B, "phase", phase="fight", after=b_rematch)
b_quit = tk(B, "input", label_has="Enter: Quit", down=True, after=b_rematch)
b_last = EV[B][-1]["tick"]
ko_a = next(d for d in EV[A] if d["event"] == "round_over")
ko_b = next(d for d in EV[B] if d["event"] == "round_over")

features = [
    {"id": "1-launch-start-menu-keyboard-focus", "status": "implemented", "evidence": [
        ev(A, "B02", 1, 5, a_down1, "Launch: DUSK DUEL title, start menu Start / Difficulty: Normal / Prop Room / Quit, "
           "keyboard focus on Start (driver check A2).", "Focus is set when the scene starts, so the keyboard works at once.")]},
    {"id": "1-difficulty-cycles-by-keyboard", "status": "implemented", "evidence": [
        ev(A, "B03", a_down1 - 10, a_enter1, a_down_prop, "Down moves focus to Difficulty; Enter: Normal -> Hard; Enter: "
           "Hard -> Easy (checks A3).", "The level is one button that cycles; each press saves."),
        ev(A, "B13", a_to_title, a_hard, a_m, "On the title after Quit to Title: Easy -> Normal -> Hard (checks A8).",
           "Seen across the take: normal, hard, easy, normal, hard.")]},
    {"id": "2-core-loop-walk-punch-kick-block", "status": "implemented", "evidence": [
        ev(A, "B06", a_start, a_whiff, a_pause - 2, f"Round 1 at easy: P1's opening punch whiffs at {next(d for d in EV[A] if d['event']=='attack')['gap']} px; "
           "P1 walks in, kicks, punches; P2's first kick is blocked by P1.", "Scripted input; the whiff shows reach."),
        ev(A, "B10", a_resume + 40, a_resume + 100, a_ko - 420, "Real-speed exchanges: hits, blocks, interrupted attacks, "
           "whiffs; P2's unblocked kicks hit P1.", "The bot blocks every second kick, so both sides land hits.")]},
    {"id": "3-earlier-layers-in-context", "status": "implemented", "evidence": [
        ev(A, "B07", a_p2blocked - 20, a_p1hit, a_p1hit + 40, "1/4 replay, cropped: P2 kick blocked; P1 kick hit with "
           "hitstop, the A5 hurt flash on Aotake, an A6 spark burst, the A7 kick arc; A7 lantern flame and A6 embers "
           "behind; A2 generated art throughout. The A2 sound is heard unnarrated in B11 (same take).",
           "Every earlier layer, reacting to the same game signals.")]},
    {"id": "4-cpu-fsm-with-debug-view-easy", "status": "implemented", "evidence": [
        ev(A, "B08", a_p1hit + 30, a_p1hit + 45, a_p1hit + 90, "1/4 replay, cropped: F2 debug text above Aotake: state + "
           "rule, 'next' counting down from 13, 'cd' (easy: decision every 14 ticks, cooldown 18).",
           "The machine shows what it decided and why; easy's numbers.")]},
    {"id": "4-level-difference-hard", "status": "implemented", "evidence": [
        ev(B, "B16", b_start - 5, b_fight + 70, b_result + 60, f"Run B at hard, same scripted P1: decisions every 7 ticks, "
           f"cooldown 8; P1 loses ({ko_b['p1_hp']} vs {ko_b['p2_hp']}); at easy the same script won "
           f"({ko_a['p1_hp']} vs {ko_a['p2_hp']}).", "One round each: the levels differ; fairness not shown.")]},
    {"id": "5-corrupt-save-recovery", "status": "implemented", "evidence": [
        ev(A, "B02", 1, 5, a_down1, "A truncated settings.json planted in the scratch user:// before launch: the HUD warns "
           "'settings file is not a JSON object; using defaults'; defaults used; the file left alone (check A1).",
           "The game keeps playing; the bad file is not overwritten by loading."),
        ev(A, "B03", a_down1 - 10, a_enter1, a_down_prop, "First Difficulty press writes a valid version-1 file; the "
           "warning disappears (check A3).", "Recovery happens on the player's own change.")]},
    {"id": "5-failure-loss-and-rematch", "status": "implemented", "evidence": [
        ev(B, "B16", b_fight, b_ko, b_result + 60, f"P1 is knocked out at hard: K.O., AOTAKE WINS (P1 0, P2 {ko_b['p2_hp']}).",
           "A genuine loss from the normal input path."),
        ev(B, "B18", b_result + 60, b_rematch, b_last - 1, "Enter: rematch at hard, both at full health, the fight runs "
           "again (check B4); Esc, pause menu Quit.", "Recovery from failure is one key.")]},
    {"id": "6-pause-menu-resume", "status": "implemented", "evidence": [
        ev(A, "B09", a_pause - 20, a_pause, a_resume + 40, "Esc: PAUSED, pause menu Resume / Quit to Title / Quit, Resume "
           "focused; 150 ticks with no CPU read, no health change; Enter: resumed (driver PAUSE checks).",
           "Pause stops the step before either controller is read."),
        ev(A, "B13", a_rematch, a_esc_call, a_to_title + 30, "Esc in the round call; Down; Enter on Quit to Title: back to the "
           "title (checks A7).", "The pause menu's second exit.")]},
    {"id": "7-prop-room-view-only", "status": "implemented", "evidence": [
        ev(A, "B05", a_down_prop, a_d_down, a_esc_room + 30, "Prop Room from the start menu: A3 props in the granite room; "
           "D held 180 ticks orbits 179 degrees, A held back; Esc returns to the title (checks A4).",
           "View-only by design: A4 specified no 3D collision (brief R6-1).")]},
    {"id": "8-completion-win-result", "status": "implemented", "evidence": [
        ev(A, "B12", a_result + 50, a_result + 60, a_f2_off + 20, f"Result screen after the K.O.: AKAKEN WINS, 'Enter: "
           f"rematch  Esc: quit'; P1 {ko_a['p1_hp']} HP, P2 0 (check A6).", "A round played to its end with a winner.")]},
    {"id": "9-settings-survive-restart", "status": "implemented", "evidence": [
        ev(A, "B13", a_hard, a_m, a_last - 1, "Run A: level hard, M (music off shown on the title), then Quit: the game "
           "closes itself (exit 0).", "Each change is saved when made."),
        ev(B, "B15", 1, 5, b_start, "Run B, a fresh process on the same scratch user://: the title shows 'music off (M)' "
           "and 'Difficulty: Hard', no warning (checks B1).", "The saved file is read before anything changes.")]},
    {"id": "web-build-playable", "status": "planned", "evidence": [],
     "reason": "No Web build: export templates not installed by Zhaohui's decision (brief A1); claimed state source-ready, "
               "not export-ready (README A10, GDD S-06)."},
    {"id": "local-2-player-versus", "status": "planned", "evidence": [], "reason": "GDD S-07: proposed, not built."},
    {"id": "modes-best-of-3-continue", "status": "planned", "evidence": [], "reason": "GDD X-01: proposed, not built."},
    {"id": "stages-0-2-3-4", "status": "planned", "evidence": [], "reason": "GDD X-02: proposed, not built."},
    {"id": "kuromori-shirokaze", "status": "planned", "evidence": [], "reason": "GDD X-03: proposed, not built."},
    {"id": "ki-meter-specials", "status": "planned", "evidence": [], "reason": "GDD X-04: proposed, not built."},
    {"id": "story-cards-taiko-ending", "status": "planned", "evidence": [], "reason": "GDD X-05: proposed, not built."},
    {"id": "per-stage-music-ambience", "status": "planned", "evidence": [], "reason": "GDD X-06: proposed, not built."},
]

caps = {}
for r in ("a", "b"):
    caps[f"run-{r}"] = {"path": f"capture/run-{r}.avi", "sha256": sha(REEL / "capture" / f"run-{r}.avi"),
                        "build_id": BUILD, "method": "scripted-input", "input_log": f"capture/run-{r}-log.jsonl"}
cov = {"schema_version": 1,
       "game": {"name": "walker-dusk-duel", "build_id": BUILD, "build_id_method": snap["method"],
                "source_revision": snap["revision"]},
       "scope": "The film brief's nine required Film 1 items; not a claim that every implemented feature is shown.",
       "captures": caps, "features": features,
       "not_shown_in_play": [
           "jump and crouch (GDD C-02, C-03): implemented, not pressed by the script",
           "N (effects mute): implemented; only M is pressed in the takes",
           "F1 collision boxes, F9 vsync toggle: implemented debug keys, not pressed",
           "gamepad controls (GDD S-05): implemented in controls.gd; keyboard only here",
           "double K.O. message (GDD G-02): implemented, not reached",
           "newer-version and unwritable save files (S-02): tested headless (test_settings_store T4-T6), not filmed",
           "Esc on the result screen = quit (Windows): implemented, not pressed"]}
(REEL / "coverage.json").write_text(json.dumps(cov, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
print("coverage.json written; build_id", BUILD)
