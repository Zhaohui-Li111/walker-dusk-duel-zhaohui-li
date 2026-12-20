"""Event lookup in the take-4 driver logs (copied from film 1: capture/run-{a,b}-log.jsonl).
Adapted from film 1's tools/build_beatsheet.py (tk, t). Capture time of tick n = n / 60 s (film 1 CAPTURE.md)."""
import json, pathlib
REEL = pathlib.Path(__file__).resolve().parent.parent


def load(run):
    return [json.loads(l) for l in (REEL / "capture" / f"run-{run}-log.jsonl").read_text(encoding="utf-8").splitlines()
            if l.startswith("{")]


EV = {"a": load("a"), "b": load("b")}


def tk(run, event, after=0, nth=1, **kw):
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
