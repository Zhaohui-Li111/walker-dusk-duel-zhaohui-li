extends SceneTree
## A9 step 2d: per-frame CPU cost of the CPU FSM at the most agents the design allows (2: P1 handed
## to a second FSM here only; CHANGE-BRIEF.md, Revision 4), against the budget of 0.5 ms per agent
## per frame (answer 9). Method from the A9 handout ("Price it", the A6 cost-script method):
## an empty-scene baseline, WARMUP warm-up frames, then MEASURE timed frames, at --fixed-fps 60,
## the debug view off; run three times, each in a fresh process:
##   scripts/run-test.sh cost_ai.gd 60 300      (three times; each log copied aside)
##
## Cases, each in a fresh scene:
##   E   empty     an empty Node2D: the engine loop and this script's own sampler
##   N   no AI     main.tscn in the fight, both controllers null: the game with nobody deciding
##   F1  one FSM   N + P2 on a CpuFsm (the game as shipped, P1 idle instead of a player)
##   F2  two FSMs  N + P1 and P2 each on a CpuFsm (the most agents)
##   T2  timed     F2 with each FSM's read() wrapped in a timer: the FSM's own time per call
## F1 - N and F2 - N are the AI's cost per frame (frame-time difference, so it includes the
## fighters doing what the FSM asks: walking, kicking, blocking); T2 is the decision code alone.
## Writes, each printed:
##   SETUP  main.start_fight_now() (the game's own function, used by earlier tests): skips title
##          and intro so every measured frame is a fight frame
##   SETUP  controllers set as listed per case; P1's FSM uses seed 9270, P2's 7271
## Measure per rendered frame, in microseconds (as cost_effects.gd, A6): wall = Time.get_ticks_usec()
## between two frames; harness = this script's own per-frame code; engine = wall - harness.
## Frames are not throttled to real time under --fixed-fps, so wall time is CPU work. A headless
## run uses the dummy renderer: CPU only.

const WARMUP := 60
const MEASURE := 300
const METRICS := ["wall", "harness", "engine"]
const CASES := {"E": "empty scene", "N": "fight, no AI (both controllers null)",
		"F1": "fight, P2 on a CpuFsm", "F2": "fight, P1 and P2 on CpuFsms (2 agents)",
		"T2": "F2 with read() timed"}
const BUDGET_US_PER_AGENT := 500.0
const WALL_LIMIT_MS := 280000

var checks := 0
var failures := 0
var finished_run := false
var sampler: Sampler
var scene: Node
var results := {}                 # case -> metric -> PackedFloat64Array
var read_us := PackedFloat64Array()


class Sampler extends Node:
	var recording := false
	var samples := {}
	var deltas := PackedFloat64Array()
	var harness_us := 0
	var last_usec := 0
	var started_ms := 0
	var on_watchdog: Callable

	func _ready() -> void:
		process_priority = 1000
		started_ms = Time.get_ticks_msec()

	func begin() -> void:
		samples = {}
		for m in METRICS:
			samples[m] = PackedFloat64Array()
		deltas = PackedFloat64Array()
		recording = true

	func _process(delta: float) -> void:
		if Time.get_ticks_msec() - started_ms > WALL_LIMIT_MS:
			on_watchdog.call()
		var now := Time.get_ticks_usec()
		if recording:
			var wall := float(now - last_usec)
			samples["wall"].append(wall)
			samples["harness"].append(float(harness_us))
			samples["engine"].append(wall - harness_us)
			deltas.append(delta)
		harness_us = 0
		last_usec = now


## Times one CpuFsm's read(). The game calls read(); this forwards it unchanged.
class TimedFsm extends RefCounted:
	var fsm: CpuFsm
	var out: PackedFloat64Array
	func _init(s: int, sink: PackedFloat64Array) -> void:
		fsm = CpuFsm.new(s)
		out = sink
	func read(f: Fighter) -> Intent:
		var t0 := Time.get_ticks_usec()
		var it := fsm.read(f)
		out.append(float(Time.get_ticks_usec() - t0))
		return it


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	sampler = Sampler.new()
	sampler.on_watchdog = _watchdog
	root.add_child(sampler)
	for i in 10:
		await process_frame
	print("cost_ai: Godot %s, %d physics ticks/s; headless dummy renderer, CPU time only" % [
		Engine.get_version_info().string, ProjectSettings.get_setting("physics/common/physics_ticks_per_second")])
	print("Each case: %d warm-up frames, then %d measured frames; cases E N F1 F2 T2" % [WARMUP, MEASURE])
	for c in CASES:
		await run_case(c)
	report()
	finish()


func run_case(c: String) -> void:
	print("-- %s: %s" % [c, CASES[c]])
	var t_sink := PackedFloat64Array()
	if c == "E":
		scene = Node2D.new()
		root.add_child(scene)
	else:
		scene = load("res://game/main.tscn").instantiate()
		root.add_child(scene)
		await process_frame
		scene.start_fight_now()
		match c:
			"N":
				scene.p1.controller = null
				scene.p2.controller = null
			"F1":
				scene.p1.controller = null
				scene.p2.controller = CpuFsm.new(7271)
			"F2":
				scene.p1.controller = CpuFsm.new(9270)
				scene.p2.controller = CpuFsm.new(7271)
			"T2":
				scene.p1.controller = TimedFsm.new(9270, t_sink)
				scene.p2.controller = TimedFsm.new(7271, t_sink)
		print("    SETUP: start_fight_now(); P1 %s, P2 %s; AiDebug visible %s" % [
			_ctl(scene.p1.controller), _ctl(scene.p2.controller), scene.get_node("AiDebug").visible])
	var not_fight := 0
	var physics_steps := PackedInt32Array()
	var f := 0
	while f < WARMUP + MEASURE + 1:
		if f == WARMUP:
			sampler.begin()
			if c == "T2":
				t_sink.clear()
		var pf := Engine.get_physics_frames()
		await process_frame
		if f >= WARMUP:
			var t0 := Time.get_ticks_usec()
			physics_steps.append(Engine.get_physics_frames() - pf)
			if c != "E" and scene.phase != "fight":
				not_fight += 1
			sampler.harness_us += Time.get_ticks_usec() - t0
		f += 1
	sampler.recording = false
	results[c] = sampler.samples.duplicate(true)
	var deltas := sampler.deltas
	check(deltas.size() >= MEASURE and Array(deltas).all(func(d): return absf(d - 1.0 / 60.0) < 1e-6),
			"harness", "%s: %d measured frames, each delta 1/60 s (--fixed-fps 60)" % [c, deltas.size()])
	check(Array(physics_steps).all(func(n): return n == 1), "harness",
			"%s: one physics tick per measured frame" % c)
	if c != "E":
		check(not_fight == 0, "harness", "%s: every measured frame is in the fight (%d not)" % [c, not_fight])
		check(not scene.get_node("AiDebug").visible, "harness", "%s: debug view off while timing" % c)
		print("    end of case: P1 %d HP, P2 %d HP" % [scene.p1.health, scene.p2.health])
	if c == "T2":
		read_us = t_sink.duplicate()
	scene.queue_free()
	await process_frame
	await process_frame


func report() -> void:
	print("\n== results, engine µs per frame (wall - harness) ==")
	var med := {}
	var mean := {}
	for c in CASES:
		var a: PackedFloat64Array = results[c]["engine"]
		med[c] = _median(a)
		mean[c] = _mean(a)
		print("    %-3s %-42s mean %8.1f  median %7.1f  n %d" % [c, CASES[c], mean[c], med[c], a.size()])
	var one: float = med["F1"] - med["N"]
	var two: float = med["F2"] - med["N"]
	print("    F1 - N (1 agent):  median %+.1f µs, mean %+.1f µs" % [one, mean["F1"] - mean["N"]])
	print("    F2 - N (2 agents): median %+.1f µs, mean %+.1f µs; per agent median %+.1f µs" % [
		two, mean["F2"] - mean["N"], two / 2.0])
	print("    read() alone (T2, %d calls): mean %.2f µs, median %.1f µs, max %.0f µs; per agent per frame = one read" % [
		read_us.size(), _mean(read_us), _median(read_us), _max(read_us)])
	check(med["E"] < med["N"], "control", "the empty scene costs less than the game (%.1f < %.1f µs): the script is not measuring itself" % [
		med["E"], med["N"]])
	check(two / 2.0 <= BUDGET_US_PER_AGENT, "budget", "per agent at 2 agents, frame-time difference: %.1f µs <= %.0f µs" % [
		two / 2.0, BUDGET_US_PER_AGENT])
	check(read_us.size() > 0 and _max(read_us) <= BUDGET_US_PER_AGENT, "budget",
			"the slowest single read() of %d: %.0f µs <= %.0f µs" % [read_us.size(), _max(read_us), BUDGET_US_PER_AGENT])


func _ctl(o: Variant) -> String:
	if o == null:
		return "null"
	var s: Script = o.get_script()
	return s.get_global_name() if s and s.get_global_name() != "" else "TimedFsm(CpuFsm)"


func _median(a: PackedFloat64Array) -> float:
	if a.is_empty():
		return 0.0
	var s := a.duplicate()
	s.sort()
	return s[s.size() / 2]


func _mean(a: PackedFloat64Array) -> float:
	if a.is_empty():
		return 0.0
	var t := 0.0
	for v in a:
		t += v
	return t / a.size()


func _max(a: PackedFloat64Array) -> float:
	var m := 0.0
	for v in a:
		m = maxf(m, v)
	return m


func check(cond: bool, rule: String, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
	print("%s [%s] %s" % ["PASS" if cond else "FAIL", rule, msg])


func _watchdog() -> void:
	check(false, "harness", "watchdog: the run took longer than %d ms" % WALL_LIMIT_MS)
	finish()


func finish() -> void:
	if finished_run:
		return
	finished_run = true
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)
