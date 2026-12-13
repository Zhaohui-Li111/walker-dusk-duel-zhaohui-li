#!/usr/bin/env python3
"""Write coverage.json (godot-waikthrough contract) for the A9 film.

build_id: SHA-256 over `git ls-tree -r <SOURCE_REV> godot` (mode, type, blob id, path per line), i.e. the
content of the committed godot/ snapshot the capture copy was made from (godot/ had no uncommitted
changes). Capture times are seconds into capture/a9_play.avi; tick n is shown at (n - 1) / 60 s.
Scope: the A9 feature (the FSM CPU and its debug view) in the running game, not the whole game
(earlier features are covered by the A2-A7 films).
"""
import hashlib
import json
import pathlib
import subprocess

REEL = pathlib.Path(__file__).resolve().parent.parent
REPO = REEL.parent.parent
SOURCE_REV = "195f8eb"


def t(tick):
    return round((tick - 1) / 60.0, 3)


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for c in iter(lambda: f.read(1 << 20), b""):
            h.update(c)
    return h.hexdigest()


tree = subprocess.run(["git", "ls-tree", "-r", SOURCE_REV, "godot"], cwd=REPO, capture_output=True, text=True,
                      check=True).stdout
build_id = hashlib.sha256(tree.encode()).hexdigest()


def ev(beat, start, action, end, obs, riff):
    return {"capture": "a9-play", "beat_id": beat, "start_s": t(start), "action_s": t(action), "end_s": t(end),
            "observation": obs, "riff": riff}


features = [
    {"id": "debug-view-toggle", "status": "implemented", "evidence": [
        ev("B06", 120, 141, 200, "F2 (debug_ai) sent during the intro; the two text lines and ground marks appear above P2.",
           "The view starts off and costs nothing until asked for; a test shows it never changes a decision."),
        ev("B09", 2800, 2846, 2906, "On the result screen F2 is sent again; the debug text and lines disappear.",
           "Toggle, not a mode: it reads the machine and goes away.")]},
    {"id": "scenario-far-opening", "status": "implemented", "evidence": [
        ev("B06", 180, 191, 330, "200 px apart, P1 still: IDLE 10 ticks, then APPROACH '3 far', '3 middle', KICK in the buffer.",
           "The first decision is on read 10, exactly one period after the round start.")]},
    {"id": "decision-clock", "status": "implemented", "evidence": [
        ev("B11", 174, 191, 215, "The 'next' counter runs down; the first decision lands on tick 191 (read 10).",
           "Decide first, then count down: the order exercise 1 checks.")]},
    {"id": "scenario-close-exchange-block", "status": "implemented", "evidence": [
        ev("B08", 470, 537, 1100, "P1 walks in and kicks (scripted); P2's next decision is BLOCK '1 opponent attacking'.",
           "The block is a roll (0.55) at a decision tick, so a kick can land first."),
        ev("B13", 522, 537, 560, "Replay: P1's kick hits at 529, BLOCK decided at 537, held to 557.",
           "BLOCK holds two decision periods.")]},
    {"id": "two-line-buffer", "status": "implemented", "evidence": [
        ev("B15", 360, 375, 400, "RETREAT '3 near, retreat' at 27.7 px, then RETREAT '3 buffer, keep moving' at 39.4 px.",
           "Keeping the last movement in 30-90 px is what cut the chatter from 18.1 to 3.1 flips.")]},
    {"id": "kick-and-cooldown", "status": "implemented", "evidence": [
        ev("B17", 316, 321, 350, "KICK chosen at 321, pressed once, hits at 328; cd counts down from 39.",
           "One press per KICK entry; 40 ticks before the next kick can be chosen.")]},
    {"id": "scenario-low-health-defence", "status": "implemented", "evidence": [
        ev("B09", 1990, 2077, 2665, "P2 drops to 16 HP (LOW HP, its text clipped at the right edge), cornered at the right; 23 BLOCK and 11 RETREAT decisions until the K.O. at 2665.",
           "Block chance 0.75 below 25 HP; cornered, retreat cannot open space, so blocks dominate.")]},
]

cov = {"schema_version": 1,
       "game": {"name": "walker-dusk-duel", "build_id": build_id,
                "build_id_method": f"sha256 of `git ls-tree -r {SOURCE_REV} godot` output"},
       "captures": {"a9-play": {"path": "capture/a9_play.avi", "sha256": sha(REEL / "capture" / "a9_play.avi"),
                                "build_id": build_id, "method": "scripted-input",
                                "input_log": "capture/a9_play.log"}},
       "features": features,
       "not_shown_in_play": [
           "rule 2 (low health, kick cooling down, < 30 px -> RETREAT): did not fire in this capture (P2 was never "
           "within 30 px while below 25 HP); shown as code in B12; covered by test_ai_fsm.gd (30 decisions).",
           "middle band KICK against a blocking opponent: not reached in this capture; code in B14; test_ai_fsm.gd.",
           "illegal state -> IDLE: cannot arise through input; code in B10; ex1 check 6 in B20-B24."]}
(REEL / "coverage.json").write_text(json.dumps(cov, indent=1) + "\n", encoding="utf-8")
print("coverage.json written; build_id", build_id)
