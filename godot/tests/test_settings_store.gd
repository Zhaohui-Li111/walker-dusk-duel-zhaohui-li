extends SceneTree
## A10 run 4: the settings file (CHANGE-BRIEF.md, "Save rules", A13; Zhaohui's predicted failures
## A3). Run from the repo root:
##   scripts/run-test.sh test_settings_store.gd 60
## Every file this test writes is in a scratch folder under %TEMP% (printed), never in user://.
## Reads only: the files' bytes on disk, SettingsStore.status / warning, AudioServer bus mute flags,
## main.difficulty, main.hud.notice. Writes, each printed: scratch files; main.use_settings(path)
## (the injection point); key events M / N through Input.parse_input_event.
##
## Checks:
##   T1  round trip: save then load gives the same values; no .tmp left; a second save replaces it
##   T2  missing file: defaults, no warning, no file created by loading
##   T3  corrupt (not JSON / wrong types / unknown level): defaults, a warning, bytes unchanged,
##       and nothing live changes (no bus muted, difficulty normal); after a toggle a valid file
##       replaces it
##   T4  newer version (2) with otherwise broken fields: reported as "newer", not "corrupt"
##       (version is read first); after M and N the bytes are unchanged
##   T5  unwritable (the save folder is a file): a warning on the HUD, the toggle still applies, the
##       fight still runs
##   T6  write failure leaves the old file whole (<path>.tmp is a folder)
##   T7  through the real game: M in a main with a path writes the file; a fresh main on that path
##       starts muted with the saved level
##   T8  test mode: a main with no path (as every other test) writes nothing on M / N; the real
##       user://settings.json is the same before and after (bytes, or absent)

var checks := 0
var failures := 0
var scratch := ""
var real_settings := ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	scratch = OS.get_environment("TEMP").replace("\\", "/") + "/a10_settings_test_%d" % OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(scratch)
	real_settings = ProjectSettings.globalize_path("user://settings.json")
	print("A10 settings: Godot %s; scratch folder %s" % [Engine.get_version_info().string, scratch])
	print("    real user://settings.json is %s (%s)" % [real_settings,
		"present" if FileAccess.file_exists(real_settings) else "absent"])
	var real_before := _bytes(real_settings)
	_reset_buses()

	await t1_round_trip()
	await t2_missing()
	await t3_corrupt()
	await t4_newer()
	await t5_unwritable()
	await t6_write_failure()
	await t7_game_round_trip()
	await t8_test_mode(real_before)
	_reset_buses()
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func t1_round_trip() -> void:
	print("\n== T1 round trip ==")
	var p := scratch + "/t1.json"
	var s := SettingsStore.new(p)
	var v := {"music_muted": true, "effects_muted": false, "difficulty": "hard"}
	check(s.save_settings(v), "T1", "save returns true")
	var got := SettingsStore.new(p).load_settings()
	check(got["music_muted"] == true and got["effects_muted"] == false and got["difficulty"] == "hard",
		"T1", "load gives the saved values (%s)" % [got])
	check(not FileAccess.file_exists(p + ".tmp"), "T1", "no .tmp file is left")
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	check(typeof(data) == TYPE_DICTIONARY and data.get("version") == 1.0, "T1", "the file carries version 1")
	s.save_settings({"music_muted": false, "effects_muted": true, "difficulty": "easy"})
	var got2 := SettingsStore.new(p).load_settings()
	check(got2["effects_muted"] == true and got2["difficulty"] == "easy", "T1",
		"a second save replaces the first (rename over an existing file): %s" % [got2])


func t2_missing() -> void:
	print("\n== T2 missing file ==")
	var p := scratch + "/t2.json"
	var s := SettingsStore.new(p)
	var got := s.load_settings()
	check(s.status == "missing" and s.warning == "" and got == SettingsStore.DEFAULTS, "T2",
		"defaults, status missing, no warning (got %s, '%s')" % [s.status, s.warning])
	check(not FileAccess.file_exists(p), "T2", "loading created no file")


func t3_corrupt() -> void:
	print("\n== T3 corrupt files ==")
	var cases := {
		"not JSON": "{ this is not json",
		"wrong type": '{"version": 1, "music_muted": "yes", "effects_muted": false, "difficulty": "normal"}',
		"unknown level": '{"version": 1, "music_muted": true, "effects_muted": true, "difficulty": "brutal"}',
		"no version": '{"music_muted": true, "effects_muted": true, "difficulty": "hard"}',
	}
	for name in cases:
		var p := scratch + "/t3_%s.json" % name.replace(" ", "_")
		_write(p, cases[name])
		var before := _bytes(p)
		var m := await _main_with(p)
		check(m.settings.status == "corrupt" and m.settings.warning != "", "T3",
			"%s: status corrupt with a warning ('%s')" % [name, m.settings.warning])
		check(not _muted("Music") and not _muted("SFX") and m.difficulty == "normal", "T3",
			"%s: nothing live changed (buses unmuted, difficulty normal)" % name)
		check(m.hud.notice != "", "T3", "%s: the warning is shown on the HUD" % name)
		check(_bytes(p) == before, "T3", "%s: the file is not overwritten by loading" % name)
		if name == "unknown level":
			_key(KEY_M)
			await process_frame
			var fixed := SettingsStore.new(p)
			var v := fixed.load_settings()
			check(fixed.status == "ok" and v["music_muted"] == true, "T3",
				"%s: after the player presses M, a valid file replaces it (%s)" % [name, fixed.status])
		await _free(m)


func t4_newer() -> void:
	print("\n== T4 newer version ==")
	var p := scratch + "/t4.json"
	_write(p, '{"version": 2, "music_muted": "loud", "difficulty": 7, "extra": [1, 2]}')
	var before := _bytes(p)
	var m := await _main_with(p)
	check(m.settings.status == "newer", "T4",
		"a version-2 file with broken fields is reported newer, not corrupt (got %s): version read first" % m.settings.status)
	check(not _muted("Music") and m.difficulty == "normal", "T4", "defaults are used")
	_key(KEY_M)
	_key(KEY_N)
	await process_frame
	check(_bytes(p) == before, "T4", "after M and N the newer file's bytes are unchanged")
	check(_muted("Music") and _muted("SFX"), "T4", "the toggles still apply in this session")
	check(m.hud.notice != "", "T4", "the player is told it was not saved ('%s')" % m.hud.notice)
	await _free(m)


func t5_unwritable() -> void:
	print("\n== T5 unwritable folder ==")
	var blocker := scratch + "/t5_blocker"
	_write(blocker, "a file where the folder should be")
	var p := blocker + "/settings.json"
	var m := await _main_with(p)
	check(m.settings.status == "missing", "T5", "loading from an unreachable folder gives defaults (%s)" % m.settings.status)
	_key(KEY_M)
	await process_frame
	check(_muted("Music"), "T5", "the toggle still applies")
	check(m.hud.notice.begins_with("settings not saved"), "T5", "the HUD says so ('%s')" % m.hud.notice)
	m.start_fight_now()
	var r0: int = m.p2.controller.reads
	for i in 30:
		await physics_frame
	check(m.phase == "fight" and m.p2.controller.reads > r0, "T5", "the fight still runs (%d CPU reads)" % [m.p2.controller.reads - r0])
	await _free(m)


func t6_write_failure() -> void:
	print("\n== T6 a failed write leaves the old file whole ==")
	var p := scratch + "/t6.json"
	var s := SettingsStore.new(p)
	s.save_settings({"music_muted": true, "effects_muted": true, "difficulty": "hard"})
	var before := _bytes(p)
	DirAccess.make_dir_recursive_absolute(p + ".tmp")
	var ok := s.save_settings({"music_muted": false, "effects_muted": false, "difficulty": "easy"})
	check(not ok and s.warning != "", "T6", "the save reports failure ('%s')" % s.warning)
	check(_bytes(p) == before, "T6", "the old file's bytes are unchanged")
	DirAccess.remove_absolute(p + ".tmp")


func t7_game_round_trip() -> void:
	print("\n== T7 through the real game ==")
	var p := scratch + "/t7.json"
	var m := await _main_with(p)
	m.difficulty = "easy"
	print("    SETUP: main.difficulty = easy (the menu's job from run 5)")
	_key(KEY_M)
	await process_frame
	check(FileAccess.file_exists(p), "T7", "pressing M wrote the file")
	await _free(m)
	_reset_buses()
	var m2 := await _main_with(p)
	check(_muted("Music") and not _muted("SFX") and m2.difficulty == "easy", "T7",
		"a fresh main on that path starts with music muted, effects on, level easy")
	m2.start_fight_now()
	check(m2.p2.controller.level == "easy", "T7", "and the round's CPU is easy (%s)" % m2.p2.controller.level)
	await _free(m2)


func t8_test_mode(real_before: PackedByteArray) -> void:
	print("\n== T8 test mode writes nothing ==")
	var m: Node = load("res://game/main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	await process_frame
	check(m.settings.path == "", "T8", "a main added by a test has no settings path")
	_key(KEY_M)
	_key(KEY_N)
	await process_frame
	check(_bytes(real_settings) == real_before, "T8", "the real user://settings.json is unchanged (%s)" % [
		"absent" if real_before.is_empty() else "%d bytes" % real_before.size()])
	await _free(m)


# --- helpers ------------------------------------------------------------------------------------

func _main_with(p: String) -> Node:
	_reset_buses()
	var m: Node = load("res://game/main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	m.use_settings(p)
	print("    HARNESS: main.use_settings(%s)" % p.get_file())
	return m


func _free(m: Node) -> void:
	m.queue_free()
	await process_frame


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _muted(bus: String) -> bool:
	return AudioServer.is_bus_mute(AudioServer.get_bus_index(bus))


func _reset_buses() -> void:
	for bus in ["Music", "SFX"]:
		AudioServer.set_bus_mute(AudioServer.get_bus_index(bus), false)


func _write(p: String, text: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _bytes(p: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(p) if FileAccess.file_exists(p) else PackedByteArray()


func check(cond: bool, rule: String, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
	print("%s [%s] %s" % ["PASS" if cond else "FAIL", rule, msg])
