extends SceneTree
## A10 audit (CHANGE-BRIEF.md, prediction 9 and review note A9): does pausing the finished game
## change what the CPU FSM does? No A9 test paused the game. Run from the repo root:
##   scripts/run-test.sh audit_pause_fsm.gd 60      (also 30, 144 and realtime)
##
## Method. A reference round is played without a pause; then one round per case is played with
## the same FSM seed and the same scripted P1, and paused with the real pause key (Esc, through
## Input.parse_input_event) once the case's moment arrives, for PAUSE_TICKS physics ticks, then
## resumed with Esc. Everything is compared per fight read, so wall-clock and frame rate drop out.
## Writes, each printed:
##   HARNESS  when a round starts, P1's controller is a ScriptedController (fixture printed below)
##            and P2's a Spy around CpuFsm.new(SEED); the game still calls read() once per fight
##            tick, the Spy records what it saw and forwards the call unchanged.
## Reads only: current_state, reason, history (through the Spy), main.paused, main.phase,
## main.hitstop, Fighter.state / position / health.
##
## Checks per case:
##   P1  the pause landed in the intended moment (state or condition, printed)
##   P2  while paused (main.paused true for PAUSE_TICKS physics ticks) the FSM made no read, its
##       current_state, reason and decision count did not change, and neither fighter moved
##   P3  after resuming, every read's record (state, reason, decision, distance, both fighters'
##       state and health) equals the reference round's record for the same read

const SEED := 8128
const PAUSE_TICKS := 120
const COMPARE_READS := 900
const FIXTURE := [
	{"frames": 40},
	{"frames": 50, "move": 1.0},
	{"frames": 1, "attack": "kick"}, {"frames": 30},
	{"frames": 40, "block": true},
	{"frames": 30, "move": -1.0},
	{"frames": 1, "attack": "punch"}, {"frames": 25},
	{"frames": 35, "move": 1.0},
	{"frames": 1, "attack": "kick"}, {"frames": 30},
]

var checks := 0
var failures := 0
var main: Node


class Spy extends RefCounted:
	var fsm: CpuFsm
	var main: Node
	var obs := []
	func _init(s: int) -> void:
		fsm = CpuFsm.new(s)
	func read(f: Fighter) -> Intent:
		var before := fsm.history.size()
		var it := fsm.read(f)
		var o := f.opponent
		obs.append({"read": fsm.reads - 1, "state": fsm.current_state, "reason": fsm.reason,
				"decided": fsm.history.size() > before, "dist": absf(o.position.x - f.position.x),
				"p1": "%s %d" % [o.state, o.health], "p2": "%s %d" % [f.state, f.health],
				"tick": Engine.get_physics_frames()})
		return it


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("A10 pause x FSM audit: Godot %s, %d physics ticks/s, %s; headless, nothing is drawn" % [
		Engine.get_version_info().string, ProjectSettings.get_setting("physics/common/physics_ticks_per_second"),
		"--fixed-fps %d" % Engine.max_fps if Engine.max_fps > 0 else "frame clock as run"])
	print("    HARNESS: P1 = ScriptedController, this fixture repeated: %s" % [FIXTURE])
	print("    HARNESS: P2 = Spy around CpuFsm.new(%d); pause = Esc held 3 ticks, %d ticks paused" % [SEED, PAUSE_TICKS])

	var ref := await play_round("reference: no pause", Callable())
	var ref_obs: Array = ref["obs"]
	print("    reference: %d reads, %d decisions, ended in phase %s" % [
		ref_obs.size(), ref_obs.filter(func(r): return r["decided"]).size(), ref["phase"]])

	var S := CpuFsm.State
	var cases := [
		["IDLE (round start)", func(s: Spy) -> bool: return s.fsm.reads >= 3 and s.fsm.current_state == S.IDLE],
		["APPROACH", func(s: Spy) -> bool: return s.fsm.reads > 10 and s.fsm.current_state == S.APPROACH],
		["RETREAT", func(s: Spy) -> bool: return s.fsm.current_state == S.RETREAT],
		["BLOCK, mid-hold", func(s: Spy) -> bool: return s.fsm.current_state == S.BLOCK and _reads_since_decision(s) >= 8],
		["KICK", func(s: Spy) -> bool: return s.fsm.current_state == S.KICK],
		["right after a decision", func(s: Spy) -> bool: return s.fsm.reads > 100 and _reads_since_decision(s) == 1],
		["one read before a decision", func(s: Spy) -> bool:
			return s.fsm.reads > 150 and s.fsm.current_state != S.BLOCK and _reads_since_decision(s) == 9],
		["during hitstop", func(_s: Spy) -> bool: return main.hitstop > 0],
	]
	for c in cases:
		await audit_case(c[0], c[1], ref_obs)
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


## Reads since the last decision (1 on the read after the decision read).
static func _reads_since_decision(s: Spy) -> int:
	if s.fsm.history.is_empty():
		return s.fsm.reads
	return s.fsm.reads - 1 - int(s.fsm.history[-1]["read"])


func audit_case(title: String, moment: Callable, ref_obs: Array) -> void:
	print("\n== case: pause at %s ==" % title)
	var run := await play_round(title, moment)
	if run["pause"].is_empty():
		check(false, "P1", "the moment '%s' never came within %d reads" % [title, COMPARE_READS])
		return
	var p: Dictionary = run["pause"]
	print("    paused after read %d at %s (%s), hitstop %d; %d physics ticks paused" % [
		p["read"], CpuFsm.state_name(p["state"]), p["reason"], p["hitstop"], p["ticks"]])
	check(p["landed"], "P1", "the pause landed at '%s'" % title)
	check(p["ticks"] >= PAUSE_TICKS and p["paused_all"], "P2",
		"main.paused stayed true for %d physics ticks" % p["ticks"])
	check(p["reads_during"] == 0 and p["same_fsm"], "P2",
		"no FSM read while paused (%d), current_state / reason / decisions unchanged" % p["reads_during"])
	check(p["same_pos"], "P2", "neither fighter moved while paused")
	var obs: Array = run["obs"]
	var n := mini(obs.size(), ref_obs.size())
	var first_diff := -1
	for i in n:
		var a: Dictionary = obs[i].duplicate()
		var b: Dictionary = ref_obs[i].duplicate()
		a.erase("tick")
		b.erase("tick")
		if a != b:
			first_diff = i
			print("    first difference at read %d:\n      paused run %s\n      reference  %s" % [i, a, b])
			break
	check(first_diff < 0 and obs.size() == ref_obs.size(), "P3",
		"all %d reads equal the reference round's (%d reads)%s" % [obs.size(), ref_obs.size(),
		"" if first_diff < 0 else "; first difference at read %d" % first_diff])


## Plays one round from the title. If `moment` is valid, pauses once when it first holds.
func play_round(title: String, moment: Callable) -> Dictionary:
	var script_p1 := []
	for i in 12:
		script_p1.append_array(FIXTURE)
	main = load("res://game/main.tscn").instantiate()
	var spy := Spy.new(SEED)
	main.round_started.connect(func(_n):
		main.p2.controller = spy
		main.p1.controller = ScriptedController.new(script_p1.duplicate(true)))
	root.add_child(main)
	await process_frame
	await tap(KEY_ENTER)
	await wait_until(func(): return main.phase == "fight", 240)
	var pause := {}
	while main.phase == "fight" and spy.fsm.reads < COMPARE_READS:
		if moment.is_valid() and pause.is_empty() and moment.call(spy):
			pause = await pause_now(spy, title)
			continue
		await process_frame
	await wait_until(func(): return spy.fsm.reads >= COMPARE_READS or main.phase != "fight", 60)
	var out := {"obs": spy.obs.slice(0, COMPARE_READS), "pause": pause, "phase": main.phase}
	main.queue_free()
	await process_frame
	await process_frame
	return out


func pause_now(spy: Spy, title: String) -> Dictionary:
	send_key(KEY_ESCAPE, true)
	await wait_until(func(): return main.paused, 30)
	send_key(KEY_ESCAPE, false)
	var r := {"read": spy.fsm.reads - 1, "state": spy.fsm.current_state, "reason": spy.fsm.reason,
			"hitstop": main.hitstop, "reads_at": spy.fsm.reads, "decisions": spy.fsm.history.size()}
	r["landed"] = main.paused and _landed(title, spy)
	var p1x: float = main.p1.position.x
	var p2x: float = main.p2.position.x
	var t0 := Engine.get_physics_frames()
	var paused_all := true
	while Engine.get_physics_frames() - t0 < PAUSE_TICKS:
		paused_all = paused_all and main.paused
		await process_frame
	r["ticks"] = Engine.get_physics_frames() - t0
	r["paused_all"] = paused_all and main.paused
	r["reads_during"] = spy.fsm.reads - r["reads_at"]
	r["same_fsm"] = spy.fsm.current_state == r["state"] and spy.fsm.reason == r["reason"] \
			and spy.fsm.history.size() == r["decisions"]
	r["same_pos"] = main.p1.position.x == p1x and main.p2.position.x == p2x
	await tap(KEY_ESCAPE)
	await wait_until(func(): return not main.paused, 30)
	return r


## Whether the frozen moment is still the intended one (at 30 fps two ticks pass per frame, so
## the pause may land a read after the moment was seen).
func _landed(title: String, spy: Spy) -> bool:
	var S := CpuFsm.State
	match title:
		"IDLE (round start)": return spy.fsm.current_state == S.IDLE
		"APPROACH": return spy.fsm.current_state == S.APPROACH
		"RETREAT": return spy.fsm.current_state == S.RETREAT
		"BLOCK, mid-hold": return spy.fsm.current_state == S.BLOCK
		"KICK": return spy.fsm.current_state == S.KICK
		"right after a decision": return _reads_since_decision(spy) in [1, 2]
		"one read before a decision": return _reads_since_decision(spy) in [9, 10] or spy.fsm.history[-1]["read"] == spy.fsm.reads - 1
		"during hitstop": return main.hitstop > 0
	return false


func send_key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func tap(code: Key) -> void:
	send_key(code, true)
	await wait_ticks(3)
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
