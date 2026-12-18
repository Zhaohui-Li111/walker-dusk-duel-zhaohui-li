extends SceneTree
## A10 run 5: the front door by keyboard alone (CHANGE-BRIEF.md, A6, A11). Run from the repo root:
##   scripts/run-test.sh test_menu.gd 60
## The real game loop runs; every key is an InputEventKey through Input.parse_input_event.
## Reads only: the focused control (root.gui_get_focus_owner()), the menus' visibility and button
## texts / accessibility names, main.phase, main.paused, main.difficulty, the round's CPU level,
## the scratch settings file's bytes. Writes, each printed: main.use_settings(<scratch path>);
## main.quit_hook (records a Quit press instead of quitting this process); main.is_web = true for
## the Web case.
##
## Checks:
##   M1  when the scene starts, Start has the keyboard focus
##   M2  Down, Enter, Enter: Difficulty cycles normal -> hard -> easy... (two presses: hard? see
##       below) and the level is saved to the settings file
##   M3  Up, Enter: the round starts at the chosen level (intro, then fight; CPU of that level)
##   M4  Esc: paused, the pause menu is shown, Resume has focus; Enter: resumed, menu hidden
##   M5  Esc, Down, Enter (Quit to Title): title, start menu shown, Start has focus, not paused
##   M6  Quit (start menu and pause menu) calls main's quit request
##   M7  is_web: Quit is hidden in both menus, Quit to Title stays
##   M8  every button has a non-empty accessibility_name

var checks := 0
var failures := 0
var main: Node
var quits := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("A10 menu: Godot %s; headless, nothing is drawn" % Engine.get_version_info().string)
	var scratch := OS.get_environment("TEMP").replace("\\", "/") + "/a10_menu_test_%d" % OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(scratch)
	var spath := scratch + "/settings.json"
	main = await new_main(false)
	main.use_settings(spath)
	print("    HARNESS: main.use_settings(%s)" % spath)

	print("\n== M1 focus on start ==")
	check(focus() == main.menu.start_button, "M1", "Start has the focus when the scene starts (%s)" % _name(focus()))
	check(main.menu.start_menu.visible and not main.menu.pause_menu.visible, "M1", "the start menu is shown, the pause menu not")

	print("\n== M2 difficulty by keyboard ==")
	await key(KEY_DOWN, "Down")
	check(focus() == main.menu.difficulty_button, "M2", "Down moves the focus to Difficulty (%s)" % _name(focus()))
	await key(KEY_ENTER, "Enter")
	check(main.difficulty == "hard" and main.menu.difficulty_button.text == "Difficulty: Hard", "M2",
		"Enter: normal -> hard (%s, '%s')" % [main.difficulty, main.menu.difficulty_button.text])
	await key(KEY_ENTER, "Enter")
	check(main.difficulty == "easy", "M2", "Enter again: hard -> easy (%s)" % main.difficulty)
	await key(KEY_ENTER, "Enter")
	await key(KEY_ENTER, "Enter")
	check(main.difficulty == "hard" and main.phase == "title", "M2", "two more: easy -> normal -> hard; still on the title (%s, %s)" % [main.difficulty, main.phase])
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(spath)) if FileAccess.file_exists(spath) else null
	check(typeof(saved) == TYPE_DICTIONARY and saved.get("difficulty") == "hard", "M2", "the level is saved (%s)" % [saved])

	print("\n== M3 start by keyboard ==")
	await key(KEY_UP, "Up")
	check(focus() == main.menu.start_button, "M3", "Up moves the focus back to Start")
	await key(KEY_ENTER, "Enter")
	check(main.phase == "intro" and not main.menu.start_menu.visible, "M3", "Enter starts the round (%s), the menu hides" % main.phase)
	await wait_until(func(): return main.phase == "fight", 120)
	check(main.phase == "fight" and main.p2.controller.level == "hard", "M3",
		"the fight starts with a hard CPU (%s, %s)" % [main.phase, main.p2.controller.level])
	check(focus() == null, "M3", "no button keeps the focus during the fight (%s)" % _name(focus()))

	print("\n== M4 pause menu ==")
	await key(KEY_ESCAPE, "Esc")
	check(main.paused and main.menu.pause_menu.visible, "M4", "Esc pauses and shows the pause menu")
	check(focus() == main.menu.resume_button, "M4", "Resume has the focus (%s)" % _name(focus()))
	await key(KEY_ENTER, "Enter")
	check(not main.paused and not main.menu.pause_menu.visible, "M4", "Enter on Resume resumes and hides the menu")
	check(main.phase == "fight", "M4", "the fight goes on (%s)" % main.phase)

	print("\n== M5 quit to title ==")
	await key(KEY_ESCAPE, "Esc")
	await key(KEY_DOWN, "Down")
	check(focus() == main.menu.to_title_button, "M5", "Down moves to Quit to Title (%s)" % _name(focus()))
	await key(KEY_ENTER, "Enter")
	check(main.phase == "title" and not main.paused, "M5", "Enter goes back to the title, not paused (%s, paused %s)" % [main.phase, main.paused])
	check(main.menu.start_menu.visible and not main.menu.pause_menu.visible, "M5", "the start menu is shown again")
	check(focus() == main.menu.start_button, "M5", "Start has the focus (%s)" % _name(focus()))

	print("\n== M6 quit ==")
	main.quit_hook = func(): quits += 1
	print("    HARNESS: main.quit_hook records Quit presses")
	# run 6: Prop Room sits between Difficulty and Quit, so Quit is three Downs from Start
	await key(KEY_DOWN, "Down")
	await key(KEY_DOWN, "Down")
	await key(KEY_DOWN, "Down")
	check(focus() == main.menu.start_quit, "M6", "Down x3 reaches Quit (%s)" % _name(focus()))
	await key(KEY_ENTER, "Enter")
	check(quits == 1, "M6", "Enter on the start menu's Quit asks to quit (%d)" % quits)
	await key(KEY_UP, "Up")
	await key(KEY_UP, "Up")
	await key(KEY_UP, "Up")
	await key(KEY_ENTER, "Enter")
	await wait_until(func(): return main.phase == "fight", 120)
	await key(KEY_ESCAPE, "Esc")
	await key(KEY_DOWN, "Down")
	await key(KEY_DOWN, "Down")
	check(focus() == main.menu.pause_quit, "M6", "in the pause menu, Down, Down reaches Quit (%s)" % _name(focus()))
	await key(KEY_ENTER, "Enter")
	check(quits == 2, "M6", "Enter on the pause menu's Quit asks to quit (%d)" % quits)

	print("\n== M8 accessible names ==")
	var buttons := [main.menu.start_button, main.menu.difficulty_button, main.menu.prop_room_button, main.menu.start_quit,
			main.menu.resume_button, main.menu.to_title_button, main.menu.pause_quit]
	var names := buttons.map(func(b): return b.accessibility_name)
	check(names.all(func(n): return String(n) != ""), "M8", "every button has an accessibility_name: %s" % [names])
	main.queue_free()
	await process_frame

	print("\n== M7 Web ==")
	main = await new_main(true)
	check(main.menu.start_menu.visible and not main.menu.start_quit.visible, "M7", "on Web the start menu has no Quit")
	await key(KEY_ENTER, "Enter")
	await wait_until(func(): return main.phase == "fight", 120)
	await key(KEY_ESCAPE, "Esc")
	check(main.menu.to_title_button.visible and not main.menu.pause_quit.visible, "M7",
		"on Web the pause menu keeps Quit to Title and has no Quit")
	main.queue_free()
	await process_frame
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func new_main(web: bool) -> Node:
	var m: Node = load("res://game/main.tscn").instantiate()
	if web:
		m.is_web = true
		print("    HARNESS: main.is_web = true (before it enters the tree)")
	root.add_child(m)
	await process_frame
	await process_frame
	return m


func focus() -> Control:
	return root.gui_get_focus_owner()


func _name(c: Control) -> String:
	return "none" if c == null else String(c.name)


func key(code: Key, label: String) -> void:
	for pressed in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await process_frame
	await process_frame
	print("    INPUT: %s" % label)


func wait_until(cond: Callable, max_ticks: int) -> bool:
	var limit := Engine.get_physics_frames() + max_ticks
	while not cond.call():
		if Engine.get_physics_frames() > limit:
			return false
		await process_frame
	return true


func check(cond: bool, rule: String, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
	print("%s [%s] %s" % ["PASS" if cond else "FAIL", rule, msg])
