extends SceneTree
## Movie Maker capture of the A9 FSM CPU (P2 Aotake) in the running game, on an isolated copy
## (capture/game; nothing in the game is changed).
##   godot --path capture/game --write-movie <ABSOLUTE>/capture/a9_play.avi --fixed-fps 60
##         --disable-vsync --resolution 3840x2160 --script res://capture_a9.gd
## Adapted from the A7 reel's capture_a7.gd. SCRIPTED INPUT, labelled as such in the film:
##   - Enter (confirm), F2 (debug_ai), D (p1_right), K (p1_kick) and L (p1_block) are sent as
##     InputEventAction through Input.parse_input_event; main.gd, ai_debug.gd and P1's real
##     PlayerController read them.
##   - P2 (Aotake) keeps the game's own controller: CpuFsm.new(7270 + round_number), set by
##     main.gd start_round(). The driver never touches it; it only reads its decisions for the log.
## No position, health, phase, state, frame or FSM property is written by this script.
## Timeline (one round, round 1, FSM seed 7271):
##   title 120 ticks -> Enter -> intro (F2 pressed on intro tick 20: debug view on) -> fight
##   A "far opening": P1 stands still for STILL_TICKS; P2 starts 200 px away
##   B "close exchange": P1 is a simple reactive bot: hold block while P2's kick is in startup or
##     active, otherwise walk in to kick range and kick
##   C "low health": the same bot, once P2 is below 25 HP, until the round ends (or TIMEOUT)
##   result screen held, F2 pressed again (view off), quit.
## Every FSM decision is logged (read, state, rule, distance, both healths), with inputs and hits.

const STILL_TICKS := 300            # scenario A: P1 does nothing for 5 s
const P1_KICK_GAP := 56.0           # P1 kicks when P2 is at most this far (P1 kick_range 59.73 px)
const TIMEOUT := 5400

var main: Node
var frame := 0
var fight_tick := 0
var held := {}
var phase_name := "title"
var logged := 0
var low_since := -1
var result_tick := -1
var last_p1_kick := -100


func _initialize() -> void:
	main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	_setup.call_deferred()


func _setup() -> void:
	for f in [main.p1, main.p2]:
		f.attack_resolved.connect(_on_attack_resolved)
		f.health_changed.connect(_on_health)
	main.round_started.connect(func(n): print("tick %d  ROUND %d started; P2 controller %s seed %d" % [
			frame, n, main.p2.controller.get_class(), 7270 + n]))
	process_frame.connect(_tick)
	print("reach kick P1 %.2f P2 %.2f; half width P1 %.2f P2 %.2f" % [main.p1.reach("kick"),
			main.p2.reach("kick"), main.p1.body_half_width(), main.p2.body_half_width()])


func _on_attack_resolved(f: Node, kind: String, result: String, _point: Vector2) -> void:
	print("tick %d  t=%.3fs  %s by %s (%s) | gap %.1f | P1 %s HP %d  P2 %s HP %d" % [frame, frame / 60.0,
			result.to_upper(), f.name, kind, _gap(), main.p1.state, main.p1.health, main.p2.state,
			main.p2.health])


func _on_health(f: Node, h: int) -> void:
	print("tick %d  t=%.3fs  HEALTH %s %d" % [frame, frame / 60.0, f.name, h])
	if f == main.p2 and h < 25 and low_since < 0:
		low_since = frame
		print("tick %d  t=%.3fs  P2 LOW HEALTH (< 25)" % [frame, frame / 60.0])


func _send(action: String, pressed: bool) -> void:
	if held.get(action, false) == pressed:
		return
	var e := InputEventAction.new()
	e.action = action
	e.pressed = pressed
	Input.parse_input_event(e)
	held[action] = pressed
	print("tick %d  t=%.3fs  INPUT %s %s" % [frame, frame / 60.0, action, "down" if pressed else "up"])


func _tap(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event.call_deferred(up)
	print("tick %d  t=%.3fs  INPUT %s tap" % [frame, frame / 60.0, action])


func _gap() -> float:
	return main.p2.position.x - main.p1.position.x


func _log_decisions() -> void:
	var fsm = main.p2.controller
	if not (fsm is CpuFsm):
		return
	while logged < fsm.history.size():
		var h: Dictionary = fsm.history[logged]
		print("tick %d  t=%.3fs  DECISION %d read %d  %-8s %-36s dist %.1f | P1 %s HP %d  P2 HP %d%s" % [
				frame, frame / 60.0, logged, h["read"], CpuFsm.state_name(h["state"]), h["reason"], h["dist"],
				main.p1.state, main.p1.health, main.p2.health,
				"  LOW" if main.p2.health < 25 else ""])
		logged += 1


func _bot() -> void:
	var p1: Fighter = main.p1
	var p2: Fighter = main.p2
	var threat: bool = p2.state == "kick" and p2.frame <= 12 and _gap() < 90.0
	if threat:
		_send("p1_right", false)
		_send("p1_block", true)
		return
	_send("p1_block", false)
	if p1.state != "idle" and p1.state != "walk":
		_send("p1_right", false)
		return
	if _gap() > P1_KICK_GAP:
		_send("p1_right", true)
	else:
		_send("p1_right", false)
		if frame - last_p1_kick > 4:
			_tap("p1_kick")
			last_p1_kick = frame


func _tick() -> void:
	frame += 1
	if frame == 120:
		print("tick %d  t=%.3fs  Enter (confirm)" % [frame, frame / 60.0])
		_tap("confirm")
	if main.phase == "intro" and main.phase_frame == 20 and phase_name == "title":
		phase_name = "intro"
		_tap("debug_ai")
	_log_decisions()
	match main.phase:
		"fight":
			fight_tick += 1
			if fight_tick == 1:
				print("tick %d  t=%.3fs  FIGHT | gap %.1f | scenario A far opening: P1 still" % [frame,
						frame / 60.0, _gap()])
			if fight_tick == STILL_TICKS + 1:
				print("tick %d  t=%.3fs  scenario B close exchange: P1 bot on | gap %.1f" % [frame, frame / 60.0,
						_gap()])
			if fight_tick > STILL_TICKS:
				_bot()
		"ko", "result":
			_send("p1_right", false)
			_send("p1_block", false)
			if main.phase == "result" and result_tick < 0:
				result_tick = frame
				print("tick %d  t=%.3fs  RESULT | P1 HP %d  P2 HP %d" % [frame, frame / 60.0, main.p1.health,
						main.p2.health])
			if result_tick > 0 and frame == result_tick + 90:
				_tap("debug_ai")
			if result_tick > 0 and frame >= result_tick + 150:
				print("capture done, frames %d; P1 health %d, P2 health %d; low since tick %d" % [frame,
						main.p1.health, main.p2.health, low_since])
				quit()
	if frame >= TIMEOUT:
		print("capture TIMEOUT at %d frames; P1 %d P2 %d" % [frame, main.p1.health, main.p2.health])
		quit(1)
