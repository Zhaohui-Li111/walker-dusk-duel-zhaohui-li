extends SceneTree
## A9 step 2a: behaviour pins of the game's CPU opponent, written before the FSM exists
## (CHANGE-BRIEF.md, Revision 4: plan approved; option B, answer 8). They record what P2 does in
## the real game today. When main.gd hands P2 to the FSM, pins 1-2 are expected to change and are
## re-pinned in a separate commit; pin 3 (same input, same fight) must hold for any CPU.
## Run from the repo root:
##   scripts/run-test.sh test_pins_a9.gd 60
## Like test_pins_a7.gd, main's _physics_process stays on and P1 is driven by key events through
## Input.parse_input_event (PlayerController reads Input.is_action_*). Unlike it, P2 keeps the
## controller main.gd gives it each round (round 1: seed 7270 + 1). No fight state is written.
##
## Pins:
##   1  the controller main.gd gives P2 when a round starts (class name)
##   2  one scripted round segment, SEGMENT_TICKS long from the first fight tick: P2's state
##      changes (tick from fight start and state, as an MD5 of the list), counts of P2 kicks,
##      blocks and walks entered, every attack result by fighter, both healths and P2's x at the end
##   3  the same script in a fresh main gives the identical P2 state sequence (determinism)
## Values were pinned as measured by this test's first run (2026-12-12); see TEST-REPORT.md.
##
## Re-pinned 2026-12-12 (A9 step 2b re-pin): main.gd now gives P2 a CpuFsm (commit 48620c9).
## Pins 1-2 below are the FSM's, measured by the run logged at 48620c9 (17 of 21 failed against
## the old values, pin 3 held). The old CpuController values (2a, commit 41ca84d) were:
##   controller CpuController; MD5 526c053a447407de3edf096e6d6d276e; phase ko; P2 kicks 9,
##   blocks 2, walks 5; P1 0 HP, P2 100 HP; P2 x 189.0; P1 kick whiff 2, P1 kick interrupted 1,
##   P2 kick hit 8, P2 kick blocked 1. (The old CPU knocked P1 out before the segment ended.)

const HOLD_TICKS := 3
const WALL_LIMIT_MS := 100000
const SEGMENT_TICKS := 900

const PIN_CONTROLLER := "CpuFsm"
## Re-pinned 2026-12-12 for Revision 8 (two lines, 30 / 90 px): measured by the run against the
## Revision 8 FSM (7 of 19 failed, pin 3 held; logs/godot_test_pins_a9_60fps_r8_before_repin.log).
## That run also showed a gap in this check: it compared only the counts the run produced, so
## "P1 kick blocked" (3) and "P1 punch whiff" (1), pinned but absent, did not fail. Pin 2 now
## checks every key, pinned or measured.
## The Revision 7 FSM's values (50 / 70 px, re-pin 734c26d) were: MD5
##   d1c7c36b48c0c55e543e35f279097cc9; phase ko; P2 kicks 11, blocks 6, walks 16; P1 0 HP,
##   P2 84 HP; P2 x 177.88; P1 kick whiff 2, P1 kick blocked 3, P1 punch hit 2, P1 punch whiff 1;
##   P2 kick hit 8, P2 kick blocked 2, P2 kick whiff 1.
## The single-line FSM's values (re-pin 764ee62) were: MD5 f4bed821d6c6c0a4109e8292e867956b; phase
##   fight; P2 kicks 10, blocks 6, walks 18; P1 2 HP, P2 78 HP; P2 x 188.52; P1 kick whiff 1,
##   P1 kick blocked 3, P1 kick hit 1, P1 punch hit 1, P1 punch blocked 1; P2 kick hit 7,
##   P2 kick blocked 2, P2 kick whiff 1.
## Re-pinned 2026-12-17 for A10 run 3 (CHANGE-BRIEF.md, A12): main.gd now gives P2
## CpuFsm.new(seed, "normal"), Zhaohui's normal level (block 0.45, kick 0.55, cooldown 12,
## decision 10). Measured by the run at 53b6399 (21 checks, 11 failed, all pin 2; pins 1 and 3
## held; logs/godot_test_pins_a9_before_repin_a10_60fps.log).
## The Revision 8 FSM's values (A9 profile, re-pinned 2026-12-12) were: MD5
##   df7ecd098ce887e943e36371dd394c5d; phase ko; P2 kicks 11, blocks 2, walks 14; P1 0 HP,
##   P2 84 HP; P2 x 150.64; P1 kick whiff 2, P1 kick interrupted 1, P1 punch hit 2;
##   P2 kick hit 8, P2 kick blocked 1, P2 kick whiff 2.
const PIN_SEQ_MD5 := "8a1816a6d8effc8c170696e81c7493e8"
const PIN_COUNTS := {
	"phase at end": "ko",
	"P2 kicks entered": 15,
	"P2 blocks entered": 3,
	"P2 walks entered": 17,
	"P1 health": 0,
	"P2 health": 92,
	"P2 x": 179.83,
	"P1 kick whiff": 2,
	"P1 kick blocked": 1,
	"P1 kick interrupted": 1,
	"P1 punch hit": 1,
	"P1 punch whiff": 1,
	"P2 kick hit": 8,
	"P2 kick blocked": 2,
	"P2 kick whiff": 5,
}

var checks := 0
var failures := 0
var main: Node
var ticklog: TickLog
var started_ms := 0
var finished := false


class TickLog extends Node:
	var main: Node
	var recording := false
	var last_tick := -1
	var fight_tick0 := -1
	var p2_changes := []          # [ticks since fight start, state]
	var p2_last := ""

	func _ready() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		last_tick = Engine.get_physics_frames()
		if not (recording and is_instance_valid(main)):
			return
		if fight_tick0 < 0 and main.phase == "fight":
			fight_tick0 = last_tick
			p2_last = ""
		if fight_tick0 < 0:
			return
		var s: String = main.p2.state
		if s != p2_last:
			p2_changes.append([last_tick - fight_tick0, s])
			p2_last = s

	func reset(m: Node) -> void:
		main = m
		fight_tick0 = -1
		p2_changes.clear()
		p2_last = ""

	func since_fight() -> int:
		return -1 if fight_tick0 < 0 else Engine.get_physics_frames() - fight_tick0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	started_ms = Time.get_ticks_msec()
	ticklog = TickLog.new()
	root.add_child(ticklog)
	print("A9 pins: Godot %s, %d physics ticks/s; headless, nothing is drawn" % [
		Engine.get_version_info().string, ProjectSettings.get_setting("physics/common/physics_ticks_per_second")])
	var a := await scripted_run("run A")
	var b := await scripted_run("run B (fresh main, same script)")
	if a.is_empty() or b.is_empty():
		check(false, "harness", "both scripted runs reached the fight")
		finish()
		return

	print("\n== pin 1: the controller main.gd gives P2 ==")
	check(a["controller"] == PIN_CONTROLLER, "1",
			"P2's controller after the round starts is %s (got %s)" % [PIN_CONTROLLER, a["controller"]])

	print("\n== pin 2: one scripted round segment, %d ticks ==" % SEGMENT_TICKS)
	print("    P2 state changes (ticks since fight start, state): %s" % [a["changes"]])
	print("    measured: md5 %s counts %s" % [a["md5"], a["counts"]])
	check(a["md5"] == PIN_SEQ_MD5, "2",
			"P2's state-change sequence MD5 is %s (got %s)" % [PIN_SEQ_MD5, a["md5"]])
	var keys: Array = PIN_COUNTS.keys()
	for k in a["counts"].keys():
		if not keys.has(k):
			keys.append(k)
	keys.sort()
	for k in keys:
		check(PIN_COUNTS.has(k) and a["counts"].has(k) and same(PIN_COUNTS[k], a["counts"][k]), "2",
				"%s = %s (got %s)" % [k, PIN_COUNTS.get(k, "not pinned"), a["counts"].get(k, "absent")])

	print("\n== pin 3: determinism ==")
	check(a["changes"] == b["changes"], "3",
			"a fresh main with the same input gives the identical P2 state sequence (%d changes vs %d)" % [
			a["changes"].size(), b["changes"].size()])
	check(a["counts"] == b["counts"], "3", "and identical counts, healths and P2 position")
	finish()


## Title -> Enter -> intro -> fight, then P1's fixed script, recording SEGMENT_TICKS of fight.
func scripted_run(title: String) -> Dictionary:
	print("\n== %s ==" % title)
	main = load("res://game/main.tscn").instantiate()
	var results := []
	ticklog.reset(main)
	ticklog.recording = true
	root.add_child(main)
	for f in [main.p1, main.p2]:
		f.attack_resolved.connect(func(_f, kind, result, _p):
			if ticklog.fight_tick0 >= 0 and ticklog.since_fight() <= SEGMENT_TICKS:
				results.append("%s %s %s" % [f.name, kind, result]))
	await process_frame
	check(main.is_physics_processing() and main.p1.controller is PlayerController, "harness",
			"main's _physics_process is on and P1 is driven by its PlayerController")
	await tap(KEY_ENTER, "Enter (title)")
	if not await wait_until(func(): return main.phase == "fight", 240):
		print("    FAIL harness: the intro did not reach the fight (phase %s)" % main.phase)
		main.queue_free()
		return {}
	var controller_name := _class_name(main.p2.controller)
	print("    P2's controller: %s; P1 x %.0f, P2 x %.0f" % [controller_name, main.p1.position.x, main.p2.position.x])

	# P1's script, in ticks since the fight started. Each step waits until its tick, then acts.
	var script := [
		[40, "hold", KEY_L, 40, "L (block)"],
		[90, "tap", KEY_K, 0, "K (kick)"],
		[140, "tap", KEY_J, 0, "J (punch)"],
		[180, "hold", KEY_D, 30, "D (walk right)"],
		[230, "tap", KEY_K, 0, "K (kick)"],
		[290, "hold", KEY_S, 20, "S (crouch)"],
		[330, "hold", KEY_L, 60, "L (block)"],
		[410, "tap", KEY_J, 0, "J (punch)"],
		[440, "tap", KEY_K, 0, "K (kick)"],
		[500, "hold", KEY_A, 40, "A (walk left)"],
		[560, "tap", KEY_W, 0, "W (jump)"],
		[640, "tap", KEY_K, 0, "K (kick)"],
		[700, "hold", KEY_L, 50, "L (block)"],
		[780, "tap", KEY_J, 0, "J (punch)"],
		[820, "tap", KEY_K, 0, "K (kick)"],
	]
	for step in script:
		await wait_until(func(): return ticklog.since_fight() >= step[0] or main.phase != "fight", SEGMENT_TICKS + 60)
		if main.phase != "fight":
			break
		if step[1] == "tap":
			await tap(step[2], step[4])
		else:
			await hold(step[2], step[3], step[4])
	await wait_until(func(): return ticklog.since_fight() >= SEGMENT_TICKS or main.phase != "fight", SEGMENT_TICKS + 60)

	var changes: Array = ticklog.p2_changes.filter(func(c): return c[0] <= SEGMENT_TICKS)
	var counts := {
		"phase at end": main.phase,
		"P2 kicks entered": changes.filter(func(c): return c[1] == "kick").size(),
		"P2 blocks entered": changes.filter(func(c): return c[1] == "block").size(),
		"P2 walks entered": changes.filter(func(c): return c[1] == "walk").size(),
		"P1 health": main.p1.health,
		"P2 health": main.p2.health,
		"P2 x": snappedf(main.p2.position.x, 0.01),
	}
	for r in results:
		counts[r] = counts.get(r, 0) + 1
	var md5 := "|".join(changes.map(func(c): return "%d:%s" % [c[0], c[1]])).md5_text()
	ticklog.recording = false
	main.queue_free()
	await process_frame
	return {"controller": controller_name, "changes": changes, "counts": counts, "md5": md5}


func _class_name(o: Variant) -> String:
	if o == null:
		return "null"
	var s: Script = o.get_script()
	return s.get_global_name() if s else o.get_class()


func send_key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func tap(code: Key, label: String) -> void:
	send_key(code, true)
	print("    INPUT: %s pressed at fight tick %d" % [label, ticklog.since_fight()])
	await wait_ticks(HOLD_TICKS)
	send_key(code, false)
	await process_frame


func hold(code: Key, n: int, label: String) -> void:
	send_key(code, true)
	print("    INPUT: %s held from fight tick %d for %d ticks" % [label, ticklog.since_fight(), n])
	await wait_ticks(n)
	send_key(code, false)
	await process_frame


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


func check(cond: bool, pin: String, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
	print("%s [pin %s] %s" % ["PASS" if cond else "FAIL", pin, msg])


func finish() -> void:
	if finished:
		return
	finished = true
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


## Pinned and measured values agree. Floats (P2 x, snapped to 0.01) within 0.005: snappedf's
## result and the written literal can differ in the last bit (150.64, Revision 8 re-pin).
func same(pinned: Variant, got: Variant) -> bool:
	if pinned is float or got is float:
		return (pinned is float or pinned is int) and (got is float or got is int) \
				and absf(float(pinned) - float(got)) < 0.005
	return pinned == got
