extends SceneTree
## A10 run 3: the CPU's difficulty levels (CHANGE-BRIEF.md, Revisions 2-3, Zhaohui's values),
## checked in the real game loop. Run from the repo root:
##   scripts/run-test.sh test_ai_difficulty.gd 60     (also 30, 144, realtime 900)
## main's _physics_process stays on; P1 is driven only by key events (Input.parse_input_event)
## chosen by the test's own seeded generator; P2 keeps the CpuFsm main.gd creates for the round.
## The test never calls the FSM's decision code. Writes, each printed:
##   HARNESS  main.difficulty = level before the title's Enter (what the menu will do in run 5)
##   HARNESS  main.round_number = k - 1 before Enter, so the round's FSM seed is 7270 + k
##   HARNESS  when the round starts, P2's controller (main's own CpuFsm) is wrapped in a Spy that
##            records what P2 could see on each read and forwards the call unchanged
##   SETUP    low-health rounds set P2's health to 20 when the fight starts (< 25 %)
## Reads only: current_state, reason, history, level (through the Spy); Fighter state, position,
## health, is_attacking(); main.phase.
##
## The oracle is the brief's table, written again here independently:
##   L1  main gives P2 a CpuFsm of main.difficulty's level
##   L2  the round-start IDLE lasts one decision period; then decisions every period, 20 after BLOCK
##   L3  KICK decisions at least the level's cooldown apart
##   L4  where rule 1's roll applies (opponent attacking, <= 150 px), BLOCK's share is the level's
##       block chance (low health: its low value), within max(0.12, 3 standard errors)
##   L5  where a kick roll applies (kick ready; middle: opponent blocking; buffer / near: opponent
##       not attacking), KICK's share is the level's kick chance (low health: its low value)
##   L6  measured shares rise from easy to normal to hard (block and kick, normal health)
##   L7  same level, seed and input: identical decisions

const LEVELS := {
	"easy":   {"block": 0.25, "block_low": 0.45, "kick": 0.35, "kick_low": 0.15, "cooldown": 18, "decision": 14},
	"normal": {"block": 0.45, "block_low": 0.65, "kick": 0.55, "kick_low": 0.35, "cooldown": 12, "decision": 10},
	"hard":   {"block": 0.65, "block_low": 0.85, "kick": 0.75, "kick_low": 0.55, "cooldown": 8, "decision": 7},
}
const BLOCK_HOLD := 20
const RETREAT_LINE := 30.0
const APPROACH_LINE := 90.0
const FAR := 150.0
const LOW_HP := 25
const ROUND_TICKS := 1800
const MIN_SAMPLES := 25
const NORMAL_ROUNDS := [1, 2]
const LOW_ROUNDS := [3, 4, 5]
## Added at the first run (2026-12-17): low-health block rolls had 24 and 18 samples (easy, hard),
## under MIN_SAMPLES; these rounds drive P1 to attack more often, for samples only. No value changed.
const AGGRESSIVE_NORMAL := [6, 7]
const AGGRESSIVE_LOW := [8, 9, 10]
const HOLD_TICKS := 3

var checks := 0
var failures := 0
var main: Node
var driver_rng := RandomNumberGenerator.new()


class Spy extends RefCounted:
	var fsm: CpuFsm
	var obs := []
	func _init(inner: CpuFsm) -> void:
		fsm = inner
	func read(f: Fighter) -> Intent:
		var o := f.opponent
		var before := fsm.history.size()
		var rec := {"read": fsm.reads, "dist": absf(o.position.x - f.position.x), "o_state": o.state,
				"o_attacking": o.is_attacking(), "hp": f.health}
		var it := fsm.read(f)
		rec["decided"] = fsm.history.size() > before
		rec["state"] = fsm.current_state
		rec["reason"] = fsm.reason
		obs.append(rec)
		return it


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("A10 difficulty: Godot %s, %d physics ticks/s; headless, nothing is drawn" % [
		Engine.get_version_info().string, ProjectSettings.get_setting("physics/common/physics_ticks_per_second")])
	var shares := {}
	var replay_ref := []
	for level in ["easy", "normal", "hard"]:
		var t: Dictionary = LEVELS[level]
		var normal_rounds := []
		var low_rounds := []
		for k in NORMAL_ROUNDS:
			normal_rounds.append(await play_round(level, k, false))
		for k in LOW_ROUNDS:
			low_rounds.append(await play_round(level, k, true))
		for k in AGGRESSIVE_NORMAL:
			normal_rounds.append(await play_round(level, k, false, true))
		for k in AGGRESSIVE_LOW:
			low_rounds.append(await play_round(level, k, true, true))
		if level == "normal":
			replay_ref = normal_rounds[0]
		var all := normal_rounds + low_rounds
		print("\n== %s: checks over %d rounds ==" % [level, all.size()])
		check_cadence(level, all, t["decision"])
		check_cooldown(level, all, t["cooldown"])
		var n_block := tally_block(normal_rounds)
		var l_block := tally_block(low_rounds)
		var n_kick := tally_kick(normal_rounds, t["cooldown"])
		var l_kick := tally_kick(low_rounds, t["cooldown"])
		shares[level] = {"block": check_share(level, "L4", "block, normal health", n_block, t["block"]),
				"kick": check_share(level, "L5", "kick, normal health", n_kick, t["kick"])}
		check_share(level, "L4", "block, low health", l_block, t["block_low"])
		check_share(level, "L5", "kick, low health", l_kick, t["kick_low"])

	print("\n== L6: easy < normal < hard ==")
	for what in ["block", "kick"]:
		var e: float = shares["easy"][what]
		var n: float = shares["normal"][what]
		var h: float = shares["hard"][what]
		check(e < n and n < h, "L6", "%s share rises with the level: %.2f < %.2f < %.2f" % [what, e, n, h])

	print("\n== L7: determinism ==")
	var again: Array = await play_round("normal", NORMAL_ROUNDS[0], false)
	var d1 := _decisions(replay_ref)
	var d2 := _decisions(again)
	check(d1.size() > 0 and d1 == d2, "L7", "normal, seed %d, same input: identical decisions (%d vs %d)" % [
		7270 + NORMAL_ROUNDS[0], d1.size(), d2.size()])
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


## One round from the title at `level`, FSM seed 7270 + k, P1 driven by seeded random actions.
func play_round(level: String, k: int, low_hp: bool, aggressive := false) -> Array:
	main = load("res://game/main.tscn").instantiate()
	var holder := {}
	main.round_started.connect(func(_n):
		holder["spy"] = Spy.new(main.p2.controller)
		main.p2.controller = holder["spy"])
	root.add_child(main)
	await process_frame
	main.difficulty = level
	main.round_number = k - 1
	await tap(KEY_ENTER)
	if not await wait_until(func(): return main.phase == "fight", 240):
		check(false, "harness", "%s round %d reached the fight (phase %s)" % [level, k, main.phase])
		return []
	var spy: Spy = holder["spy"]
	if low_hp:
		main.p2.health = 20
	var fsm_level: String = spy.fsm.level
	if k == NORMAL_ROUNDS[0] and not low_hp:
		check(fsm_level == level, "L1", "main.difficulty = %s gives P2 a CpuFsm of level %s" % [level, fsm_level])
	driver_rng.seed = k * 131 + (7 if low_hp else 0)
	while main.phase == "fight" and spy.fsm.reads < ROUND_TICKS:
		await p1_random_action(aggressive)
	print("    %s seed %d%s%s: %d reads, %d decisions, ended by %s; P1 %d HP, P2 %d HP" % [
		level, 7270 + k, " (P2 at 20 HP)" if low_hp else "", ", P1 aggressive" if aggressive else "", spy.fsm.reads, spy.fsm.history.size(),
		"K.O." if main.phase != "fight" else "time", main.p1.health, main.p2.health])
	var obs: Array = spy.obs.duplicate()
	for code in [KEY_A, KEY_D, KEY_W, KEY_S, KEY_J, KEY_K, KEY_L]:
		send_key(code, false)
	main.queue_free()
	await process_frame
	await process_frame
	return obs


func check_cadence(level: String, rounds: Array, period: int) -> void:
	var bad := []
	var n := 0
	for obs in rounds:
		var prev := -1
		var prev_state := -1
		for r in obs:
			if not r["decided"]:
				if prev >= 0 and r["state"] != prev_state:
					bad.append("read %d: state changed without a decision" % r["read"])
				prev_state = r["state"]
				continue
			n += 1
			var want := period if prev < 0 else prev + (BLOCK_HOLD if prev_state == CpuFsm.State.BLOCK else period)
			if r["read"] != want:
				bad.append("decision on read %d, expected %d" % [r["read"], want])
			prev = r["read"]
			prev_state = r["state"]
	_report(bad, "L2", "%s: IDLE for the first %d reads, then %d decisions every %d reads (20 after BLOCK)" % [
		level, period, n, period])


func check_cooldown(level: String, rounds: Array, cooldown: int) -> void:
	var bad := []
	var gaps := []
	for obs in rounds:
		var last := -1
		for r in obs:
			if r["decided"] and r["state"] == CpuFsm.State.KICK:
				if last >= 0:
					gaps.append(r["read"] - last)
					if r["read"] - last < cooldown:
						bad.append("KICK on read %d, %d after the last" % [r["read"], r["read"] - last])
				last = r["read"]
	_report(bad, "L3", "%s: %d KICK gaps, shortest %s, none under %d" % [
		level, gaps.size(), gaps.min() if gaps.size() > 0 else "-", cooldown])


## [successes, samples] for rule 1's roll.
func tally_block(rounds: Array) -> Array:
	var yes := 0
	var n := 0
	for obs in rounds:
		for r in obs:
			if r["decided"] and r["o_attacking"] and r["dist"] <= FAR:
				n += 1
				if r["state"] == CpuFsm.State.BLOCK:
					yes += 1
	return [yes, n]


## [successes, samples] for the kick rolls, after rule 1 did not choose BLOCK.
func tally_kick(rounds: Array, cooldown: int) -> Array:
	var yes := 0
	var n := 0
	for obs in rounds:
		var last_kick := -1
		for r in obs:
			if not r["decided"]:
				continue
			var ready: bool = last_kick < 0 or r["read"] - last_kick >= cooldown
			# rule 2 (low health, cooling down, near) needs a kick that is not ready: no roll there
			var rolled := false
			if r["state"] != CpuFsm.State.BLOCK and ready and r["dist"] <= FAR:
				var d: float = r["dist"]
				if d > APPROACH_LINE:
					rolled = r["o_state"] == "block"
				else:
					rolled = not r["o_attacking"]
			if rolled:
				n += 1
				if r["state"] == CpuFsm.State.KICK:
					yes += 1
			if r["state"] == CpuFsm.State.KICK:
				last_kick = r["read"]
	return [yes, n]


func check_share(level: String, rule: String, what: String, tally: Array, want: float) -> float:
	var yes: int = tally[0]
	var n: int = tally[1]
	var share := float(yes) / n if n > 0 else -1.0
	var margin := maxf(0.12, 3.0 * sqrt(want * (1.0 - want) / maxf(n, 1)))
	check(n >= MIN_SAMPLES and absf(share - want) <= margin, rule,
		"%s, %s: %d of %d = %.2f, expected %.2f +/- %.2f%s" % [level, what, yes, n, share, want, margin,
		"" if n >= MIN_SAMPLES else " (too few samples, need %d)" % MIN_SAMPLES])
	return share


func _decisions(obs: Array) -> Array:
	return obs.filter(func(r): return r["decided"]).map(func(r): return [r["read"], r["state"], r["reason"]])


func _report(bad: Array, rule: String, msg: String) -> void:
	check(bad.is_empty(), rule, msg + ("" if bad.is_empty() else "; %d wrong, first: %s" % [bad.size(), bad[0]]))


## One of P1's actions, chosen by the test's seeded generator; 12 ticks each (as test_ai_fsm.gd).
## Aggressive: half the time P1 walks in and attacks (kick or punch), the rest as usual.
func p1_random_action(aggressive := false) -> void:
	var toward := KEY_D if main.p2.position.x > main.p1.position.x else KEY_A
	var away := KEY_A if toward == KEY_D else KEY_D
	if aggressive and driver_rng.randf() < 0.5:
		await hold(toward, 6)
		await tap(KEY_K if driver_rng.randf() < 0.5 else KEY_J)
		await wait_ticks(9)
		return
	var roll := driver_rng.randf()
	if roll < 0.25:
		await hold(toward, 12)
	elif roll < 0.35:
		await hold(away, 12)
	elif roll < 0.50:
		await tap(KEY_K)
		await wait_ticks(9)
	elif roll < 0.65:
		await tap(KEY_J)
		await wait_ticks(9)
	elif roll < 0.80:
		await hold(KEY_L, 12)
	elif roll < 0.85:
		await hold(KEY_S, 12)
	elif roll < 0.90:
		await tap(KEY_W)
		await wait_ticks(9)
	else:
		await wait_ticks(12)


func send_key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func tap(code: Key) -> void:
	send_key(code, true)
	await wait_ticks(HOLD_TICKS)
	send_key(code, false)


func hold(code: Key, n: int) -> void:
	send_key(code, true)
	await wait_ticks(n)
	send_key(code, false)


func wait_until(cond: Callable, max_ticks: int) -> bool:
	var limit := Engine.get_physics_frames() + max_ticks
	while not cond.call():
		if Engine.get_physics_frames() > limit:
			return false
		await process_frame
	return true


func wait_ticks(n: int) -> void:
	var limit := Engine.get_physics_frames() + n
	while Engine.get_physics_frames() < limit:
		await process_frame


func check(cond: bool, rule: String, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
	print("%s [%s] %s" % ["PASS" if cond else "FAIL", rule, msg])
