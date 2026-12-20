# Gate V — visual QC report

Frames sampled: 46  ·  BLOCKER: 0  ·  MAJOR: 0

Clean — no BLOCKER/MAJOR defects. ✓
---

# Reel QC (Claude Code, 2026-12-18) — "Dusk Duel, Finished"

## Master

`exports/landscape/claude-liam-walker-dusk-duel-zhaohui-li-a10-walkthrough.mp4`: 3840 × 2160, 30 fps, H.264 +
AAC, 364.5 s (6:04.5), 75,727,939 bytes, SHA-256
`ccb3d3ec86e32ea8687d6fdd61a541473aa5299d5f34cb56b629c2912b7a2346` (equal to the `.verified.json`).

## Gates

- `./art godot-waikthrough --check`: **PASS** before final assembly and **PASS** after export (12 implemented
  features, 8 planned, 18 evidence intervals; captures 3840 × 2160, 54.27 s and 34.25 s).
- GATE T (`TYPECHECK.md`): **PASS** on the final run. Two earlier final runs were blocked by §8.9 on B14's
  terminal command (a line ending in a one-letter word, "run B"); reworded, B14 re-rendered.
- Gate V (above): 0 BLOCKER, 0 MAJOR.

## Contact sheets read (`_qc/contact_1..5.png`, frames at 15 / 50 / 85 % of each beat)

Read after each rebuild. Fixed from them: B07 replay running into the pause menu (wrong event), the B07
narration's "white" flash and "orange" arc (both wrong against the capture), the K.O. crop cutting
"AKAKEN WINS", the end-title crop cutting the focused Quit, B11's label running off the frame, B04's
caption naming take 1's scratch folder and overlapping its title line. Left as seen: the settings warning
overlapping Aotake's hat (game), the F2 text cut off at the right wall at the K.O. (game, A9 defect, narrated
in the Verdict), the missing focus outline before the first key press in take 4 (narrated in B02).

## Transcripts (faster-whisper base.en, `_qc/transcripts.json`)

Every narrated beat transcribed; all match the script apart from name recognition ("Arotake", "Akakan",
"Jao Hui", "Nick Bear Brown", "Dusk dual") and one "generated arc" for "generated art" in B07. Outro, from
the master (360.4 s to end): "Dusk dual finished at Nick Bear Brown." = "Dusk Duel, Finished. At Nik Bear
Brown." On screen: "Dusk Duel, Finished." and "@NikBearBrown". The last second (363.5–364.5 s) is digital
silence (−91 dB); no game audio and no jingle in the outro.

## Audio levels (ffmpeg ebur128, master)

Integrated −24.6 LUFS, LRA 5.8 LU, true peak −3.9 dBFS (toolkit window −28 to −18 LUFS, peak ≤ −1 dBTP).
The first export measured −23.9 LUFS with a +1.9 dBFS peak, from B11's game audio at −14.5 LUFS / +0.5 dBFS
peak. B11's game audio is now lowered 10 dB (−24.5 LUFS, −9.5 dBFS), the narration's level; nothing else
in it changed. (`runtime/scripts/loudness_check.py` looks for the master in the reel root and did not run;
the numbers above are measured directly.)

## Not checked here

Nobody has watched or listened to the master end to end. That, the upload and the YouTube metadata are
Zhaohui's.
