extends SceneTree
## A9: predicted implementation failure 2, state chatter (CHANGE-BRIEF.md, "Predicted
## implementation failures" and "Checks for the predicted failures"): does the CPU FSM flip between
## APPROACH and RETREAT without settling? Run from the repo root:
##   scripts/run-test.sh test_ai_chatter.gd 60
##
## Real loop: main's _physics_process stays on, P1 is driven only by key events. Each round runs
## WINDOW fight ticks (600, 10 s) from the game's own round start (200 px apart). Writes, printed:
##   HARNESS  P2's CpuFsm is wrapped in a Spy that notes the distance and P1's state at each read
##            and forwards the call unchanged (as in test_ai_fsm.gd).
##
## A flip is two consecutive decisions, one APPROACH and the other RETREAT. Under the rules a flip
## has a cause: the distance moved into another band (near < 30, buffer 30-90, middle > 90;
## Revisions 7-8) between the two decisions, or P1's state changed
## (attacking, blocking), or P2's health or kick cooldown changed which rule applies. The check
## counts every flip and sorts it by cause, and asserts:
##   C1  enough decisions to measure (at least MIN_DECISIONS in the window)
##   C2  no flip without a cause: same distance band, same P1 state, same kick readiness, same
##       health band, and yet the state flipped. Under the rules that cannot happen; an FSM that
##       re-decides every tick, rolls where no rule rolls, or reads a changing value would.
##   C3  at most MAX_FLIPS (3) APPROACH<->RETREAT flips per 600 fight ticks, counted over the whole
##       window (Zhaohui, brief Revision 6). The longest run of consecutive flips is printed.

const HOLD_TICKS := 3
const WALL_LIMIT_MS := 100000
const WINDOW := 600
const RETREAT_LINE := 30.0
const APPROACH_LINE := 90.0
const MIN_DECISIONS := 40
const MAX_FLIPS := 3              # per 600 fight ticks; Zhaohui's limit (brief Revision 6, N27)

var checks := 0
var failures := 0
var started_ms := 0
var finished := false
var main: Node


class Spy extends RefCounted:
	var fsm: CpuFsm
	var obs := []
	func _init(seed_value: int) -> void:
		fsm = CpuFsm.new(seed_value)
	func read(f: Fighter) -> Intent:
		var o := f.opponent
		var before := fsm.history.size()
		var rec := {"read": obs.size(), "dist": absf(o.position.x - f.position.x), "o_state": o.state,
				"o_attacking": o.is_attacking(), "hp": f.health, "cd_before": fsm.cooldown}
		var it := fsm.read(f)
		rec["decided"] = fsm.history.size() > before
		rec["state"] = fsm.state
		rec["reason"] = fsm.reason
		obs.append(rec)
		return it


func _initialize() -> void:
	started_ms = Time.get_ticks_msec()
	print("A9 state chatter: Godot %s; headless, nothing is drawn" % Engine.get_version_info()["string"])
	_run.call_deferred()


func _run() -> void:
	var rounds := []
	rounds.append(await play_round("P1 still", 7271, "still"))
	rounds.append(await play_round("P1 holds block", 7272, "block"))
	rounds.append(await play_round("P1 walks in and out", 7273, "pace"))
	for r in rounds:
		report(r)
	finish()


func play_round(title: String, fsm_seed: int, mode: String) -> Dictionary:
	print("\n== %s (seed %d, %d fight ticks) ==" % [title, fsm_seed, WINDOW])
	main = load("res://game/main.tscn").instantiate()
	var spy := Spy.new(fsm_seed)
	main.round_started.connect(func(_n): main.p2.controller = spy)
	root.add_child(main)
	await process_frame
	await tap(KEY_ENTER)
	if not await wait_until(func(): return main.phase == "fight", 240):
		check(false, "harness", "the intro reached the fight (phase %s)" % main.phase)
		return {"title": title, "obs": []}
	print("    HARNESS: P2's controller wrapped in a Spy around CpuFsm.new(%d)" % fsm_seed)
	if mode == "block":
		send_key(KEY_L, true)
		print("    INPUT: L held")
	elif mode == "pace":
		print("    INPUT: D 30 ticks, A 30 ticks, repeated")
	while spy.obs.size() < WINDOW and main.phase == "fight" and not timed_out():
		if mode == "pace":
			await hold(KEY_D, 30)
			await hold(KEY_A, 30)
		else:
			await wait_ticks(1)
	send_key(KEY_L, false)
	var out := {"title": title, "obs": spy.obs.slice(0, WINDOW), "phase": main.phase,
			"p1": main.p1.health, "p2": main.p2.health}
	main.queue_free()
	await process_frame
	await process_frame
	return out


## Counts flips and sorts them by cause.
func report(r: Dictionary) -> void:
	var obs: Array = r["obs"]
	var d := obs.filter(func(x): return x["decided"])
	var flips := 0
	var crossed := 0
	var other_cause := 0
	var no_cause := []
	var counts := {}
	for x in d:
		var n := CpuFsm.state_name(x["state"])
		counts[n] = counts.get(n, 0) + 1
	for i in range(1, d.size()):
		var a: Dictionary = d[i - 1]
		var b: Dictionary = d[i]
		var pair := [a["state"], b["state"]]
		if not (pair.has(CpuFsm.State.APPROACH) and pair.has(CpuFsm.State.RETREAT)) or a["state"] == b["state"]:
			continue
		flips += 1
		if band(a["dist"]) != band(b["dist"]):
			crossed += 1
		elif a["o_state"] != b["o_state"] or a["o_attacking"] != b["o_attacking"] \
				or (a["cd_before"] <= 1) != (b["cd_before"] <= 1) or (a["hp"] < 25) != (b["hp"] < 25):
			other_cause += 1
		else:
			no_cause.append("reads %d -> %d: %s at %.1f px -> %s at %.1f px, P1 %s" % [a["read"], b["read"],
					CpuFsm.state_name(a["state"]), a["dist"], CpuFsm.state_name(b["state"]), b["dist"], b["o_state"]])
	print("\n== %s: %d reads, %d decisions %s; end: phase %s, P1 %d HP, P2 %d HP ==" % [r["title"], obs.size(),
			d.size(), counts, r.get("phase", "?"), r.get("p1", 0), r.get("p2", 0)])
	print("    APPROACH<->RETREAT flips: %d (distance changed band: %d; P1 / cooldown / health changed: %d; no cause: %d)" % [
			flips, crossed, other_cause, no_cause.size()])
	var run := 0
	var longest := 0
	for i in range(1, d.size()):
		var s2: Array = [d[i - 1]["state"], d[i]["state"]]
		if s2[0] != s2[1] and s2.has(CpuFsm.State.APPROACH) and s2.has(CpuFsm.State.RETREAT):
			run += 1
			longest = maxi(longest, run)
		else:
			run = 0
	print("    flips per 600 ticks: %.1f; longest run of consecutive flips: %d decisions" % [flips * 600.0 / maxi(obs.size(), 1), longest])
	check(d.size() >= MIN_DECISIONS, "C1", "%s: %d decisions in the window (at least %d)" % [r["title"], d.size(), MIN_DECISIONS])
	check(d.size() >= MIN_DECISIONS and no_cause.is_empty(), "C2", "%s: every APPROACH<->RETREAT flip has a cause (%d flips, %d without)" % [r["title"], flips, no_cause.size()])
	var per600 := flips * 600.0 / maxi(obs.size(), 1)
	check(d.size() >= MIN_DECISIONS and per600 <= MAX_FLIPS, "C3", "%s: at most %d APPROACH<->RETREAT flips per 600 ticks (got %d in %d reads = %.1f per 600)" % [r["title"], MAX_FLIPS, flips, obs.size(), per600])
	for s in no_cause.slice(0, 5):
		print("        ", s)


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


func timed_out() -> bool:
	return Time.get_ticks_msec() - started_ms > WALL_LIMIT_MS


func check(cond: bool, label: String, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
	print("%s [%s] %s" % ["PASS" if cond else "FAIL", label, msg])


func finish() -> void:
	if finished:
		return
	finished = true
	print("\n%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


## 0 near (< 30), 1 buffer (30-90), 2 middle and beyond (> 90).
func band(d: float) -> int:
	return 0 if d < RETREAT_LINE else (1 if d <= APPROACH_LINE else 2)
