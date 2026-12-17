extends SceneTree
## A10 run 2 (CHANGE-BRIEF.md, review note A4): CpuFsm.current_state is a read-only view of the
## FSM's state. Run from the repo root:
##   scripts/run-test.sh test_fsm_current_state.gd 60
## The real game loop runs (main's _physics_process on). Writes, each printed:
##   HARNESS  when the round starts, P1's controller is a ScriptedController (printed fixture) and
##            P2's controller a Spy around CpuFsm.new(SEED); the game still calls read() once per
##            fight tick, the Spy records and forwards it unchanged.
##   SETUP    once, mid-round, the test assigns current_state = KICK (the one write under test).
## Checks:
##   S1  on every read of a real round, current_state equals the FSM's state, and every value is
##       one of the five states
##   S2  assigning current_state does not change the state, and the next decisions still follow
##   S3  the property has no other writer: in cpu_fsm.gd its setter assigns nothing

const SEED := 515
const READS := 600
const FIXTURE := [
	{"frames": 40},
	{"frames": 50, "move": 1.0},
	{"frames": 1, "attack": "kick"}, {"frames": 30},
	{"frames": 40, "block": true},
	{"frames": 30, "move": -1.0},
	{"frames": 1, "attack": "punch"}, {"frames": 25},
]

var checks := 0
var failures := 0
var main: Node


class Spy extends RefCounted:
	var fsm: CpuFsm
	var obs := []
	func _init(s: int) -> void:
		fsm = CpuFsm.new(s)
	func read(f: Fighter) -> Intent:
		var it := fsm.read(f)
		obs.append({"read": fsm.reads - 1, "state": fsm.state, "current": fsm.current_state,
				"decisions": fsm.history.size()})
		return it


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("A10 current_state: Godot %s; headless, nothing is drawn" % Engine.get_version_info().string)
	var script_p1 := []
	for i in 8:
		script_p1.append_array(FIXTURE)
	main = load("res://game/main.tscn").instantiate()
	var spy := Spy.new(SEED)
	main.round_started.connect(func(_n):
		main.p2.controller = spy
		main.p1.controller = ScriptedController.new(script_p1.duplicate(true)))
	root.add_child(main)
	await process_frame
	await tap(KEY_ENTER)
	print("    INPUT: Enter (title)")
	print("    HARNESS: P1 = ScriptedController, fixture x8: %s" % [FIXTURE])
	print("    HARNESS: P2 = Spy around CpuFsm.new(%d)" % SEED)
	await wait_until(func(): return main.phase == "fight", 240)

	# S2: one write mid-round
	await wait_until(func(): return spy.fsm.reads >= 205 or main.phase != "fight", 400)
	var before: int = spy.fsm.current_state
	var at := spy.fsm.reads
	var target := CpuFsm.State.KICK if before != CpuFsm.State.KICK else CpuFsm.State.RETREAT
	spy.fsm.current_state = target
	print("    SETUP: current_state = %s after read %d (state was %s)" % [
		CpuFsm.state_name(target), at, CpuFsm.state_name(before)])
	var after_write: int = spy.fsm.state
	check(after_write == before, "S2", "assigning current_state leaves the state at %s (got %s)" % [
		CpuFsm.state_name(before), CpuFsm.state_name(after_write)])
	var dec_at: int = spy.fsm.history.size()
	await wait_until(func(): return spy.fsm.reads >= READS or main.phase != "fight", READS + 120)
	check(spy.fsm.history.size() >= dec_at + 5, "S2", "decisions continue after the write (%d more)" % [
		spy.fsm.history.size() - dec_at])

	# S1
	var mismatch := spy.obs.filter(func(r): return r["current"] != r["state"])
	var illegal := spy.obs.filter(func(r): return not CpuFsm.State.values().has(r["current"]))
	var seen := {}
	for r in spy.obs:
		seen[CpuFsm.state_name(r["current"])] = true
	check(spy.obs.size() >= 300 and mismatch.is_empty(), "S1",
		"current_state equals the state on all %d reads (%d mismatches)" % [spy.obs.size(), mismatch.size()])
	check(illegal.is_empty(), "S1", "every value is one of the five states; seen: %s" % [seen.keys()])

	# S3
	var src := FileAccess.get_file_as_string("res://fighter/cpu_fsm.gd")
	var i0 := src.find("var current_state")
	var block := src.substr(i0, src.find("\nvar ", i0 + 1) - i0) if i0 >= 0 else ""
	var setter := block.substr(block.find("set("))
	check(i0 >= 0 and setter.find("state =") < 0 and setter.find("state=") < 0, "S3",
		"current_state's setter assigns nothing")
	main.queue_free()
	await process_frame
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func tap(code: Key) -> void:
	for pressed in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await wait_ticks(3)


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
