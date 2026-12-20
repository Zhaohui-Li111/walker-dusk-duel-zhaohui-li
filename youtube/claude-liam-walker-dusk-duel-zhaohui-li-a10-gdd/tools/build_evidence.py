#!/usr/bin/env python3
"""Write gdd-evidence.json (godot-gdd ledger, schema 1) from GDD.md, _qc/excerpts.json and the reel's evidence copies.
Run after tools/build_beatsheet.py. Hashes are of the actual bytes; GDD.md is read, never written."""
import datetime
import hashlib
import json
import pathlib

REEL = pathlib.Path(__file__).resolve().parent.parent
REPO = REEL.parent.parent
GDD = REPO / "GDD.md"


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for blk in iter(lambda: f.read(1 << 20), b""):
            h.update(blk)
    return h.hexdigest()


SECTIONS = [
    ("1. Name of the Game", ["B03"], "Named in B03 as the promise's title; a one-word title, no rule to test."),
    ("2. Concept", ["B03", "B04"], "Concept, pillars against A.1 labels (B03); core loop in the capture (B04)."),
    ("3. Game Flow", ["B08", "B22"], "Flow title to rematch with A.4's menu change (B08); pause (B22)."),
    ("4. Game Elements / Assets", ["B06", "B13", "B15"],
     "Effects now A5-A7 (B06); planned assets proposed (B13); menus and 3D props, planned then built (B15)."),
    ("5. Main Character(s)", ["B09", "B13"], "Silhouettes and states (B09); planned roster proposed (B13)."),
    ("6. Story", ["B13"], "Story told in stage cards: proposed, diagram only; the rematch prompt line holds (B13)."),
    ("7. Gameplay", ["B04", "B05", "B07", "B18", "B19", "B20"],
     "Core loop and whiff (B04); hitstun causal chain (B05); kick frames v1 vs build (B07); CPU v1 vs FSM (B18); "
     "difficulty levels (B19, B20). 7.3 power-ups and 7.4 stages: proposed (B13)."),
    ("8. Graphics and Styling", ["B09", "B06"], "Style, silhouettes, generated art provenance (B09); hit feedback (B06)."),
    ("9. Music and Sound Effects", ["B10"], "Audio rules against checks; distinctness pending (B10); B11 plays the "
                                            "game's own K.O. sound unnarrated."),
    ("10. Technical Description", ["B12", "B26"], "Architecture and determinism (B12); target Windows -> Web, "
                                                   "source-ready (B26)."),
    ("Appendix A — A10 feature status", ["B02", "B14", "B15", "B29"],
     "Labels and totals (B02); human gates and missing sections (B14); A.4 mismatches (B15); verdict (B29)."),
]

EVIDENCE = {
    "capture/run-a.avi": ("film 1 take 4, run A: Godot Movie Maker, scripted input, copied byte for byte (hash equals "
                          "film 1 CAPTURE.md)", "easy round, pause, K.O., rematch, settings warning footage (B04, B06, "
                          "B08, B11, B20, B22, B23)"),
    "capture/run-b.avi": ("film 1 take 4, run B, copied byte for byte", "hard round, restart with saved settings, "
                          "pause menu (B20, B22, B25)"),
    "capture/run-a-log.jsonl": ("capture driver's event log, run A", "every footage time (by event), the whiff gap, "
                                "round result 44-0"),
    "capture/run-b-log.jsonl": ("capture driver's event log, run B", "hard round result 0-50, restart checks"),
    "capture/run-a-driver.json": ("driver summary, run A", "32 checks, 0 failed"),
    "capture/run-b-driver.json": ("driver summary, run B", "10 checks, 0 failed"),
    "capture/settings-0-before-run-a.json": ("seeded scratch file", "33-byte cut-off settings file (B23)"),
    "capture/settings-1-after-run-a.json": ("scratch file after run A", "valid version-1 file between runs (B25)"),
    "repo/GDD.md": ("copy of GDD.md at f08a0bf", "every excerpt; A.1 labels and totals; A.2-A.5"),
    "repo/CHANGE-BRIEF.md": ("copy of the A10 brief", "Zhaohui's decisions, predictions 9-11, save rules, levels, "
                             "Revisions 2-4"),
    "repo/README.md": ("copy of README.md", "pitch ledger results, claimed state"),
    "repo/TEST-REPORT.md": ("copy of TEST-REPORT.md", "A10 check counts, pause audit, save tests, export, human checks"),
    "repo/PERFORMANCE.md": ("copy of PERFORMANCE.md", "ledger item 3: desktop headless CPU only, no Web, no A10 GPU"),
    "repo/HANDOFF.md": ("copy of HANDOFF.md", "run list and test table"),
    "repo/FRICTIONAL.md": ("copy of FRICTIONAL.md", "Zhaohui's ledger account and the five capacities (B17, B28)"),
    "repo/PROJECT-BRIEF.md": ("copy of pitch/PROJECT-BRIEF.md", "the A8 'will exist' list (B16)"),
    "repo/cpu_fsm.gd": ("copy of godot/fighter/cpu_fsm.gd", "five states, 30/90/150 lines, LEVELS, current_state (B18, "
                        "B19, B21)"),
    "repo/settings_store.gd": ("copy of godot/game/settings_store.gd", "path, version-first read, tmp-then-rename "
                               "(B23, B24)"),
    "logs/a10r7_export_release.log": ("run 7 log, read with grep", "release fails, two missing templates (B26)"),
    "logs/a10r7_pack_listing.txt": ("run 7 pack listing, counted with grep", "173 files, 0 from tests/previews (B26)"),
    "logs/a10r7_export_pack.log": ("run 7 log", "export-pack run"),
    "logs/a10_run7_summary.txt": ("run 7 test summary", "counts at run 7"),
    "logs/a10_run8b_summary.txt": ("run 8b test summary", "latest counts (GDD A.1)"),
    "logs/a10_clone_summary.txt": ("run 8a clean clone summary", "every count reproduced; pack list 173 = 173 (B27)"),
    "logs/a10_human_restart_settings_after_launch1.json": ("file after Zhaohui's launch 1", "relaunch human check (B25)"),
    "logs/godot_audit_pause_fsm_60fps.log": ("audit log, read with grep", "8 cases, 799/799 reads, 40/0 (B21)"),
    "logs/godot_mutation_a10_pause_reads_60fps.log": ("mutation log", "16 FAIL lines (B21, B22)"),
    "logs/godot_mutation_a10_newer_overwrite_60fps.log": ("mutation log", "T4 fails when a newer file may be overwritten (B24)"),
    "logs/godot_test_settings_store_60fps.log": ("test log", "T1-T8, 40/0 (B24)"),
    "logs/godot_test_ai_difficulty_60fps.log": ("test log", "25/0 (B19)"),
    "logs/godot_test_fsm_current_state_60fps.log": ("test log", "5/0 (B21)"),
    "images/04_hit.png": ("repository image, in-engine capture", "the GDD's header image"),
    "images/silhouette.png": ("repository mock-up (tools/)", "B09 silhouettes"),
    "images/states_contact.png": ("repository in-engine capture", "states with boxes (§5)"),
    "images/flow_contact.png": ("repository in-engine capture", "built flow (§3)"),
    "images/prop_room_front.png": ("repository in-engine capture", "3D props (§8)"),
}


def main():
    excerpts = json.loads((REEL / "_qc" / "excerpts.json").read_text(encoding="utf-8"))
    ev = []
    for rel, (method, supports) in EVIDENCE.items():
        p = REEL / rel if rel.startswith("capture/") else REEL / "evidence" / rel
        ev.append({"path": p.relative_to(REEL).as_posix(), "sha256": sha(p), "method": method, "supports": supports})
    for fig in sorted((REEL / "figures").glob("*.png")):
        ev.append({"path": f"figures/{fig.name}", "sha256": sha(fig),
                   "method": "drawn by tools/build_figures.py from the evidence copies (sources in "
                             "figures/figures-sources.json)", "supports": "labelled diagram/table, not a screenshot"})
    ledger = {"schema_version": 1,
              "document": {"path": "GDD.md (repository root)", "sha256": sha(GDD),
                           "version": "Version 1 (2026-10-22), Appendix A added 2026-12-17 (run 8b)",
                           "source_revision": "f08a0bf02ed50694c4173341f2f7a25ed2288efd",
                           "hashed_at": datetime.datetime.now().astimezone().isoformat(timespec="seconds")},
              "sections": [{"heading": h, "beat_ids": ids, "coverage": c} for h, ids, c in SECTIONS],
              "excerpts": excerpts, "evidence": ev,
              "note": "Structural ledger. Labels follow GDD A.1. A test pass is never a human approval; the four "
                      "gates are pending and unsigned (A.2)."}
    (REEL / "gdd-evidence.json").write_text(json.dumps(ledger, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(len(ev), "evidence files,", len(excerpts), "excerpts")


if __name__ == "__main__":
    main()
