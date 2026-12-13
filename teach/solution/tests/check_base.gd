extends SceneTree
## Shared harness for the three exercise checks (ex1_state_structure.gd, ex2_transitions.gd,
## ex3_actions.gd). You do not need to change this file.
##
## A check loads a scenario scene and lets it run in the real game loop: the arena steps both
## fighters on the physics tick, and the fighter calls its controller's read() once per tick.
## P1 is driven only by key events (Input.parse_input_event), from a script or from the check's own
## seeded random generator, so every run is the same. The check never calls your FSM's functions.
##
## One write, printed as HARNESS: P2's CpuFsm is wrapped in a Spy. The game still calls read()
## every tick; the Spy notes what P2 could see at that moment (distance, P1's state, P2's health,
## the FSM's cooldown), forwards the call to your FSM unchanged, and notes what came back.
## A TickLog notes P2 at the end of every tick, after the arena has stepped.
##
## Output: one PASS or FAIL line per assertion; under a FAIL, a HINT line says where to look.
## The last line is "N checks, M failed"; the exit code is 1 if anything failed.

const HOLD_TICKS := 3
const WALL_LIMIT_MS := 100000

var checks := 0
var failures := 0
var started_ms := 0
var finished := false
var arena: Node
var spy: Spy
var ticklog: TickLog
var driver := RandomNumberGenerator.new()


class Spy extends RefCounted:
	var fsm                     # your CpuFsm
	var obs := []               # one entry per read()
	func _init(wrapped) -> void:
		fsm = wrapped
	func read(f: Fighter) -> Intent:
		var o := f.opponent
		var before: int = fsm.history.size()
		var rec := {"tick": Engine.get_physics_frames(), "read": obs.size(),
				"dist": absf(o.position.x - f.position.x), "o_state": o.state,
				"o_attacking": o.is_attacking(), "o_vx": o.velocity.x, "o_x": o.position.x,
				"x": f.position.x, "hp": f.health, "f_state": f.state, "cd_before": fsm.cooldown,
				"state_before": fsm.state}
		var it: Intent = fsm.read(f)
		rec["decided"] = fsm.history.size() > before
		rec["state"] = fsm.state
		rec["reason"] = fsm.reason
		rec["errors"] = fsm.errors
		rec["move"] = it.move
		rec["block"] = it.block
		rec["attack"] = it.attack
		obs.append(rec)
		return it


class TickLog extends Node:
	var arena: Node
	var ticks := {}
	func _ready() -> void:
		process_physics_priority = 1000
	func _physics_process(_d: float) -> void:
		if is_instance_valid(arena):
			ticks[Engine.get_physics_frames()] = {"state": arena.p2.state, "vx": arena.p2.velocity.x,
					"x": arena.p2.position.x, "hitstop": arena.hitstop}


func _initialize() -> void:
	started_ms = Time.get_ticks_msec()
	ticklog = TickLog.new()
	root.add_child(ticklog)
	_run.call_deferred()


## Each check overrides this.
func _run() -> void:
	finish()


## Loads a scenario and wraps P2's FSM before the first tick.
func start(scene_path: String, title: String) -> bool:
	print("\n== %s (%s) ==" % [title, scene_path])
	arena = load(scene_path).instantiate()
	root.add_child(arena)
	var c = arena.p2.controller
	if c == null or not ("history" in c and "reads" in c):
		check(false, "harness", "P2 is driven by a CpuFsm", "the scenario should give P2 a CpuFsm (arena.gd)")
		return false
	spy = Spy.new(c)
	arena.p2.controller = spy
	ticklog.arena = arena
	ticklog.ticks.clear()
	print("    HARNESS: P2's CpuFsm wrapped in a Spy (the game still calls read() once per tick)")
	return true


## Ends the current scenario and returns the Spy's records, each with P2's end-of-tick state.
func stop() -> Array:
	for k in [KEY_A, KEY_D, KEY_W, KEY_S, KEY_J, KEY_K, KEY_L]:
		send_key(k, false)
	var out := []
	for r in spy.obs:
		var c: Dictionary = r.duplicate()
		c["t"] = ticklog.ticks.get(r["tick"], {})
		out.append(c)
	ticklog.arena = null
	arena.queue_free()
	await process_frame
	await process_frame
	return out


## One P1 action from the check's own seeded generator, about 12 ticks long.
func p1_random_action() -> void:
	var toward := KEY_D if arena.p2.position.x > arena.p1.position.x else KEY_A
	var away := KEY_A if toward == KEY_D else KEY_D
	var roll := driver.randf()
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


## Runs P1's random actions for n ticks or until the round ends.
func drive_randomly(n: int, seed_value: int) -> void:
	driver.seed = seed_value
	var limit := Engine.get_physics_frames() + n
	while Engine.get_physics_frames() < limit and arena.phase == "fight" and not timed_out():
		await p1_random_action()


## Runs one scenario for n ticks and returns the Spy's records (see stop()).
## mode: "still" (P1 does nothing), "random" (P1's seeded random actions), "block" (P1 holds block),
## "press" (P1 holds walk toward P2: it walks in and stays in contact).
func scenario(scene_path: String, title: String, mode: String, seed_value: int, n: int) -> Array:
	if not await start(scene_path, "%s, P1 %s, seed %d" % [title, mode, seed_value]):
		return []
	if mode == "random":
		await drive_randomly(n, seed_value)
	elif mode == "block":
		await hold(KEY_L, n)
	elif mode == "press":
		await hold(KEY_D if arena.p2.position.x > arena.p1.position.x else KEY_A, n)
	else:
		await wait_ticks(n)
	var obs := await stop()
	print("    %d reads, %d decisions" % [obs.size(), decisions(obs).size()])
	return obs


func decisions(obs: Array) -> Array:
	return obs.filter(func(r): return r["decided"])


func state_name(s: int) -> String:
	return CpuFsm.state_name(s)


func timed_out() -> bool:
	return Time.get_ticks_msec() - started_ms > WALL_LIMIT_MS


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
		if Engine.get_physics_frames() > limit or timed_out():
			return false
		await process_frame
	return true


func wait_ticks(n: int) -> void:
	var limit := Engine.get_physics_frames() + n
	while Engine.get_physics_frames() < limit and not timed_out():
		await process_frame


## One assertion: PASS or FAIL, and under a FAIL the hint for the learner.
func check(cond: bool, label: String, msg: String, hint := "") -> void:
	checks += 1
	if not cond:
		failures += 1
	print("%s [%s] %s" % ["PASS" if cond else "FAIL", label, msg])
	if not cond and hint != "":
		print("      HINT: %s" % hint)


func finish() -> void:
	if finished:
		return
	finished = true
	print("\n%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)
