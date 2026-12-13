extends "res://tests/check_base.gd"
## Exercise 2: the transition rules (learning objective 3).
## Your code: in ai/cpu_fsm.gd, EXERCISE 2 (_decide()). Exercise 1 must be done first.
## Run from the repository root:
##   GODOT_PROJECT=teach/starter scripts/run-test.sh ex2_transitions.gd 60
##
## The three scenarios run in the real loop, P1 driven by key events. At every decision the Spy
## noted what P2 could see: the distance, whether P1 was attacking, P1's state, P2's health and the
## FSM's kick cooldown. From those alone, the rules below say which states are allowed. A state the
## rules do not allow is a FAIL, reported with the situation it was chosen in.
##
##   1  P1 attacking, distance <= 150: BLOCK with the block chance (0.55, or 0.75 below 25 HP);
##      if the roll fails, the next rule decides
##   2  P2 below 25 HP, kick cooling down, distance < 30: RETREAT
##   3  far (> 150): APPROACH
##      middle (> 90 to 150): P1 blocking and kick ready: KICK with the kick chance, else APPROACH;
##                            P1 doing anything else: APPROACH
##      buffer (30-90): kick ready and P1 not attacking: KICK with the kick chance; otherwise, and
##                      on a failed roll, the last movement state: the round's most recent APPROACH
##                      or RETREAT (APPROACH if there is none yet)
##      near (< 30): kick ready and P1 not attacking: KICK with the kick chance, else RETREAT;
##                   otherwise RETREAT
##   "kick ready": the cooldown is 0 when _decide() runs (read() has already counted it down).
##
## Chances are checked over many decisions, with a wide margin: the check only fails a rate that
## is far from the rule's number.

const MIN_SAMPLES := 30


func _run() -> void:
	var runs := []
	runs.append(await scenario("res://scenes/far_opening.tscn", "far opening", "still", 1, 240))
	for s in [11, 12, 13, 14]:
		runs.append(await scenario("res://scenes/close_exchange.tscn", "close exchange", "random", s, 900))
	runs.append(await scenario("res://scenes/close_exchange.tscn", "close exchange", "block", 21, 600))
	for s in [31, 32, 33, 34]:
		runs.append(await scenario("res://scenes/low_health.tscn", "low health", "random", s, 900))
	runs.append(await scenario("res://scenes/low_health.tscn", "low health", "block", 41, 600))
	# P1 walks in and stays in contact: the near distance at low health, so rule 2 comes up even
	# while exercise 3 is not done (lines 30 / 90, brief Revision 8: the random rounds no longer
	# reach it then).
	runs.append(await scenario("res://scenes/low_health.tscn", "low health", "press", 51, 600))

	var all_d := []
	for obs in runs:
		var last_move: int = CpuFsm.State.APPROACH    # the run's most recent APPROACH or RETREAT
		for r in decisions(obs):
			r["last_move"] = last_move
			all_d.append(r)
			if r["state"] == CpuFsm.State.APPROACH or r["state"] == CpuFsm.State.RETREAT:
				last_move = r["state"]
	print("\n== the rules, at %d decisions ==" % all_d.size())
	if all_d.is_empty():
		check(false, "0", "the FSM made decisions in the scenarios (it made none)",
				"finish exercise 1 first: read() must call _decide() every 10 reads (ex1_state_structure.gd).")
		finish()
		return

	var wrong := {}      # rule label -> [count, first example]
	var coverage := {}   # situation -> count
	var block_n := [0, 0, 0, 0]     # attacked: normal decisions, normal BLOCKs, low decisions, low BLOCKs
	var kick_n := [0, 0, 0, 0]      # kick chance taken: normal decisions, normal KICKs, low, low KICKs
	for r in all_d:
		var e := expected(r)
		var got: int = r["state"]
		coverage[e["situation"]] = coverage.get(e["situation"], 0) + 1
		if not (e["allowed"] as Array).has(got):
			var w: Array = wrong.get(e["rule"], [0, ""])
			w[0] += 1
			if w[1] == "":
				w[1] = "%s: chose %s; allowed %s" % [describe(r), state_name(got), (e["allowed"] as Array).map(state_name)]
			wrong[e["rule"]] = w
		if e["attacked"]:
			var i := 2 if e["low"] else 0
			block_n[i] += 1
			if got == CpuFsm.State.BLOCK:
				block_n[i + 1] += 1
		elif e["kick_roll"]:
			var i := 2 if e["low"] else 0
			kick_n[i] += 1
			if got == CpuFsm.State.KICK:
				kick_n[i + 1] += 1

	var labels := {"1": ["1", "P1 attacking within 150 px: BLOCK, or on a failed roll the next rule",
					"rule 1 comes first: test `opponent.is_attacking()` and the distance before anything else, and roll the block chance only there."],
			"2": ["2", "low health, kick cooling down, near: RETREAT",
					"rule 2 (own survival) comes before the distance rules. Low health is health < MAX_HEALTH * LOW_HEALTH; kick ready is cooldown == 0."],
			"3 far": ["3 far", "farther than 150 px: APPROACH",
					"check the order of conditions in _decide(): at more than FAR px, nothing but rule 1 can win over APPROACH."],
			"3 middle": ["3 middle", "more than 90 to 150 px: APPROACH, or KICK against a blocking P1 when the kick is ready",
					"in the middle band only a blocking opponent (state == \"block\") with the kick ready gives a kick roll; everything else approaches."],
			"3 buffer": ["3 buffer", "30-90 px: KICK on the kick roll when ready and P1 is not attacking, else keep the last movement state",
					"between the two lines, do not choose by distance: keep moving the way you last moved (last_move()); only a kick roll can change that."],
			"3 near": ["3 near", "nearer than 30 px: KICK on the kick roll when ready and P1 is not attacking, else RETREAT",
					"near, a kick needs both the kick ready and P1 not attacking; when there is no chance to attack, RETREAT."]}
	for k in labels:
		var w: Array = wrong.get(k, [0, ""])
		var n: int = 0
		for sit in coverage:
			if (sit as String).begins_with(k):
				n += coverage[sit]
		check(n > 0 and w[0] == 0, labels[k][0], "%s (%d decisions, %d not allowed)" % [labels[k][1], n, w[0]], labels[k][2])
		if w[0] > 0:
			print("        first: ", w[1])

	var seen := coverage.keys()
	seen.sort()
	print("    situations seen: ", seen.map(func(s): return "%s %d" % [s, coverage[s]]))
	chance(block_n[0], block_n[1], CpuFsm.BLOCK_CHANCE, "1", "BLOCK when P1 attacks, P2 at full health",
			"roll rng.randf() < BLOCK_CHANCE once, only when P1 is attacking within FAR. Rolling twice, or rolling for every decision, changes the rate.")
	chance(block_n[2], block_n[3], CpuFsm.BLOCK_CHANCE_LOW, "1 low", "BLOCK when P1 attacks, P2 below 25 HP",
			"below 25 % health the block chance is BLOCK_CHANCE_LOW: pick the chance from `low` before the rules.")
	chance(kick_n[0], kick_n[1], CpuFsm.KICK_CHANCE, "3 kick", "KICK when there is a kick roll, P2 at full health",
			"roll rng.randf() < KICK_CHANCE only when the rule allows a kick (middle vs a blocker, or buffer or near with a chance to attack).")
	chance(kick_n[2], kick_n[3], CpuFsm.KICK_CHANCE_LOW, "3 kick low", "KICK when there is a kick roll, P2 below 25 HP",
			"below 25 % health the kick chance is KICK_CHANCE_LOW.")
	finish()


## The states the rules allow at one decision, from what the Spy saw.
func expected(r: Dictionary) -> Dictionary:
	var dist: float = r["dist"]
	var low: bool = r["hp"] < Fighter.MAX_HEALTH * CpuFsm.LOW_HEALTH
	var ready: bool = r["cd_before"] <= 1
	var attacking: bool = r["o_attacking"]
	var e := {"low": low, "attacked": false, "kick_roll": false}
	var allowed := []
	if attacking and dist <= CpuFsm.FAR:
		e["attacked"] = true
		allowed.append(CpuFsm.State.BLOCK)
	var rule := ""
	var situation := ""
	if low and not ready and dist < CpuFsm.RETREAT_LINE:
		rule = "2"
		situation = "2 low, cooling, near"
		allowed.append(CpuFsm.State.RETREAT)
	elif dist > CpuFsm.FAR:
		rule = "3 far"
		situation = "3 far"
		allowed.append(CpuFsm.State.APPROACH)
	elif dist >= CpuFsm.RETREAT_LINE and dist <= CpuFsm.APPROACH_LINE:
		rule = "3 buffer"
		var keep: int = r["last_move"]
		if ready and not attacking:
			situation = "3 buffer, chance to attack"
			e["kick_roll"] = true
			allowed.append_array([CpuFsm.State.KICK, keep])
		else:
			situation = "3 buffer, keep %s" % state_name(keep)
			allowed.append(keep)
	elif dist > CpuFsm.APPROACH_LINE:
		rule = "3 middle"
		if r["o_state"] == "block" and ready:
			situation = "3 middle, P1 blocking, ready"
			e["kick_roll"] = true
			allowed.append_array([CpuFsm.State.KICK, CpuFsm.State.APPROACH])
		else:
			situation = "3 middle, P1 %s" % ("attacking" if attacking else r["o_state"])
			allowed.append(CpuFsm.State.APPROACH)
	else:
		rule = "3 near"
		if ready and not attacking:
			situation = "3 near, chance to attack"
			e["kick_roll"] = true
			allowed.append_array([CpuFsm.State.KICK, CpuFsm.State.RETREAT])
		else:
			situation = "3 near, no chance"
			allowed.append(CpuFsm.State.RETREAT)
	if e["attacked"]:
		situation = "1 attacked / " + situation
	e["rule"] = "1" if e["attacked"] else rule
	e["situation"] = situation
	e["allowed"] = allowed
	return e


func describe(r: Dictionary) -> String:
	return "read %d, %.0f px, P1 %s%s, P2 %d HP, cooldown %d, last move %s" % [r["read"], r["dist"], r["o_state"],
			" (attacking)" if r["o_attacking"] else "", r["hp"], maxi(r["cd_before"] - 1, 0), state_name(r["last_move"])]


## A rate checked against the rule's chance, with a wide margin; skipped (PASS with a note) when
## there are too few samples for the margin to mean anything.
func chance(n: int, hits: int, p: float, label: String, what: String, hint: String) -> void:
	if n < MIN_SAMPLES:
		check(true, label, "%s: only %d samples, rate not checked (needs %d)" % [what, n, MIN_SAMPLES])
		return
	var rate := float(hits) / n
	var tol := maxf(0.12, 3.0 * sqrt(p * (1.0 - p) / n))
	check(absf(rate - p) <= tol, label, "%s: %d of %d = %.2f, rule %.2f +/- %.2f" % [what, hits, n, rate, p, tol], hint)
