extends SceneTree
## A10 run 8a: the CPU FSM's cost at each difficulty level the game ships (brief Revisions 2-3,
## Run 3 notes). cost_ai.gd (A9, unchanged) times CpuFsm.new(seed), the A9 profile, which is not a
## choosable level; this file times CpuFsm.new(seed, level) for easy, normal and hard, by the same
## method: main.tscn in the fight (main.start_fight_now()), WARMUP warm-up frames, then MEASURE timed
## frames at --fixed-fps 60, the debug view off, headless (dummy renderer: CPU only). Run three
## times, each in a fresh process:
##   scripts/run-test.sh cost_ai_levels.gd 60 300      (three times; each log copied aside)
##
## Cases, each in a fresh scene:
##   N        both controllers null: the game with nobody deciding
##   L<level> P1 and P2 each on a CpuFsm of that level (2 agents, the most the design allows),
##            each read() wrapped in a timer
## Per case: engine µs per frame (wall - harness, as cost_ai.gd) and read() alone per call.
## L - N is the AI's cost per frame at 2 agents (it includes the fighters doing what it asks).
## Budget, as A9 (answer 9): 500 µs per agent per frame.
## Writes, each printed:
##   SETUP  main.start_fight_now(); controllers as listed; P1 seed 9270, P2 seed 7271

const WARMUP := 60
const MEASURE := 300
const LEVELS := ["easy", "normal", "hard"]
const BUDGET_US_PER_AGENT := 500.0
const WALL_LIMIT_MS := 280000

var checks := 0
var failures := 0
var finished_run := false
var sampler: Sampler
var scene: Node
var engine_us := {}               # case -> PackedFloat64Array
var read_us := {}                 # case -> PackedFloat64Array


class Sampler extends Node:
	var recording := false
	var engine := PackedFloat64Array()
	var deltas := PackedFloat64Array()
	var harness_us := 0
	var last_usec := 0
	var started_ms := 0
	var on_watchdog: Callable

	func _ready() -> void:
		process_priority = 1000
		started_ms = Time.get_ticks_msec()

	func begin() -> void:
		engine = PackedFloat64Array()
		deltas = PackedFloat64Array()
		recording = true

	func _process(delta: float) -> void:
		if Time.get_ticks_msec() - started_ms > WALL_LIMIT_MS:
			on_watchdog.call()
		var now := Time.get_ticks_usec()
		if recording:
			engine.append(float(now - last_usec) - harness_us)
			deltas.append(delta)
		harness_us = 0
		last_usec = now


## Times one CpuFsm's read(). The game calls read(); this forwards it unchanged.
class TimedFsm extends RefCounted:
	var fsm: CpuFsm
	var out: PackedFloat64Array
	var calls := 0
	func _init(s: int, level: String, sink: PackedFloat64Array) -> void:
		fsm = CpuFsm.new(s, level)
		out = sink
	func read(f: Fighter) -> Intent:
		var t0 := Time.get_ticks_usec()
		var it := fsm.read(f)
		out.append(float(Time.get_ticks_usec() - t0))
		calls += 1
		return it


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	sampler = Sampler.new()
	sampler.on_watchdog = _watchdog
	root.add_child(sampler)
	for i in 10:
		await process_frame
	print("cost_ai_levels: Godot %s, %d physics ticks/s; headless dummy renderer, CPU time only" % [
		Engine.get_version_info().string, ProjectSettings.get_setting("physics/common/physics_ticks_per_second")])
	print("Each case: %d warm-up frames, then %d measured frames" % [WARMUP, MEASURE])
	await run_case("N", "")
	for lv in LEVELS:
		await run_case("L" + lv, lv)
	report()
	finish()


func run_case(c: String, level: String) -> void:
	var sink := PackedFloat64Array()
	scene = load("res://game/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.start_fight_now()
	if level == "":
		scene.p1.controller = null
		scene.p2.controller = null
	else:
		scene.p1.controller = TimedFsm.new(9270, level, sink)
		scene.p2.controller = TimedFsm.new(7271, level, sink)
	print("-- %s  SETUP: start_fight_now(); P1 and P2 %s; AiDebug visible %s" % [
		c, "null" if level == "" else "CpuFsm(level %s), read() timed" % level,
		scene.get_node("AiDebug").visible])
	if level != "":
		check(scene.p1.controller.fsm.level == level and scene.p2.controller.fsm.level == level,
				"harness", "%s: both FSMs report level %s" % [c, level])
	var not_fight := 0
	var f := 0
	while f < WARMUP + MEASURE + 1:
		if f == WARMUP:
			sampler.begin()
			sink.clear()
			if level != "":
				scene.p1.controller.calls = 0
				scene.p2.controller.calls = 0
		await process_frame
		if f >= WARMUP:
			var t0 := Time.get_ticks_usec()
			if scene.phase != "fight":
				not_fight += 1
			sampler.harness_us += Time.get_ticks_usec() - t0
		f += 1
	sampler.recording = false
	if level != "":
		# One read() per agent per stepped tick; hitstop skips main.step() (as cost_ai.gd: 554 of
		# 600 there), so the count is at most one per measured frame, and equal for both agents.
		var n1: int = scene.p1.controller.calls
		var n2: int = scene.p2.controller.calls
		check(n1 == n2 and n1 > 0 and n1 <= MEASURE + 1, "harness",
				"%s: read() timed for both agents on every stepped tick (P1 %d, P2 %d of at most %d)" % [c, n1, n2, MEASURE + 1])
	engine_us[c] = sampler.engine.duplicate()
	read_us[c] = sink.duplicate()
	check(sampler.deltas.size() >= MEASURE and Array(sampler.deltas).all(func(d): return absf(d - 1.0 / 60.0) < 1e-6),
			"harness", "%s: %d measured frames, each delta 1/60 s" % [c, sampler.deltas.size()])
	check(not_fight == 0, "harness", "%s: every measured frame is in the fight (%d not)" % [c, not_fight])
	print("    end of case: P1 %d HP, P2 %d HP" % [scene.p1.health, scene.p2.health])
	scene.queue_free()
	await process_frame
	await process_frame


func report() -> void:
	print("\n== results, µs ==")
	var n_med := _median(engine_us["N"])
	print("    N   engine per frame median %.1f, mean %.1f" % [n_med, _mean(engine_us["N"])])
	for lv in LEVELS:
		var c: String = "L" + lv
		var med := _median(engine_us[c])
		var r: PackedFloat64Array = read_us[c]
		print("    %-8s engine median %.1f; L - N per agent median %+.1f; read() %d calls: mean %.2f, median %.1f, max %.0f" % [
			c, med, (med - n_med) / 2.0, r.size(), _mean(r), _median(r), _max(r)])
		check((med - n_med) / 2.0 <= BUDGET_US_PER_AGENT, "budget",
				"%s: per agent at 2 agents, frame-time difference %.1f µs <= %.0f µs" % [c, (med - n_med) / 2.0, BUDGET_US_PER_AGENT])
		check(_max(r) <= BUDGET_US_PER_AGENT, "budget",
				"%s: the slowest single read() %.0f µs <= %.0f µs" % [c, _max(r), BUDGET_US_PER_AGENT])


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
