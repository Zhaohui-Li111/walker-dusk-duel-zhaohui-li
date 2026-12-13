# PROMPTS — every prompt in or behind the film

## On screen

| Beat | Prompt | Status |
|---|---|---|
| B00 | "Please use Walker to convert my game design document about Dusk Duel's CPU opponent into a finite state machine with five states, a debug view I can toggle, real-loop tests, and a three-exercise tutorial with a starter and a solution. I write the rules and the tutorial; you build and check." | **Illustrative reconstruction** written for the film, labelled "reconstructed ask · illustrative" on screen. The A9 work was done step by step in one desktop session (SOURCES.md, A9 tools: "one interactive session (no `claude -p` run in A9)"), not from one Walker run. |
| B28 | "Please use Walker to add one state to my game's AI state machine. Write its entry rule and its priority into the brief first, predict which decisions change, then build it with a real-loop test that reaches it, and let me play it with the debug view on." | Handoff prompt written for the viewer. |

## Behind the work (in the repo)

- The A9 brief (`CHANGE-BRIEF.md`, Revisions 1–8) records Zhaohui's answers to Claude Code's
  questions, as pasted in chat, with Chinese originals; FRICTIONAL.md A9 traces each step to its
  commit. No `claude -p` transcript exists for A9 (SOURCES.md).

## Behind the film

The reel was built by Claude Code (Opus 5.5) as a subagent, from a build request written by the main
Claude Code session for Zhaohui (the A9 film task: Explain → Show → Try, godot-waikthrough walker mode,
Liam narration). No prompt was sent to any paid service. The only outside fetches were two public
sources for B02/B03 (Nystrom's "State" chapter; Orkin's GDC 2006 paper). See BUILD-PROMPT.md to rebuild.
