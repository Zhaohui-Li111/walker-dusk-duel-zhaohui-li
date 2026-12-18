extends SceneTree
## A10 run 6: the A3 prop room in the finished game (CHANGE-BRIEF.md, A7 option a; Zhaohui's
## choice "View + orbit camera"). Run from the repo root:
##   scripts/run-test.sh test_prop_room.gd 60
## Real game loop; every key is an InputEventKey through Input.parse_input_event. Headless draws
## nothing: this checks structure and state, not how the room looks (HUMAN CHECK).
## Reads only: the focused control, main.phase, the PropView container's visibility and its
## SubViewport's children, the props' node names, the room camera's position and `current`,
## the fighters' positions, the CPU's read count. Writes nothing but key events.
##
## Checks:
##   R1  Down x2 reaches Prop Room; Enter opens it: phase "props", menu hidden, room shown
##   R2  the room is the A3 room: its three props, granite floor and plinth, inside a SubViewport
##       with its own 3D world; its camera is current there and starts at the room's own view
##   R3  while it is open the fight does not step: fighters still, no CPU read; Esc does not pause
##   R4  holding Right orbits the camera (angle grows, distance and height stay); Left turns back
##   R5  Esc returns to the title: room freed, container hidden, Prop Room focused, start menu shown
##   R6  a round then starts and runs as usual

var checks := 0
var failures := 0
var main: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("A10 prop room: Godot %s; headless, nothing is drawn" % Engine.get_version_info().string)
	main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var p1x: float = main.p1.position.x
	var p2x: float = main.p2.position.x

	print("\n== R1 open from the menu ==")
	await key(KEY_DOWN, "Down")
	await key(KEY_DOWN, "Down")
	check(focus() == main.menu.prop_room_button, "R1", "Down x2 reaches Prop Room (%s)" % _name(focus()))
	await key(KEY_ENTER, "Enter")
	check(main.phase == "props" and not main.menu.start_menu.visible and main.prop_view.visible, "R1",
		"Enter opens it: phase %s, menu hidden, room shown" % main.phase)

	print("\n== R2 the A3 room ==")
	var sub: SubViewport = main.prop_view.get_node("SubViewport")
	var room: Node = main.prop_view.room
	check(room != null and room.get_parent() == sub and room.name == "PropRoom", "R2", "prop_room.tscn is inside the SubViewport")
	check(sub.own_world_3d, "R2", "the SubViewport has its own 3D world")
	var names := ["PROP-LANTERN", "PROP-MAKIWARA", "PROP-TAIKO", "Floor", "StonePlinth"]
	var present := names.filter(func(n): return room != null and room.has_node(n))
	check(present.size() == names.size(), "R2", "all present: %s" % [present])
	var cam: Camera3D = main.prop_view.camera()
	check(cam != null and cam.current and sub.get_camera_3d() == cam, "R2", "the room's camera is the SubViewport's current camera")
	var start_pos: Vector3 = cam.position if cam else Vector3.ZERO
	check(start_pos.distance_to(Vector3(0, 1.3, 4.5)) < 0.001, "R2", "it starts at the room's own view (%s)" % [start_pos])

	print("\n== R3 the fight does not step ==")
	var reads: int = main.p2.controller.reads
	for i in 60:
		await physics_frame
	check(main.p1.position.x == p1x and main.p2.position.x == p2x, "R3", "both fighters stay where they were")
	check(main.p2.controller.reads == reads, "R3", "the CPU made no read (%d)" % [main.p2.controller.reads - reads])

	print("\n== R4 orbit ==")
	await hold(KEY_RIGHT, 30, "Right held 30 ticks")
	var a1: float = main.prop_view.angle
	var pos1: Vector3 = cam.position
	check(a1 > 0.4 and a1 < 0.65, "R4", "Right turns the camera: %.3f rad (60 deg/s x 0.5 s = 0.524)" % a1)
	check(absf(Vector2(pos1.x, pos1.z).length() - 4.5) < 0.001 and absf(pos1.y - 1.3) < 0.001, "R4",
		"distance 4.5 and height 1.3 are kept (%.3f, %.3f)" % [Vector2(pos1.x, pos1.z).length(), pos1.y])
	await hold(KEY_LEFT, 30, "Left held 30 ticks")
	check(absf(main.prop_view.angle) < 0.05, "R4", "Left turns it back (%.3f rad)" % main.prop_view.angle)
	check(main.phase == "props", "R4", "orbiting does not leave the room")

	print("\n== R5 Esc back ==")
	await key(KEY_ESCAPE, "Esc")
	check(main.phase == "title" and not main.paused, "R5", "Esc returns to the title, not paused (%s)" % main.phase)
	check(main.prop_view.room == null and not main.prop_view.visible, "R5", "the room is freed and hidden")
	await process_frame
	check(sub.get_child_count() == 0, "R5", "the SubViewport is empty (%d children)" % sub.get_child_count())
	check(main.menu.start_menu.visible and focus() == main.menu.prop_room_button, "R5",
		"start menu shown, Prop Room focused (%s)" % _name(focus()))

	print("\n== R6 a round after the room ==")
	await key(KEY_UP, "Up")
	await key(KEY_UP, "Up")
	await key(KEY_ENTER, "Enter")
	var r0 := -1
	for i in 120:
		await physics_frame
		if main.phase == "fight" and r0 < 0:
			r0 = main.p2.controller.reads
	check(main.phase == "fight" and main.p2.controller.reads > r0, "R6", "the round starts and the CPU reads (%s)" % main.phase)
	main.queue_free()
	await process_frame
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func focus() -> Control:
	return root.gui_get_focus_owner()


func _name(c: Control) -> String:
	return "none" if c == null else String(c.name)


func send(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func key(code: Key, label: String) -> void:
	send(code, true)
	await process_frame
	send(code, false)
	await process_frame
	await process_frame
	print("    INPUT: %s" % label)


func hold(code: Key, ticks: int, label: String) -> void:
	send(code, true)
	var t0 := Engine.get_physics_frames()
	while Engine.get_physics_frames() - t0 < ticks:
		await process_frame
	send(code, false)
	await process_frame
	print("    INPUT: %s" % label)


func check(cond: bool, rule: String, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
	print("%s [%s] %s" % ["PASS" if cond else "FAIL", rule, msg])
