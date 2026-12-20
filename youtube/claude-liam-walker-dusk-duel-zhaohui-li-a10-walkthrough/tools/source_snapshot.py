#!/usr/bin/env python3
"""build_id for coverage.json: SHA-256 over "<relpath>\\0<sha256(file bytes)>\\n" for every file git tracks
under godot/ at the source revision, paths sorted, hashing the working-tree bytes (godot/ is clean, so they
equal the committed blobs at f08a0bf). Writes SOURCE-SNAPSHOT.json (per-file manifest) and prints the id."""
import hashlib, json, pathlib, subprocess
REEL = pathlib.Path(__file__).resolve().parent.parent
REPO = REEL.parent.parent
REV = "f08a0bf02ed50694c4173341f2f7a25ed2288efd"
status = subprocess.run(["git", "status", "--porcelain", "--", "godot"], cwd=REPO, capture_output=True, text=True, check=True).stdout
assert status == "", f"godot/ is not clean:\n{status}"
files = sorted(subprocess.run(["git", "ls-tree", "-r", "--name-only", REV, "godot"], cwd=REPO, capture_output=True,
                              text=True, check=True).stdout.split("\n"))
files = [f for f in files if f]
man, h = {}, hashlib.sha256()
for f in files:
    d = hashlib.sha256((REPO / f).read_bytes()).hexdigest()
    man[f] = d
    h.update(f"{f}\0{d}\n".encode())
bid = h.hexdigest()
(REEL / "SOURCE-SNAPSHOT.json").write_text(json.dumps({"revision": REV, "build_id": bid, "files": len(files),
    "method": "sha256 over '<relpath>\\0<sha256(file)>\\n' for git ls-tree -r --name-only <rev> godot, sorted",
    "manifest": man}, indent=1) + "\n", encoding="utf-8")
print(bid, len(files))
