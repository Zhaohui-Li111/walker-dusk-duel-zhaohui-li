extends "res://tests/check_base.gd"
## Exercise 3: the complete decision, each state's action, repeatable (learning objectives 4 and 5).
## Your code: in ai/cpu_fsm.gd, EXERCISE 3 (_enter() and _act()). Exercises 1 and 2 first.
## Run from the repository root:
##   GODOT_PROJECT=teach/starter scripts/run-test.sh ex3_actions.gd 60
##
## What this checks, in the real loop:
##   1  each state's action: APPROACH walks toward P1, RETREAT walks away, BLOCK holds block,
##      IDLE does nothing, KICK presses kick once, on the read that enters KICK
##   2  a KICK decision starts a kick in the game (P2's state becomes "kick")
##   3  BLOCK is held for 20 reads before the next decision
##   4  two KICK decisions are at least 40 reads apart (the kick cooldown)
##   5  the same scenario with the same seed twice gives the same decisions and the same actions
##   6  the scenarios: far opening, P2 closes the distance; close exchange, P2 lands a kick on a
##      still P1; low health, P2 blocks more often when attacked than at full health


func _run() -> void:
	var runs := {}
	runs["far"] = await scenario("res://scenes/far_opening.tscn", "far opening", "still", 1, 240)
	runs["close_still"] = await scenario("res://scenes/close_exchange.tscn", "close exchange", "still", 2, 300)
	runs["close_a"] = await scenario("res://scenes/close_exchange.tscn", "close exchange", "random", 51, 900)
	runs["close_b"] = await scenario("res://scenes/close_exchange.tscn", "close exchange", "random", 51, 900)
	runs["low_a"] = await scenario("res://scenes/low_health.tscn", "low health", "random", 61, 900)
	runs["low_b"] = await scenario("res://scenes/low_health.tscn", "low health", "random", 61, 900)
	for s in [52, 53, 54]:
		runs["close_%d" % s] = await scenario("res://scenes/close_exchange.tscn", "close exchange", "random", s, 900)
		runs["low_%d" % (s + 10)] = await scenario("res://scenes/low_health.tscn", "low health", "random", s + 10, 900)
	runs["full_block"] = await scenario("res://scenes/close_exchange.tscn", "close exchange", "block", 71, 600)
	runs["low_block"] = await scenario("res://scenes/low_health.tscn", "low health", "block", 71, 600)

	print("\n== actions ==")
	var all := []
	var total_d := 0
	for k in runs:
		all.append_array(runs[k])
		total_d += decisions(runs[k]).size()
	if total_d == 0:
		check(false, "0", "the FSM made decisions in the scenarios (it made none)",
				"finish exercise 1 first: read() must call _decide() every 10 reads (ex1_state_structure.gd).")
		finish()
		return

	# 1  each state's action, read by read
	var bad := {}
	var seen := {}
	for k in runs:
		var obs: Array = runs[k]
		for r in obs:
			var s: int = r["state"]
			if r["state_before"] != s and not r["decided"]:
				continue    # the illegal-state read; exercise 1 covers it
			seen[s] = seen.get(s, 0) + 1
			var toward := signf(r["o_x"] - r["x"])
			var ok := true
			match s:
				CpuFsm.State.IDLE:
					ok = r["move"] == 0.0 and not r["block"] and r["attack"] == ""
				CpuFsm.State.APPROACH:
					ok = r["move"] == toward and not r["block"] and r["attack"] == ""
				CpuFsm.State.RETREAT:
					ok = r["move"] == -toward and not r["block"] and r["attack"] == ""
				CpuFsm.State.BLOCK:
					ok = r["block"] and r["move"] == 0.0 and r["attack"] == ""
				CpuFsm.State.KICK:
					ok = r["move"] == 0.0 and not r["block"] and r["attack"] == ("kick" if r["decided"] else "")
			if not ok:
				var b: Array = bad.get(s, [0, ""])
				b[0] += 1
				if b[1] == "":
					b[1] = "%s, read %d%s: move %s, block %s, attack \"%s\"" % [k, r["read"],
							" (decision)" if r["decided"] else "", r["move"], r["block"], r["attack"]]
				bad[s] = b
	var hints := {CpuFsm.State.IDLE: "IDLE returns an empty Intent.",
			CpuFsm.State.APPROACH: "APPROACH: in _act(), set it.move to the sign of (opponent x - own x), so P2 walks toward P1.",
			CpuFsm.State.RETREAT: "RETREAT: it.move is the opposite sign: away from P1.",
			CpuFsm.State.BLOCK: "BLOCK: set it.block = true and nothing else, on every read of the state.",
			CpuFsm.State.KICK: "KICK: press it.attack = \"kick\" once, on the read that enters KICK; _enter() sets _kick_pending and _act() clears it after the press. Holding it every read is not one kick."}
	for s in CpuFsm.State.values():
		var b: Array = bad.get(s, [0, ""])
		check(seen.get(s, 0) > 0 and b[0] == 0, "1 %s" % state_name(s),
				"%s: the action is right on %d of %d reads" % [state_name(s), seen.get(s, 0) - b[0], seen.get(s, 0)], hints[s])
		if b[0] > 0:
			print("        first wrong: ", b[1])

	# 2  a KICK decision starts a kick in the game
	var kicks := all.filter(func(r): return r["decided"] and r["state"] == CpuFsm.State.KICK)
	var started := kicks.filter(func(r): return r["t"].get("state", "") == "kick")
	var free := kicks.filter(func(r): return r["f_state"] in ["idle", "walk"])
	var free_started := free.filter(func(r): return r["t"].get("state", "") == "kick")
	check(free.size() > 0 and free_started.size() == free.size(), "2",
			"a KICK decision made while P2 was free (idle or walking) starts a kick that tick: %d of %d (all KICK decisions: %d of %d)" % [free_started.size(), free.size(), started.size(), kicks.size()],
			"the Intent's attack must be \"kick\" on the decision read itself, not one read later.")

	# 3  BLOCK is held 20 reads; 4  kicks 40 apart
	var hold_bad := []
	var cd_bad := []
	var blocks := 0
	var pairs := 0
	for k in runs:
		var d := decisions(runs[k])
		var last_kick := -1
		for i in d.size():
			if d[i]["state"] == CpuFsm.State.BLOCK and i + 1 < d.size():
				blocks += 1
				var gap: int = d[i + 1]["read"] - d[i]["read"]
				if gap != CpuFsm.BLOCK_TICKS:
					hold_bad.append("%s: BLOCK at read %d, next decision %d reads later" % [k, d[i]["read"], gap])
			if d[i]["state"] == CpuFsm.State.KICK:
				if last_kick >= 0:
					pairs += 1
					if d[i]["read"] - last_kick < CpuFsm.KICK_COOLDOWN:
						cd_bad.append("%s: kicks at reads %d and %d" % [k, last_kick, d[i]["read"]])
				last_kick = d[i]["read"]
	check(blocks > 0 and hold_bad.is_empty(), "3", "BLOCK is held %d reads before the next decision (%d BLOCKs, %d wrong)" % [CpuFsm.BLOCK_TICKS, blocks, hold_bad.size()],
			"in _enter(), set ticks_to_decision to BLOCK_TICKS when entering BLOCK, DECISION_TICKS otherwise.")
	for i in mini(hold_bad.size(), 3):
		print("        ", hold_bad[i])
	check(pairs > 0 and cd_bad.is_empty(), "4", "kicks are at least %d reads apart (%d pairs, %d too close)" % [CpuFsm.KICK_COOLDOWN, pairs, cd_bad.size()],
			"_enter() starts the cooldown (given), read() counts it down once per read (exercise 1) and _decide() kicks only when it is 0 (exercise 2): check all three.")
	for i in mini(cd_bad.size(), 3):
		print("        ", cd_bad[i])

	# 5  same seed, same decisions and actions
	for pair in [["close_a", "close_b"], ["low_a", "low_b"]]:
		var a: Array = runs[pair[0]]
		var b: Array = runs[pair[1]]
		var first := -1
		for i in maxi(a.size(), b.size()):
			if i >= a.size() or i >= b.size() or _key(a[i]) != _key(b[i]):
				first = i
				break
		check(a.size() > 0 and first == -1, "5", "%s and %s (same scene, same seeds): %d reads, identical %s" % [pair[0], pair[1], a.size(),
				"" if first == -1 else "until read %d" % first],
				"all randomness must come from the FSM's own seeded `rng`, rolled in the same order each run: never randf() or randi() (the global generator), never the clock.")

	# 6  the scenarios
	var far: Array = runs["far"]
	var d0: float = far[0]["dist"] if far.size() > 0 else 0.0
	var d1: float = far[-1]["dist"] if far.size() > 0 else 0.0
	check(far.size() > 0 and d1 < d0 - 60.0, "6 far", "far opening: P2 closes the distance, %.0f -> %.0f px in %d reads" % [d0, d1, far.size()],
			"if P2 stays put, APPROACH is not moving it: check _act().")
	var cs: Array = runs["close_still"]
	var p1_hit := cs.filter(func(r): return r["o_state"] == "hurt").size() > 0
	check(p1_hit, "6 close", "close exchange: P2 lands a kick on a still P1 within %d reads" % cs.size(),
			"if P2 decides KICK but P1 is never hit, the kick is not pressed: check _act().")
	var full_b := [0, 0]
	var low_b := [0, 0]
	for k in runs:
		var t: Array = low_b if (k as String).begins_with("low") else full_b
		for r in decisions(runs[k]):
			if r["o_attacking"] and r["dist"] <= CpuFsm.FAR:
				t[0] += 1
				if r["state"] == CpuFsm.State.BLOCK:
					t[1] += 1
	var full_s := float(full_b[1]) / maxi(full_b[0], 1)
	var low_s := float(low_b[1]) / maxi(low_b[0], 1)
	check(full_b[0] >= 30 and low_b[0] >= 30 and low_s > full_s, "6 low",
			"low health: when P1 attacks, P2 blocks more often below 25 HP, %d of %d = %.2f, than at full health, %d of %d = %.2f" % [low_b[1], low_b[0], low_s, full_b[1], full_b[0], full_s],
			"below 25 HP the block chance is BLOCK_CHANCE_LOW (0.75): check that _decide() uses it, and that BLOCK holds (exercise 3, _enter()).")
	print("    NOTE (not checked): RETREAT share of decisions against a blocking P1: %.2f below 25 HP, %.2f at full health" % [_share(runs["low_block"], CpuFsm.State.RETREAT), _share(runs["full_block"], CpuFsm.State.RETREAT)])
	finish()


func _key(r: Dictionary) -> String:
	return "%d %d %s %s %s" % [r["read"], r["state"], r["move"], r["block"], r["attack"]]


func _share(obs: Array, s: int) -> float:
	var d := decisions(obs)
	if d.is_empty():
		return 0.0
	return float(d.filter(func(r): return r["state"] == s).size()) / d.size()
