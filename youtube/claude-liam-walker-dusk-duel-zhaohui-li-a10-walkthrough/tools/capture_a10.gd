extends Node
## Movie Maker capture driver for the A10 walkthrough film ("Dusk Duel, Finished"). Added as an
## autoload (CaptureDriver) to the isolated copy in capture/game only; the game's own scripts and
## scenes are not changed, and res://game/main.tscn stays the main scene, so it is the tree's
## current scene and main.gd loads and saves user://settings.json exactly as in the real game.
##
##   APPDATA=<scratch> godot --path capture/game --resolution 3840x2160 --fixed-fps 60
##       --disable-vsync --write-movie <ABSOLUTE>/capture/run-a.avi -- --run=A --out=<ABSOLUTE>/capture
##
## SCRIPTED INPUT, labelled as such in the film (not a playtest):
##   - every key is an InputEventKey (keycode + physical_keycode) sent through
##     Input.parse_input_event, the same event a keyboard produces; the menus, main.gd, ai_debug.gd,
##     prop_view.gd and P1's PlayerController read them through the game's own input map
##   - P2 (Aotake) keeps the game's own controller, CpuFsm.new(7270 + round, main.difficulty), set by
##     main.gd start_round(); the driver never touches it and only reads its decision history
##   - the P1 bot reads positions and states (as a player watching the screen would) to choose keys
## The driver writes NO game state: no position, health, phase, state, frame, setting, menu, focus or
## FSM property is assigned. It reads main.phase / paused / difficulty / settings.status / hud.notice,
## the focused control, the fighters, the FSM history, and the settings file's bytes (user://).
## Every input, decision, hit, phase change, settings-file read and assertion is one JSON line in
## <out>/run-<x>-log.jsonl; assertions are summarised in <out>/run-<x>-driver.json. Any failed
## assertion quits with exit code 1 instead of pressing the game's own Quit button.
##
## Run A (fresh scratch user:// holding a corrupt settings.json):
##   launch: warning on the HUD, defaults, focus on Start -> Down, Enter, Enter: Difficulty
##   normal -> hard -> easy (first change writes a valid file, the warning clears) -> Prop Room,
##   D held 3 s, A held 1.5 s, Esc back -> Start at easy, F2 on in the round call -> opening whiff,
##   then the P1 bot -> Esc pause, Resume -> K.O. -> result, F2 off -> Enter rematch -> Esc in the
##   round call, Quit to Title -> Difficulty easy -> normal -> hard, M (music muted) -> Quit.
## Run B (a fresh process on the same scratch user://):
##   title shows the saved settings (music off, Difficulty: Hard) -> Start at hard, F2 on -> P1 bot
##   -> K.O. -> result, F2 off -> Enter rematch -> a short fight -> Esc, Quit.

const KICK_GAP := 56.0          # P1 kicks when P2 is at most this far (P1 kick reach 59.73 px, A9 reel)
const TIMEOUT := 14000
const SETTINGS := "user://settings.json"

var run := "A"
var out_dir := ""
var tick := 0
var main: Node = null
var logf: FileAccess = null
var held := {}                  # keycode -> true while held
var release_at := {}            # keycode -> tick to release a tap
var checks := []
var failed := 0
var bot_on := false
var bot_blocks := true
var attack_gap := 60            # ticks between the bot's attacks (env A10_ATTACK_GAP)
var block_every := 2            # the bot blocks every Nth kick P2 starts (env A10_BLOCK_EVERY)
var p2_kicks := 0
var block_this := false
var last_attack := -100
var next_punch := false
var fsm_seen: Object = null
var logged := 0
var last_phase := ""
var results := {}
var pause_expected := false     # set only around the driver's own Esc presses


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.get_environment("A10_ATTACK_GAP") != "":
		attack_gap = int(OS.get_environment("A10_ATTACK_GAP"))
	if OS.get_environment("A10_BLOCK_EVERY") != "":
		block_every = int(OS.get_environment("A10_BLOCK_EVERY"))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--run="):
			run = a.substr(6)
		elif a.begins_with("--out="):
			out_dir = a.substr(6)
	if out_dir != "":
		logf = FileAccess.open(out_dir + "/run-%s-log.jsonl" % run.to_lower(), FileAccess.WRITE)
	_run.call_deferred()


# Harness only (added after take 3, BUILD-LOG): Godot skips drawing while its window is
# minimized, and Movie Maker then repeats the last drawn frame. The driver logs every window-mode
# change and, while minimized, draws the frame itself so the movie keeps the real picture.
var win_mode := -1
var forced_draws := 0


func _process(_delta: float) -> void:
	var m := DisplayServer.window_get_mode()
	if m != win_mode:
		_log("window_mode", {"mode": m, "minimized": m == DisplayServer.WINDOW_MODE_MINIMIZED})
		win_mode = m
	if run == "P" and tick == 30 and m != DisplayServer.WINDOW_MODE_MINIMIZED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
	if m == DisplayServer.WINDOW_MODE_MINIMIZED:
		forced_draws += 1
		RenderingServer.force_draw(false, 1.0 / 60.0)


func _physics_process(_delta: float) -> void:
	tick += 1
	for code in release_at.keys():
		if tick >= release_at[code]:
			release_at.erase(code)
			_key(code, false, "")
	if main == null:
		return
	if main.phase != last_phase:
		_log("phase", {"phase": main.phase, "round": main.round_number, "difficulty": main.difficulty})
		last_phase = main.phase
	_log_decisions()
	if main.paused and not pause_expected:
		_check(false, "EXTERNAL", "the game is paused without a driver Esc (outside input?); take abandoned")
		_finish_fail()
		return
	if bot_on and main.phase == "fight" and not main.paused:
		_bot()
	if tick >= TIMEOUT:
		_check(false, "TIMEOUT", "driver timeout at tick %d" % tick)
		_finish_fail()


# ---------------------------------------------------------------- logging and checks

func _log(kind: String, data: Dictionary) -> void:
	var d := {"tick": tick, "t": snappedf(tick / 60.0, 0.001), "proc_frame": Engine.get_process_frames(),
			"physics_frame": Engine.get_physics_frames(), "event": kind}
	d.merge(data)
	var line := JSON.stringify(d)
	print(line)
	if logf:
		logf.store_line(line)
		logf.flush()


func _check(cond: bool, id: String, msg: String) -> void:
	checks.append({"id": id, "pass": cond, "msg": msg, "tick": tick})
	if not cond:
		failed += 1
	_log("check", {"id": id, "pass": cond, "msg": msg})


func _settings_text() -> String:
	return FileAccess.get_file_as_string(SETTINGS) if FileAccess.file_exists(SETTINGS) else "<missing>"


func _log_settings(why: String) -> String:
	var text := _settings_text()
	_log("settings_file", {"why": why, "path": ProjectSettings.globalize_path(SETTINGS), "text": text,
			"status": main.settings.status, "notice": main.hud.notice})
	return text


func _write_results() -> void:
	results["run"] = run
	results["checks"] = checks
	results["failed"] = failed
	results["ticks"] = tick
	results["forced_draws"] = forced_draws
	if out_dir != "":
		var f := FileAccess.open(out_dir + "/run-%s-driver.json" % run.to_lower(), FileAccess.WRITE)
		f.store_string(JSON.stringify(results, " ") + "\n")
		f.close()


func _finish_fail() -> void:
	_write_results()
	_log("end", {"exit": 1, "failed": failed})
	get_tree().quit(1)


# ---------------------------------------------------------------- input

func _key(code: Key, down: bool, label: String) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = down
	Input.parse_input_event(ev)
	held[code] = down
	_log("input", {"key": OS.get_keycode_string(code), "down": down, "label": label})


func _press(code: Key, label: String, hold := 4) -> void:
	_key(code, true, label)
	release_at[code] = tick + hold


func _hold(code: Key, down: bool) -> void:
	if held.get(code, false) == down:
		return
	_key(code, down, "bot" if down else "")


func _release_all() -> void:
	for code in held.keys():
		if held[code]:
			_key(code, false, "release")
	release_at.clear()


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _tap_w(code: Key, label: String, after: int) -> void:
	_press(code, label)
	await _wait(after)


func _until(cond: Callable, max_ticks: int) -> bool:
	var n := 0
	while not cond.call():
		await get_tree().physics_frame
		n += 1
		if n > max_ticks:
			return false
	return true


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _fname() -> String:
	var c := _focus()
	return "none" if c == null else String(c.name)


# ---------------------------------------------------------------- game observation

func _connect() -> void:
	for f in [main.p1, main.p2]:
		f.attack_resolved.connect(func(who, kind, result, _p): _log("attack", {"by": String(who.name),
				"kind": kind, "result": result, "gap": snappedf(_gap(), 0.1), "p1_hp": main.p1.health,
				"p2_hp": main.p2.health, "p1_state": main.p1.state, "p2_state": main.p2.state}))
		f.health_changed.connect(func(who, h): _log("health", {"who": String(who.name), "hp": h}))
		f.knocked_out.connect(func(who): _log("knocked_out", {"who": String(who.name)}))
	main.p2.attack_started.connect(func(_who, kind):
		if kind == "kick":
			p2_kicks += 1
			block_this = bot_blocks and (p2_kicks % block_every == 1 or block_every == 1)
			_log("p2_attack_started", {"kind": kind, "n": p2_kicks, "bot_blocks_it": block_this}))
	main.round_started.connect(func(n): _log("round_started", {"round": n, "difficulty": main.difficulty,
			"seed": 7270 + n}))
	main.round_over.connect(func(w): _log("round_over", {"winner": "none" if w == null else String(w.name),
			"p1_hp": main.p1.health, "p2_hp": main.p2.health}))
	main.paused_changed.connect(func(p): _log("paused_changed", {"paused": p, "focus": _fname()}))


func _gap() -> float:
	return main.p2.position.x - main.p1.position.x


func _log_decisions() -> void:
	var fsm: Variant = main.p2.controller
	if not (fsm is CpuFsm):
		return
	if fsm != fsm_seen:
		fsm_seen = fsm
		logged = 0
	while logged < fsm.history.size():
		var h: Dictionary = fsm.history[logged]
		_log("decision", {"n": logged, "read": h["read"], "state": CpuFsm.state_name(h["state"]),
				"reason": h["reason"], "dist": snappedf(h["dist"], 0.1), "level": fsm.level,
				"next": fsm.ticks_to_decision, "cd": fsm.cooldown, "p1_hp": main.p1.health,
				"p2_hp": main.p2.health})
		logged += 1


# ---------------------------------------------------------------- the P1 bot (reads, presses keys)

func _bot() -> void:
	var p1: Fighter = main.p1
	var p2: Fighter = main.p2
	var gap := _gap()
	var dist := absf(gap)
	var toward: Key = KEY_D if gap > 0.0 else KEY_A
	var away: Key = KEY_A if gap > 0.0 else KEY_D
	var threat: bool = p2.state == "kick" and p2.frame <= 12 and dist < 90.0
	if block_this and threat:
		_hold(toward, false)
		_hold(away, false)
		_hold(KEY_L, true)
		return
	_hold(KEY_L, false)
	_hold(away, false)
	if p1.state != "idle" and p1.state != "walk":
		_hold(toward, false)
		return
	if dist > KICK_GAP:
		_hold(toward, true)
		return
	_hold(toward, false)
	if tick - last_attack > attack_gap:
		var punch_ok := dist <= p1.reach("punch") - 2.0
		if next_punch and punch_ok:
			_press(KEY_J, "bot punch", 3)
		else:
			_press(KEY_K, "bot kick", 3)
		next_punch = not next_punch
		last_attack = tick


## One round, from the round call to the result screen. pause_at > 0: Esc at that fight tick,
## then Enter on Resume after hold ticks.
func _fight(pause_at: int, pause_hold: int) -> void:
	var ft := 0
	while main.phase == "intro" or main.phase == "fight":
		await get_tree().physics_frame
		if main.phase != "fight" or main.paused:
			continue
		ft += 1
		if ft == 1:
			_log("fight_start", {"gap": snappedf(_gap(), 0.1), "level": main.p2.controller.level})
		if ft == 20:
			_press(KEY_J, "J: punch from far (opening whiff)", 3)
		if ft == 60:
			bot_on = true
			_log("bot", {"on": true, "blocks": bot_blocks, "attack_gap": attack_gap, "block_every": block_every})
		if pause_at > 0 and ft == pause_at:
			bot_on = false
			_release_all()
			pause_expected = true
			_press(KEY_ESCAPE, "Esc: pause")
			await _wait(12)
			_check(main.paused and main.menu.pause_menu.visible, "PAUSE", "Esc pauses; pause menu shown (%s)" % main.paused)
			_check(_focus() == main.menu.resume_button, "PAUSE", "Resume has the focus (%s)" % _fname())
			_check(main.menu.to_title_button.visible and main.menu.pause_quit.visible, "PAUSE",
					"pause menu: Resume, Quit to Title, Quit visible (desktop)")
			var hp := [main.p1.health, main.p2.health]
			var reads: int = main.p2.controller.reads
			await _wait(pause_hold)
			_check(reads == main.p2.controller.reads and hp == [main.p1.health, main.p2.health], "PAUSE",
					"while paused: CPU reads unchanged (%d), health unchanged" % reads)
			_press(KEY_ENTER, "Enter: Resume")
			await _wait(10)
			pause_expected = false
			_check(not main.paused and not main.menu.pause_menu.visible and main.phase == "fight", "PAUSE",
					"Enter on Resume: the fight goes on (%s, %s)" % [main.paused, main.phase])
			bot_on = true
	bot_on = false
	_release_all()
	await _until(func(): return main.phase == "result", 300)


# ---------------------------------------------------------------- the runs

func _run() -> void:
	await get_tree().process_frame
	main = get_tree().current_scene
	if main == null or not main.has_method("confirm"):
		push_error("CaptureDriver: the current scene is not main.tscn")
		get_tree().quit(1)
		return
	_connect()
	_log("start", {"run": run, "godot": Engine.get_version_info().string,
			"user_dir": OS.get_user_data_dir(), "current_scene": main.scene_file_path,
			"window": str(DisplayServer.window_get_size()), "viewport": str(get_viewport().get_visible_rect().size)})
	await _wait(5)
	if run == "P":
		await _run_p()
	elif run == "A":
		await _run_a()
	else:
		await _run_b()


func _run_a() -> void:
	var m := main
	_check(m.settings.path == SETTINGS, "A1", "main is the current scene and uses %s (%s)" % [SETTINGS, m.settings.path])
	_check(m.settings.status == "corrupt", "A1", "the corrupt file is read as corrupt (%s)" % m.settings.status)
	_check(m.hud.notice != "", "A1", "the HUD shows the warning: '%s'" % m.hud.notice)
	_check(m.difficulty == "normal" and not m.audio.is_muted("Music") and not m.audio.is_muted("SFX"), "A1",
			"defaults for the session: normal, music and effects on")
	results["settings_at_launch"] = _log_settings("launch: corrupt file, left as it is")
	_check(_focus() == m.menu.start_button, "A2", "Start has the keyboard focus at launch (%s)" % _fname())
	await _wait(170)

	await _tap_w(KEY_DOWN, "Down: focus to Difficulty", 45)
	_check(_focus() == m.menu.difficulty_button, "A3", "Down moves the focus to Difficulty (%s)" % _fname())
	await _tap_w(KEY_ENTER, "Enter: Difficulty", 12)
	_check(m.difficulty == "hard", "A3", "Enter: normal -> hard (%s, '%s')" % [m.difficulty, m.menu.difficulty_button.text])
	var t1 := _log_settings("after the first change: a valid file replaces the corrupt one")
	var j1: Variant = JSON.parse_string(t1)
	_check(typeof(j1) == TYPE_DICTIONARY and j1.get("version") == 1.0 and j1.get("difficulty") == "hard", "A3",
			"the file is now valid JSON, version 1, difficulty hard")
	_check(m.hud.notice == "", "A3", "the warning is gone after a successful save ('%s')" % m.hud.notice)
	results["settings_after_first_change"] = t1
	await _wait(60)
	await _tap_w(KEY_ENTER, "Enter: Difficulty", 12)
	_check(m.difficulty == "easy", "A3", "Enter: hard -> easy (%s)" % m.difficulty)
	_log_settings("level easy")
	await _wait(60)

	await _tap_w(KEY_DOWN, "Down: focus to Prop Room", 45)
	_check(_focus() == m.menu.prop_room_button, "A4", "Down moves the focus to Prop Room (%s)" % _fname())
	await _tap_w(KEY_ENTER, "Enter: Prop Room", 60)
	_check(m.phase == "props" and m.prop_view.is_open(), "A4", "the prop room is open (phase %s)" % m.phase)
	_hold(KEY_D, true)
	await _wait(180)
	_hold(KEY_D, false)
	_log("prop_camera", {"angle_deg": snappedf(rad_to_deg(m.prop_view.angle), 0.1)})
	_check(absf(absf(rad_to_deg(m.prop_view.angle)) - 180.0) < 3.0, "A4", "D held 3 s orbits the camera about 180 degrees (%.1f)" % rad_to_deg(m.prop_view.angle))
	await _wait(30)
	_hold(KEY_A, true)
	await _wait(90)
	_hold(KEY_A, false)
	_log("prop_camera", {"angle_deg": snappedf(rad_to_deg(m.prop_view.angle), 0.1)})
	await _wait(45)
	await _tap_w(KEY_ESCAPE, "Esc: back to the title", 50)
	_check(m.phase == "title" and not m.prop_view.is_open(), "A4", "Esc closes the room, back to the title (%s)" % m.phase)

	var tries := 0
	while _focus() != m.menu.start_button and tries < 4:
		await _tap_w(KEY_UP, "Up", 35)
		tries += 1
	_check(_focus() == m.menu.start_button, "A5", "focus back on Start (%s)" % _fname())
	await _wait(20)
	_press(KEY_ENTER, "Enter: Start")
	await _until(func(): return m.phase == "intro", 30)
	_check(m.phase == "intro" and m.round_number == 1, "A5", "round 1 starts (%s)" % m.phase)
	_check(m.p2.controller is CpuFsm and m.p2.controller.level == "easy", "A5", "P2's CpuFsm is at easy (%s)" % m.p2.controller.level)
	await _until(func(): return m.phase_frame >= 20, 60)
	_press(KEY_F2, "F2: AI debug view on")
	bot_blocks = true
	await _fight(300, 150)
	_check(m.winner == m.p1, "A6", "round 1 (easy): Akaken wins (%s; P1 %d, P2 %d)" % [
			"none" if m.winner == null else m.winner.name, m.p1.health, m.p2.health])
	results["round1"] = {"winner": "none" if m.winner == null else String(m.winner.name), "p1_hp": m.p1.health}
	await _wait(90)
	_press(KEY_F2, "F2: AI debug view off")
	await _wait(80)
	_press(KEY_ENTER, "Enter: rematch")
	await _until(func(): return m.phase == "intro", 30)
	_check(m.round_number == 2 and m.p1.health == 100 and m.p2.health == 100, "A7",
			"rematch: round 2, both at full health (%d, %d)" % [m.p1.health, m.p2.health])
	await _wait(30)
	pause_expected = true
	await _tap_w(KEY_ESCAPE, "Esc: pause in the round call", 70)
	_check(m.paused and m.menu.pause_menu.visible, "A7", "paused in the round call, pause menu shown")
	await _tap_w(KEY_DOWN, "Down: focus to Quit to Title", 50)
	_check(_focus() == m.menu.to_title_button, "A7", "focus on Quit to Title (%s)" % _fname())
	await _tap_w(KEY_ENTER, "Enter: Quit to Title", 60)
	pause_expected = false
	_check(m.phase == "title" and not m.paused and _focus() == m.menu.start_button, "A7",
			"back on the title, not paused, Start focused (%s, %s)" % [m.phase, _fname()])

	await _tap_w(KEY_DOWN, "Down: focus to Difficulty", 45)
	await _tap_w(KEY_ENTER, "Enter: Difficulty", 12)
	_check(m.difficulty == "normal", "A8", "Enter: easy -> normal (%s)" % m.difficulty)
	await _wait(55)
	await _tap_w(KEY_ENTER, "Enter: Difficulty", 12)
	_check(m.difficulty == "hard", "A8", "Enter: normal -> hard (%s)" % m.difficulty)
	_log_settings("level hard")
	await _wait(70)
	await _tap_w(KEY_M, "M: mute music", 12)
	_check(m.audio.is_muted("Music") and not m.audio.is_muted("SFX"), "A8", "M mutes the music; effects on")
	var t2 := _log_settings("before Quit: music muted, level hard")
	var j2: Variant = JSON.parse_string(t2)
	_check(typeof(j2) == TYPE_DICTIONARY and j2.get("music_muted") == true and j2.get("effects_muted") == false
			and j2.get("difficulty") == "hard" and j2.get("version") == 1.0, "A8",
			"the file holds version 1, music muted, effects on, hard")
	results["settings_before_quit"] = t2
	await _wait(110)
	await _tap_w(KEY_DOWN, "Down: focus to Prop Room", 40)
	await _tap_w(KEY_DOWN, "Down: focus to Quit", 60)
	_check(_focus() == m.menu.start_quit, "A9", "focus on Quit (%s)" % _fname())
	if failed > 0:
		_finish_fail()
		return
	_write_results()
	_log("end", {"exit": 0, "failed": 0, "how": "Enter on the game's own Quit button"})
	_press(KEY_ENTER, "Enter: Quit")
	await _wait(90)
	_check(false, "A9", "the game did not quit after Enter on Quit")
	_finish_fail()


func _run_b() -> void:
	var m := main
	var t0 := _log_settings("launch of a fresh process on the same user://")
	results["settings_at_launch"] = t0
	_check(m.settings.path == SETTINGS and m.settings.status == "ok", "B1", "the saved file loads (%s)" % m.settings.status)
	_check(m.audio.is_muted("Music") and not m.audio.is_muted("SFX"), "B1", "music muted, effects on, as saved")
	_check(m.difficulty == "hard" and m.menu.difficulty_button.text == "Difficulty: Hard", "B1",
			"the level is hard ('%s')" % m.menu.difficulty_button.text)
	_check(m.hud.notice == "", "B1", "no warning ('%s')" % m.hud.notice)
	_check(_focus() == m.menu.start_button, "B1", "Start has the focus (%s)" % _fname())
	await _wait(210)
	_press(KEY_ENTER, "Enter: Start")
	await _until(func(): return m.phase == "intro", 30)
	_check(m.p2.controller is CpuFsm and m.p2.controller.level == "hard", "B2", "P2's CpuFsm is at hard (%s)" % m.p2.controller.level)
	await _until(func(): return m.phase_frame >= 20, 60)
	_press(KEY_F2, "F2: AI debug view on")
	bot_blocks = OS.get_environment("A10_BOT_BLOCKS_B") != "0"
	await _fight(0, 0)
	results["round1"] = {"winner": "none" if m.winner == null else String(m.winner.name),
			"p1_hp": m.p1.health, "p2_hp": m.p2.health, "bot_blocks": bot_blocks}
	_check(m.winner == m.p2, "B3", "round 1 (hard): Aotake wins, Akaken loses (%s; P1 %d, P2 %d)" % [
			"none" if m.winner == null else m.winner.name, m.p1.health, m.p2.health])
	await _wait(90)
	_press(KEY_F2, "F2: AI debug view off")
	await _wait(80)
	_press(KEY_ENTER, "Enter: rematch")
	await _until(func(): return m.phase == "intro", 30)
	_check(m.round_number == 2 and m.p1.health == 100 and m.p2.health == 100 and m.p2.controller.level == "hard", "B4",
			"rematch: round 2 at hard, both at full health")
	await _until(func(): return m.phase == "fight", 90)
	bot_on = true
	await _wait(240)
	bot_on = false
	_release_all()
	await _wait(10)
	pause_expected = true
	await _tap_w(KEY_ESCAPE, "Esc: pause", 60)
	await _tap_w(KEY_DOWN, "Down: focus to Quit to Title", 35)
	await _tap_w(KEY_DOWN, "Down: focus to Quit", 60)
	_check(_focus() == m.menu.pause_quit, "B5", "focus on the pause menu's Quit (%s)" % _fname())
	var t1 := _settings_text()
	_check(t1 == t0, "B5", "the settings file is unchanged by run B (no setting changed)")
	if failed > 0:
		_finish_fail()
		return
	_write_results()
	_log("end", {"exit": 0, "failed": 0, "how": "Enter on the pause menu's Quit button"})
	_press(KEY_ENTER, "Enter: Quit")
	await _wait(90)
	_check(false, "B5", "the game did not quit after Enter on Quit")
	_finish_fail()


# Probe only (minimize probe, BUILD-LOG): minimized at tick 30 by _process; the focus moves
# every 20 ticks so the picture changes; quits at tick 150.
func _run_p() -> void:
	for i in 5:
		await _tap_w(KEY_DOWN, "Down", 20)
	await _until(func(): return tick >= 150, 200)
	_log("end", {"exit": 0, "forced_draws": forced_draws})
	_write_results()
	get_tree().quit(0)
