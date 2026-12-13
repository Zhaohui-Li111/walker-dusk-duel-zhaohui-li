extends SceneTree
## A9 step 2b: the CPU FSM's observable rules (CHANGE-BRIEF.md, "Observable rules" and Revisions
## 2-4), checked in the real game loop. Run from the repo root:
##   scripts/run-test.sh test_ai_fsm.gd 60
## main's _physics_process stays on; P1 is driven only by key events (Input.parse_input_event),
## from a script or from the test's own seeded RandomNumberGenerator; P2 is the CpuFsm.
## The test never calls the FSM's decision code. Writes, each printed:
##   HARNESS  when a round starts, P2's controller is wrapped in a Spy with a CpuFsm of a seed the
##            test chooses. The game itself still calls read() once per fight tick; the Spy only
##            records what P2 could see at that moment (distance, P1's state, healths) and then
##            forwards the call unchanged.
##   SETUP    scenario C sets P2's health to 20 when the fight starts (low health, < 25).
##   SETUP    scenario E writes an illegal value into the FSM's state once.
## The test's own oracle is the spec in the brief, written again here independently: for each
## decision it works out which rule applies and which states that rule allows (a roll allows two),
## then counts how often each roll chose its first option, against the brief's chances.
##
## Rules (R) and checks:
##   R1  round start: IDLE for the first 10 reads, no movement; the first decision is read 10
##   R2  decisions only every 10 reads; after BLOCK, 20
##   R3  far (> 150 px): APPROACH, and P2 walks toward P1
##   R4  middle (> 90 to 150): opponent blocking and kick ready: KICK with the kick chance, else
##       APPROACH; any other opponent state (incl. retreating): APPROACH
##   R5  near (< 30): kick ready and opponent not attacking: KICK with the kick chance, else RETREAT;
##       otherwise RETREAT. Buffer (30-90, Revisions 7-8): kick ready and opponent not attacking: KICK
##       with the kick chance; otherwise, and on a failed roll, the last APPROACH / RETREAT of the
##       round (APPROACH if none). Buffer kick rolls are counted with the near ones.
##   R6  opponent attacking within 150 px: BLOCK with the block chance, else the next rule
##   R7  low health (< 25): block chance 0.75, kick chance 0.3; cooling down and near: RETREAT
##   R8  kick cooldown: KICK decisions >= 40 reads apart; P2's kicks >= 40 ticks apart
##   R9  the state's action reaches the fighter: KICK starts a kick, BLOCK blocks, APPROACH and
##       RETREAT walk toward / away (checked where P2 can act)
##   R10 same seed and same input: identical decisions
##   R11 an illegal state: back to IDLE at once, error counted, no action that tick
##   R12 authority: cpu_fsm.gd writes nothing on a Fighter

const HOLD_TICKS := 3
const WALL_LIMIT_MS := 110000
const ROUND_TICKS := 2400
const RETREAT_LINE := 30.0
const APPROACH_LINE := 90.0
const FAR := 150.0
const LOW_HP := 25
const COOLDOWN := 40
const CHANCES := {"block": 0.55, "block low": 0.75, "kick near": 0.5, "kick near low": 0.3,
		"kick middle": 0.5, "kick middle low": 0.3}
const MIN_SAMPLES := 30
const SEEDS_B := [101, 102, 103, 104]
const SEEDS_C := [201, 202, 203, 204, 205, 206]
const SEEDS_D := [401, 402, 403, 404]    # 403 added with Revision 7: the buffer left the middle kick 5 samples short;
                                         # 404 (low health) with Revision 8: the low middle kick was 9 short

var checks := 0
var failures := 0
var started_ms := 0
var finished := false
var main: Node
var ticklog: TickLog
var driver_rng := RandomNumberGenerator.new()


## Wraps P2's CpuFsm. The game calls read(); the Spy records and forwards.
class Spy extends RefCounted:
	var fsm: CpuFsm
	var obs := []            # one per read: what P2 could see, and what the FSM then was
	func _init(s: int) -> void:
		fsm = CpuFsm.new(s)
	func read(f: Fighter) -> Intent:
		var o := f.opponent
		var before := fsm.history.size()
		var rec := {"tick": Engine.get_physics_frames(), "read": fsm.reads,
				"dist": absf(o.position.x - f.position.x), "o_state": o.state,
				"o_attacking": o.is_attacking(), "o_vx": o.velocity.x, "o_x": o.position.x,
				"x": f.position.x, "hp": f.health, "f_state": f.state}
		var it := fsm.read(f)
		rec["decided"] = fsm.history.size() > before
		rec["state"] = fsm.state
		rec["reason"] = fsm.reason
		rec["errors"] = fsm.errors
		rec["move"] = it.move
		rec["block"] = it.block
		rec["attack"] = it.attack
		obs.append(rec)
		return it


## Records P2 at the end of each physics tick, after main stepped both fighters.
class TickLog extends Node:
	var main: Node
	var ticks := {}
	var p2_kicks := []
	func _ready() -> void:
		process_physics_priority = 1000
	func _physics_process(_d: float) -> void:
		if is_instance_valid(main):
			ticks[Engine.get_physics_frames()] = {"state": main.p2.state, "vx": main.p2.velocity.x,
					"x": main.p2.position.x, "hitstop": main.hitstop}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	started_ms = Time.get_ticks_msec()
	ticklog = TickLog.new()
	root.add_child(ticklog)
	print("A9 FSM rules: Godot %s, %d physics ticks/s; headless, nothing is drawn" % [
		Engine.get_version_info().string, ProjectSettings.get_setting("physics/common/physics_ticks_per_second")])
	check(_static_authority(), "R12", "cpu_fsm.gd assigns nothing on a Fighter (f., o., opponent.)")

	var a := await scenario_far_opening()
	var normal := []
	for s in SEEDS_B:
		normal.append(await mixed_round("B seed %d: mixed P1 input, normal health" % s, s, false))
	var low := []
	for s in SEEDS_C:
		low.append(await mixed_round("C seed %d: mixed P1 input, P2 at 20 HP" % s, s, true))
	var wall := []
	for i in SEEDS_D.size():
		wall.append(await block_wall_round("D seed %d: P1 holds block all round%s" % [
			SEEDS_D[i], ", P2 at 20 HP" if i % 2 == 1 else ""], SEEDS_D[i], i % 2 == 1))
	var again := await mixed_round("B seed %d again: same seed, same input" % SEEDS_B[0], SEEDS_B[0], false)
	await scenario_illegal_state()

	var rounds := [a] + normal + low + wall
	print("\n== R2, R8, R9 over %d rounds ==" % rounds.size())
	check_cadence(rounds)
	check_cooldown(rounds)
	check_actions(rounds)
	print("\n== R3-R7: every decision against the brief's rules ==")
	check_rules(rounds)
	print("\n== R10: determinism ==")
	var d1 := _decisions(normal[0])
	var d2 := _decisions(again)
	check(d1.size() > 0 and d1 == d2, "R10",
			"seed %d with the same input gives identical decisions (%d vs %d)" % [SEEDS_B[0], d1.size(), d2.size()])
	finish()


## A: round 1 from the title, P1 does nothing. R1 and R3.
func scenario_far_opening() -> Array:
	var spy := await start_round("A: far opening, P1 idle (R1, R3)", 7271, false)
	if spy == null:
		return []
	await wait_until(func(): return spy.fsm.reads >= 80 or main.phase != "fight", 200)
	var obs: Array = spy.obs
	var first10 := obs.slice(0, 10)
	check(first10.size() == 10 and first10.all(func(r): return r["state"] == CpuFsm.State.IDLE and not r["decided"]),
			"R1", "the first 10 reads are IDLE with no decision")
	var x0: float = obs[0]["x"] if obs.size() > 0 else 0.0
	check(first10.all(func(r): return absf(r["x"] - x0) < 0.001 and r["move"] == 0.0), "R1",
			"and P2 does not move during them (x stays %.1f)" % x0)
	var d := obs.filter(func(r): return r["decided"])
	check(d.size() > 0 and d[0]["read"] == 10, "R1",
			"the first decision is on read 10 (got %s)" % [d[0]["read"] if d.size() > 0 else "none"])
	check(d.size() > 0 and d[0]["state"] == CpuFsm.State.APPROACH and d[0]["dist"] > FAR, "R3",
			"at %.0f px (> 150) it is APPROACH (got %s)" % [d[0]["dist"] if d.size() > 0 else 0.0,
			CpuFsm.state_name(d[0]["state"]) if d.size() > 0 else "none"])
	var t := ticklog.ticks
	var walked_in: bool = d.size() > 0 and t.has(d[0]["tick"] + 10) and t[d[0]["tick"] + 10]["x"] < t[d[0]["tick"]]["x"] - 5.0
	check(walked_in, "R3", "and P2 walks toward P1 (x falls by more than 5 px in the next 10 ticks)")
	var result := _with_ticks(obs)
	await end_round()
	return result


## B and C: a long round with P1 driven by the test's seeded random actions.
func mixed_round(title: String, fsm_seed: int, low_hp: bool) -> Array:
	var spy := await start_round(title, fsm_seed, low_hp)
	if spy == null:
		return []
	driver_rng.seed = fsm_seed * 31
	while main.phase == "fight" and spy.fsm.reads < ROUND_TICKS and not _timed_out():
		await p1_random_action()
	var obs: Array = _with_ticks(spy.obs)
	var kos := "K.O." if main.phase != "fight" else "time"
	print("    round ended by %s after %d reads, %d decisions; P1 %d HP, P2 %d HP" % [
		kos, spy.fsm.reads, spy.fsm.history.size(), main.p1.health, main.p2.health])
	await end_round()
	return obs


## D: P1 holds block the whole round, so P2 often meets a blocking opponent at middle distance
## (R4's kick roll needs samples). P1 never attacks, so the round runs to ROUND_TICKS.
func block_wall_round(title: String, fsm_seed: int, low_hp: bool) -> Array:
	var spy := await start_round(title, fsm_seed, low_hp)
	if spy == null:
		return []
	send_key(KEY_L, true)
	print("    INPUT: L held from the start")
	await wait_until(func(): return spy.fsm.reads >= ROUND_TICKS or main.phase != "fight", ROUND_TICKS + 60)
	send_key(KEY_L, false)
	var obs: Array = _with_ticks(spy.obs)
	print("    round ran %d reads, %d decisions; P1 %d HP, P2 %d HP" % [
		spy.fsm.reads, spy.fsm.history.size(), main.p1.health, main.p2.health])
	await end_round()
	return obs


## Attaches the TickLog record of each read's tick (and the tick before) to the read, so the
## checks over all rounds can use it after the round's scene is gone.
func _with_ticks(obs: Array) -> Array:
	var out := []
	for r in obs:
		var c: Dictionary = r.duplicate()
		c["t"] = ticklog.ticks.get(r["tick"], {})
		c["t_prev"] = ticklog.ticks.get(r["tick"] - 1, {})
		out.append(c)
	return out


## E: an illegal state value written once. R11.
func scenario_illegal_state() -> void:
	var spy := await start_round("E: illegal state written once (R11)", 301, false)
	if spy == null:
		return
	await wait_until(func(): return spy.fsm.reads >= 45, 120)
	var read_at := spy.fsm.reads
	spy.fsm.state = 99
	print("    SETUP: CpuFsm.state = 99 after read %d (writes no fight state)" % read_at)
	await wait_until(func(): return spy.fsm.reads > read_at, 30)
	var r: Dictionary = spy.obs[read_at] if spy.obs.size() > read_at else {}
	check(not r.is_empty() and r["state"] == CpuFsm.State.IDLE and r["reason"] == "illegal state", "R11",
			"the next read returns to IDLE with reason 'illegal state' (got %s, %s)" % [
			CpuFsm.state_name(r.get("state", -1)), r.get("reason", "none")])
	check(not r.is_empty() and r["errors"] == 1, "R11", "the error is counted once (got %s)" % [r.get("errors", "none")])
	check(not r.is_empty() and r["move"] == 0.0 and not r["block"] and r["attack"] == "", "R11",
			"that read gives no action: no move, block or attack")
	await wait_until(func(): return spy.fsm.reads >= read_at + 25, 60)
	var later := spy.obs.slice(read_at + 1).filter(func(x): return x["decided"])
	check(later.size() > 0, "R11", "decisions continue afterwards (%d in the next 24 reads)" % later.size())
	await end_round()


# --- checks over all rounds -------------------------------------------------------------------

func check_cadence(rounds: Array) -> void:
	var bad := []
	var n := 0
	for obs in rounds:
		var prev := -1
		var prev_state := -1
		for r in obs:
			if not r["decided"]:
				if prev >= 0 and r["state"] != prev_state and r["reason"] != "illegal state":
					bad.append("read %d: state changed without a decision" % r["read"])
				prev_state = r["state"]
				continue
			n += 1
			var want := 10 if prev < 0 else prev + (20 if prev_state == CpuFsm.State.BLOCK else 10)
			if r["read"] != want:
				bad.append("decision on read %d, expected %d (previous %s on read %d)" % [
					r["read"], want, CpuFsm.state_name(prev_state), prev])
			prev = r["read"]
			prev_state = r["state"]
	_report(bad, "R2", "%d decisions fall every 10 reads (20 after BLOCK), and the state changes only on them" % n)


func check_cooldown(rounds: Array) -> void:
	var bad := []
	var kicks := 0
	for obs in rounds:
		var last := -1000
		var last_tick := -1000
		for r in obs:
			if r["decided"] and r["state"] == CpuFsm.State.KICK:
				kicks += 1
				if r["read"] - last < COOLDOWN:
					bad.append("KICK on read %d, %d reads after the last" % [r["read"], r["read"] - last])
				last = r["read"]
			var t: Dictionary = r["t"]
			var tp: Dictionary = r["t_prev"]
			if t.get("state", "") == "kick" and tp.get("state", "") != "kick":
				if r["tick"] - last_tick < COOLDOWN:
					bad.append("P2 started a kick on tick %d, %d ticks after the last" % [r["tick"], r["tick"] - last_tick])
				last_tick = r["tick"]
	check(kicks > 0, "R8", "KICK was chosen at least once (%d times)" % kicks)
	_report(bad, "R8", "KICK decisions and P2's kicks are at least %d apart" % COOLDOWN)


func check_actions(rounds: Array) -> void:
	var counts := {"KICK": 0, "BLOCK": 0, "APPROACH": 0, "RETREAT": 0}
	var bad := []
	for obs in rounds:
		for r in obs:
			if not r["decided"] or not (r["f_state"] in ["idle", "walk", "crouch"]):
				continue
			var t: Dictionary = r["t"]
			if t.is_empty() or t["hitstop"] > 0:
				continue
			var toward := signf(r["o_x"] - r["x"])
			var name := CpuFsm.state_name(r["state"])
			var ok := true
			match r["state"]:
				CpuFsm.State.KICK: ok = t["state"] == "kick"
				CpuFsm.State.BLOCK: ok = t["state"] == "block"
				CpuFsm.State.APPROACH: ok = t["state"] == "walk" and signf(t["vx"]) == toward
				CpuFsm.State.RETREAT: ok = t["state"] == "walk" and signf(t["vx"]) == -toward
				_: continue
			counts[name] += 1
			if not ok:
				bad.append("read %d %s: P2 %s, vx %.1f, toward %d" % [r["read"], name, t["state"], t["vx"], toward])
	for k in counts:
		check(counts[k] > 0, "R9", "%s was decided where P2 could act (%d times)" % [k, counts[k]])
	_report(bad, "R9", "on those ticks P2 kicks, blocks, or walks toward / away as the state says")


## The brief's rules, written again for the test. Returns [bucket, first option, second option];
## a roll allows either option, everything else exactly the first.
func expected(r: Dictionary, kick_ready: bool, last_move: int) -> Array:
	var low: bool = r["hp"] < LOW_HP
	var dist: float = r["dist"]
	var att: bool = r["o_attacking"]
	var rest := _after_block_roll(r, kick_ready, low, last_move)
	if att and dist <= FAR:
		return ["block low" if low else "block", CpuFsm.State.BLOCK, rest[1]]
	return rest


func _after_block_roll(r: Dictionary, kick_ready: bool, low: bool, last_move: int) -> Array:
	var dist: float = r["dist"]
	var att: bool = r["o_attacking"]
	if low and not kick_ready and dist < RETREAT_LINE:
		return ["low, cooling, near", CpuFsm.State.RETREAT, CpuFsm.State.RETREAT]
	if dist > FAR:
		return ["far", CpuFsm.State.APPROACH, CpuFsm.State.APPROACH]
	if dist > APPROACH_LINE:
		if r["o_state"] == "block" and kick_ready:
			return ["kick middle low" if low else "kick middle", CpuFsm.State.KICK, CpuFsm.State.APPROACH]
		var away: bool = r["o_state"] == "walk" and r["o_vx"] * signf(r["o_x"] - r["x"]) > 0.0
		return ["middle, opponent retreating" if away else "middle, other", CpuFsm.State.APPROACH, CpuFsm.State.APPROACH]
	if dist >= RETREAT_LINE:
		if kick_ready and not att:
			return ["kick near low" if low else "kick near", CpuFsm.State.KICK, last_move]
		return ["buffer, keep moving", last_move, last_move]
	if kick_ready and not att:
		return ["kick near low" if low else "kick near", CpuFsm.State.KICK, CpuFsm.State.RETREAT]
	return ["near, no chance", CpuFsm.State.RETREAT, CpuFsm.State.RETREAT]


func check_rules(rounds: Array) -> void:
	var buckets := {}            # name -> [n, first option chosen]
	var bad := []
	for obs in rounds:
		var last_kick := -1000
		var last_move: int = CpuFsm.State.APPROACH
		for r in obs:
			if not r["decided"]:
				continue
			var e := expected(r, r["read"] - last_kick >= COOLDOWN, last_move)
			var b: Array = buckets.get(e[0], [0, 0])
			b[0] += 1
			if r["state"] == e[1]:
				b[1] += 1
			buckets[e[0]] = b
			if r["state"] != e[1] and r["state"] != e[2]:
				bad.append("read %d at %.1f px, P1 %s%s, P2 %d HP: %s, the brief allows %s (rule '%s')" % [
					r["read"], r["dist"], r["o_state"], " attacking" if r["o_attacking"] else "", r["hp"],
					CpuFsm.state_name(r["state"]), _names(e), e[0]])
			if r["state"] == CpuFsm.State.APPROACH or r["state"] == CpuFsm.State.RETREAT:
				last_move = r["state"]
			if r["state"] == CpuFsm.State.KICK:
				last_kick = r["read"]
	var names: Array = buckets.keys()
	names.sort()
	for k in names:
		print("    bucket %-28s n %4d  first option %4d" % [k, buckets[k][0], buckets[k][1]])
	_report(bad, "R3-R7", "every decision is one the brief's rules allow")
	for k in ["far", "middle, other", "middle, opponent retreating", "buffer, keep moving", "near, no chance", "low, cooling, near"]:
		check(buckets.get(k, [0])[0] > 0, _rule_of(k), "rule exercised: %s (%d decisions)" % [k, buckets.get(k, [0])[0]])
	for k in CHANCES:
		var b: Array = buckets.get(k, [0, 0])
		var p: float = CHANCES[k]
		if b[0] < MIN_SAMPLES:
			check(false, _rule_of(k), "%s: at least %d samples to measure chance %.2f (got %d)" % [k, MIN_SAMPLES, p, b[0]])
			continue
		var got: float = float(b[1]) / b[0]
		var tol := maxf(0.12, 3.0 * sqrt(p * (1.0 - p) / b[0]))
		check(absf(got - p) <= tol, _rule_of(k), "%s: chosen %d of %d = %.2f, brief %.2f (tolerance %.2f)" % [
			k, b[1], b[0], got, p, tol])


func _rule_of(bucket: String) -> String:
	if bucket.begins_with("block"):
		return "R7" if bucket.ends_with("low") else "R6"
	if bucket.ends_with("low") or bucket.begins_with("low"):
		return "R7"
	if bucket == "far":
		return "R3"
	if bucket.begins_with("middle") or bucket.begins_with("kick middle"):
		return "R4"
	return "R5"


func _names(e: Array) -> String:
	return CpuFsm.state_name(e[1]) if e[1] == e[2] else "%s or %s" % [CpuFsm.state_name(e[1]), CpuFsm.state_name(e[2])]


func _decisions(obs: Array) -> Array:
	return obs.filter(func(r): return r["decided"]).map(func(r): return [r["read"], r["state"], r["reason"]])


func _report(bad: Array, rule: String, msg: String) -> void:
	check(bad.is_empty(), rule, msg + ("" if bad.is_empty() else " (%d wrong)" % bad.size()))
	for i in mini(bad.size(), 5):
		print("        ", bad[i])


func _static_authority() -> bool:
	var src := FileAccess.get_file_as_string("res://fighter/cpu_fsm.gd")
	var lines := []
	for l in src.split("\n"):
		lines.append(l.split("#")[0])
	var re := RegEx.create_from_string("\\b(f|o|opponent|f\\.opponent)\\.[a-z_]+(\\.[a-z_]+)?\\s*([+\\-*/]?=)(?!=)")
	for l in lines:
		if re.search(l) != null:
			print("        writes a Fighter: ", l.strip_edges())
			return false
	return src.length() > 0


# --- harness ----------------------------------------------------------------------------------

func start_round(title: String, fsm_seed: int, low_hp: bool) -> Spy:
	print("\n== %s ==" % title)
	main = load("res://game/main.tscn").instantiate()
	var spy := Spy.new(fsm_seed)
	main.round_started.connect(func(_n): main.p2.controller = spy)
	root.add_child(main)
	ticklog.main = main
	ticklog.ticks.clear()
	await process_frame
	await tap(KEY_ENTER, "Enter (title)")
	if not await wait_until(func(): return main.phase == "fight", 240):
		check(false, "harness", "the intro reached the fight (phase %s)" % main.phase)
		return null
	print("    HARNESS (writes no fight state): P2's controller wrapped in a Spy around CpuFsm.new(%d)" % fsm_seed)
	if low_hp:
		main.p2.health = 20
		print("    SETUP: P2 health = 20 at the start of the fight")
	return spy


func end_round() -> void:
	for k in [KEY_A, KEY_D, KEY_W, KEY_S, KEY_J, KEY_K, KEY_L]:
		send_key(k, false)
	ticklog.main = null
	main.queue_free()
	await process_frame
	await process_frame


## One of P1's actions, chosen by the test's seeded generator; 12 ticks each.
func p1_random_action() -> void:
	var toward := KEY_D if main.p2.position.x > main.p1.position.x else KEY_A
	var away := KEY_A if toward == KEY_D else KEY_D
	var roll := driver_rng.randf()
	if roll < 0.25:
		await hold(toward, 12)
	elif roll < 0.35:
		await hold(away, 12)
	elif roll < 0.50:
		await tap(KEY_K, "")
		await wait_ticks(9)
	elif roll < 0.65:
		await tap(KEY_J, "")
		await wait_ticks(9)
	elif roll < 0.80:
		await hold(KEY_L, 12)
	elif roll < 0.85:
		await hold(KEY_S, 12)
	elif roll < 0.90:
		await tap(KEY_W, "")
		await wait_ticks(9)
	else:
		await wait_ticks(12)


func _timed_out() -> bool:
	return Time.get_ticks_msec() - started_ms > WALL_LIMIT_MS


func send_key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func tap(code: Key, label: String) -> void:
	send_key(code, true)
	if label != "":
		print("    INPUT: %s" % label)
	await wait_ticks(HOLD_TICKS)
	send_key(code, false)


func hold(code: Key, n: int) -> void:
	send_key(code, true)
	await wait_ticks(n)
	send_key(code, false)


func wait_until(cond: Callable, max_ticks: int) -> bool:
	var limit := Engine.get_physics_frames() + max_ticks
	while not cond.call():
		if Engine.get_physics_frames() > limit or _timed_out():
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


func finish() -> void:
	if finished:
		return
	finished = true
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)
