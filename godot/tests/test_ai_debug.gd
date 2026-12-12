extends SceneTree
## A9 step 2c: the FSM debug view (res://game/ai_debug.gd), toggled by the debug_ai action (F2).
## Run from the repo root:
##   scripts/run-test.sh test_ai_debug.gd 60
## main's _physics_process stays on; every key (F2 included) is a key event through
## Input.parse_input_event. P2 is the game's own CpuFsm (round 1, seed 7270 + 1). Headless draws
## nothing, so the test reads what the view would show (AiDebug.lines, worked out on the physics
## tick after main) and compares it with P2's FSM on that same tick. Whether the drawing reads well
## on screen is a HUMAN CHECK.
## Writes, each printed: SETUP P2's health = 20 in run C (to see the LOW HP mark).
##
## Checks:
##   D1  the view starts hidden and shows nothing
##   D2  F2 shows it; on every tick after, P2's first line is the FSM's state and the rule that
##       chose it, and the second its ticks to the next decision and kick cooldown
##   D3  only fighters driven by a CpuFsm get lines (P1, the player, gets none)
##   D4  LOW HP appears exactly when P2's health is below 25
##   D5  F2 again hides it and it shows nothing
##   D6  read-only: the same seed and input with the view on and off give identical decisions

const HOLD_TICKS := 3
const WALL_LIMIT_MS := 100000
const RUN_TICKS := 600

var checks := 0
var failures := 0
var started_ms := 0
var finished := false
var main: Node
var view: Node2D
var watch: Watch


## After main (0) and AiDebug (1000): compares what the view shows with the FSM, every tick.
class Watch extends Node:
	var view: Node2D
	var main: Node
	var on := false
	var ticks := 0
	var mismatches := []
	var p1_lines := 0
	var low_seen := 0
	var low_wrong := 0
	func _ready() -> void:
		process_physics_priority = 1001
	func _physics_process(_d: float) -> void:
		if not (on and is_instance_valid(view) and is_instance_valid(main)) or main.phase != "fight":
			return
		ticks += 1
		var fsm: CpuFsm = main.p2.controller
		var l: Array = view.lines.get("P2", [])
		var want0 := "%s  %s" % [CpuFsm.state_name(fsm.state), fsm.reason]
		var want1 := "next %d  cd %d" % [maxi(fsm.ticks_to_decision, 0), fsm.cooldown]
		if l.size() != 2 or l[0] != want0 or not l[1].begins_with(want1):
			if mismatches.size() < 5:
				mismatches.append("tick %d: shows %s, FSM %s / %s" % [ticks, l, want0, want1])
			else:
				mismatches.append("")
		if view.lines.has("P1"):
			p1_lines += 1
		var low: bool = main.p2.health < 25
		var shown: bool = l.size() == 2 and l[1].ends_with("LOW HP")
		if low:
			low_seen += 1
		if low != shown:
			low_wrong += 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	started_ms = Time.get_ticks_msec()
	watch = Watch.new()
	root.add_child(watch)
	print("A9 debug view: Godot %s; headless, nothing is drawn" % Engine.get_version_info().string)

	# A: view off for the whole run (D6 reference).
	await start_fight("A: view off")
	check(not view.visible and view.lines.is_empty(), "D1", "the view starts hidden and shows nothing")
	await tap(KEY_F12, "F12 (bound to nothing: keeps run A's timing equal to run B's F2)")
	await wait_ticks(1)
	await p1_script()
	var hist_off: Array = (main.p2.controller as CpuFsm).history.duplicate(true)
	await end_fight()

	# B: same seed and input, view on from the first fight tick.
	await start_fight("B: view on (F2)")
	await tap(KEY_F2, "F2")
	await wait_ticks(1)
	check(view.visible, "D2", "F2 shows the view")
	watch.view = view
	watch.main = main
	watch.on = true
	await p1_script()
	watch.on = false
	check(watch.ticks > 0 and watch.mismatches.is_empty(), "D2",
			"on all %d ticks P2's lines equal its FSM: state, rule, next decision, cooldown (%d wrong)" % [
			watch.ticks, watch.mismatches.size()])
	for m in watch.mismatches.filter(func(x): return x != ""):
		print("        ", m)
	check(watch.p1_lines == 0, "D3", "P1 (PlayerController) gets no lines (%d ticks with lines)" % watch.p1_lines)
	var hist_on: Array = (main.p2.controller as CpuFsm).history.duplicate(true)
	check(hist_off.size() > 0 and hist_on == hist_off, "D6",
			"the same seed and input give identical decisions with the view on and off (%d vs %d)" % [
			hist_on.size(), hist_off.size()])
	for i in mini(hist_on.size(), hist_off.size()):
		if hist_on[i] != hist_off[i]:
			print("        first difference at decision %d: on %s, off %s" % [i, hist_on[i], hist_off[i]])
			break
	await tap(KEY_F2, "F2 again")
	await wait_ticks(1)
	check(not view.visible and view.lines.is_empty(), "D5", "F2 again hides the view and it shows nothing")
	await end_fight()

	# C: low health mark.
	await start_fight("C: view on, P2 at 20 HP, then a punch takes it lower")
	await tap(KEY_F2, "F2")
	watch.ticks = 0
	watch.low_seen = 0
	watch.low_wrong = 0
	watch.mismatches.clear()
	watch.view = view
	watch.main = main
	watch.on = true
	await wait_ticks(30)
	main.p2.health = 30
	print("    SETUP: P2 health = 30")
	await wait_ticks(30)
	main.p2.health = 20
	print("    SETUP: P2 health = 20")
	await wait_ticks(60)
	watch.on = false
	check(watch.low_seen >= 50 and watch.low_seen < watch.ticks and watch.low_wrong == 0, "D4",
			"LOW HP shown exactly while P2 is below 25 HP (%d of %d ticks low, %d wrong)" % [
			watch.low_seen, watch.ticks, watch.low_wrong])
	await end_fight()
	finish()


func p1_script() -> void:
	var t0 := Engine.get_physics_frames()
	var steps := [[30, KEY_D, 30], [80, KEY_K, 0], [130, KEY_L, 40], [200, KEY_J, 0], [240, KEY_A, 30],
			[300, KEY_K, 0], [360, KEY_L, 60], [450, KEY_J, 0], [500, KEY_D, 40]]
	for s in steps:
		await wait_ticks(t0 + s[0] - Engine.get_physics_frames())
		if main.phase != "fight":
			break
		if s[2] == 0:
			await tap(s[1], "")
		else:
			await hold(s[1], s[2])
	await wait_ticks(t0 + RUN_TICKS - Engine.get_physics_frames())


func start_fight(title: String) -> void:
	print("\n== %s ==" % title)
	main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	view = main.get_node("AiDebug")
	await process_frame
	await tap(KEY_ENTER, "Enter (title)")
	var ok := await wait_until(func(): return main.phase == "fight", 240)
	check(ok and main.p2.controller is CpuFsm, "harness", "the fight started with P2 on its CpuFsm")


func end_fight() -> void:
	for k in [KEY_A, KEY_D, KEY_J, KEY_K, KEY_L]:
		send_key(k, false)
	main.queue_free()
	await process_frame
	await process_frame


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
		if Engine.get_physics_frames() > limit or Time.get_ticks_msec() - started_ms > WALL_LIMIT_MS:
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
