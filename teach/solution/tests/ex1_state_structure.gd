extends "res://tests/check_base.gd"
## Exercise 1: the FSM's state structure (learning objectives 1 and 2).
## Your code: in ai/cpu_fsm.gd, EXERCISE 1a (the starting state) and EXERCISE 1b (read()).
## Run from the repository root:
##   GODOT_PROJECT=teach/starter scripts/run-test.sh ex1_state_structure.gd 60
##
## What this checks, in the far-opening scenario with P1 standing still:
##   1  the FSM starts in IDLE, before its first read()
##   2  read() counts every call (one per fight tick)
##   3  the first decision is on read 10, after one decision period of IDLE
##   4  the state always holds one of the State values
##   5  the state changes only on a decision; decisions come every 10 reads (after BLOCK, see
##      exercise 3)
##   6  an illegal state (a value outside State) goes back to IDLE at once, is counted in
##      `errors`, and that read gives an empty Intent
##   7  decisions carry on afterwards


func _run() -> void:
	if not await start("res://scenes/far_opening.tscn", "far opening, P1 still"):
		finish()
		return
	var fsm = spy.fsm
	check(fsm.state == CpuFsm.State.IDLE, "1", "the FSM starts in IDLE (got %s)" % state_name(fsm.state),
			"EXERCISE 1a: give `var state` a starting value from the State enum. A machine must always be in exactly one known state, including before the first tick.")

	await wait_ticks(40)
	check(spy.obs.size() >= 30 and fsm.reads == spy.obs.size(), "2",
			"read() counts its calls: the game called it %d times, `reads` = %d" % [spy.obs.size(), fsm.reads],
			"EXERCISE 1b: read() is the update function the fighter calls once per tick. Add 1 to `reads` at its start.")

	await wait_ticks(160)
	var obs: Array = spy.obs
	var d := decisions(obs)
	check(d.size() > 0 and d[0]["read"] == 10, "3",
			"the first decision is on read 10, counted from 0 (got %s)" % [d[0]["read"] if d.size() > 0 else "no decision in %d reads" % obs.size()],
			"EXERCISE 1b: decide first, then count down. If `ticks_to_decision` has reached 0, call _decide(f); then, on every read, count `ticks_to_decision` down by one. It starts at DECISION_TICKS (10), so the first 10 calls stay IDLE and the 11th call makes the first decision (reads counted from 0: reads 0-9 stay IDLE, read 10 decides).")

	var bad_value := obs.filter(func(r): return not CpuFsm.State.values().has(r["state"]))
	check(obs.size() > 0 and bad_value.is_empty(), "4",
			"on all %d reads the state is one of %s (%d were not)" % [obs.size(), CpuFsm.State.keys(), bad_value.size()],
			"the state must only ever take values from the State enum; set it only through _enter().")

	var bad := []
	var prev_read := -1
	var prev_state := -1
	for r in obs:
		if r["decided"]:
			if prev_read >= 0 and prev_state != CpuFsm.State.BLOCK and r["read"] - prev_read != CpuFsm.DECISION_TICKS:
				bad.append("decision on read %d, %d reads after the last" % [r["read"], r["read"] - prev_read])
			prev_read = r["read"]
			prev_state = r["state"]
		elif r["state"] != r["state_before"]:
			bad.append("read %d: state %s -> %s without a decision" % [r["read"], state_name(r["state_before"]), state_name(r["state"])])
	check(d.size() >= 5 and bad.is_empty(), "5",
			"%d decisions, every %d reads, and the state changes only on them (%d wrong)" % [d.size(), CpuFsm.DECISION_TICKS, bad.size()],
			"between decisions read() must keep the state and only count down. If decisions come every read, check that you decide only when ticks_to_decision has reached 0.")
	for i in mini(bad.size(), 3):
		print("        ", bad[i])

	var at: int = spy.obs.size()     # reads the game has made (not the FSM's own count)
	fsm.state = 99
	print("    SETUP: CpuFsm.state = 99 after read %d (a value outside State)" % at)
	var errors_before: int = obs[-1]["errors"] if obs.size() > 0 else 0
	await wait_until(func(): return spy.obs.size() > at, 30)
	var r: Dictionary = spy.obs[at] if spy.obs.size() > at else {}
	check(not r.is_empty() and r["state"] == CpuFsm.State.IDLE, "6",
			"the next read puts the FSM back in IDLE (got %s)" % [state_name(r.get("state", -1))],
			"EXERCISE 1b: at the start of read(), if State.values() does not contain `state`, set it to IDLE before anything else runs.")
	check(not r.is_empty() and r["errors"] == errors_before + 1, "6",
			"the illegal state is counted once in `errors` (got %s)" % [r.get("errors", "no read")],
			"add 1 to `errors` and log it with push_error(), so the bug is visible instead of silent.")
	check(not r.is_empty() and r["move"] == 0.0 and not r["block"] and r["attack"] == "", "6",
			"that read returns an empty Intent: no move, block or attack",
			"return Intent.new() for that read: never run an action for a state you do not know.")

	await wait_ticks(30)
	var later := decisions(spy.obs.slice(at + 1))
	check(later.size() > 0, "7", "decisions carry on afterwards (%d in the next 30 reads)" % later.size(),
			"after recovering, read() should keep counting down and deciding as usual.")
	await stop()
	finish()
