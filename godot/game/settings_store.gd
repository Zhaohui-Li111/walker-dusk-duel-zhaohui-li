class_name SettingsStore
extends RefCounted
## A10 persistence (CHANGE-BRIEF.md, "Save rules", Revisions 2-3, A13): music mute, effects mute
## and the CPU level survive a restart. Rules, written before this code:
##   - the path is injectable; an empty path reads and writes nothing (tests, unless they set one)
##   - format: {"version": 1, "music_muted": bool, "effects_muted": bool,
##              "difficulty": "easy" | "normal" | "hard"}
##   - `version` is read before any other field; a newer version is never overwritten
##   - the whole file is validated before anything live changes (load() returns values only)
##   - every failure warns and the game stays playable
##   - a save writes <path>.tmp, then renames it over <path>
##
## Status after load(): "off" (no path), "missing", "ok", "corrupt", "newer".
## After a "corrupt" load the file is left alone until the player changes a setting; after a
## "newer" load it is never written in this session.

const VERSION := 1
const LEVELS := ["easy", "normal", "hard"]
const DEFAULTS := {"version": VERSION, "music_muted": false, "effects_muted": false, "difficulty": "normal"}

var path := ""
var status := "off"
var warning := ""            # the last warning, for the HUD; "" when none
var _locked := false         # a newer-version file: never written


func _init(p := "") -> void:
	path = p


## Reads and validates the file. Returns the values to apply (defaults on any failure).
func load_settings() -> Dictionary:
	warning = ""
	_locked = false
	if path == "":
		status = "off"
		return DEFAULTS.duplicate()
	if not FileAccess.file_exists(path):
		status = "missing"
		return DEFAULTS.duplicate()
	var text := FileAccess.get_file_as_string(path)
	if text == "" and FileAccess.get_open_error() != OK:
		return _fail("corrupt", "settings file unreadable (%s); using defaults" % error_string(FileAccess.get_open_error()))
	var data: Variant = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		return _fail("corrupt", "settings file is not a JSON object; using defaults")
	# version first, before any other field
	var v: Variant = data.get("version")
	if typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT:
		return _fail("corrupt", "settings file has no numeric version; using defaults")
	if float(v) != floorf(float(v)):
		return _fail("corrupt", "settings version %s is not a whole number; using defaults" % [v])
	if int(v) > VERSION:
		_locked = true
		return _fail("newer", "settings file is version %d (this game reads %d); using defaults, file kept" % [int(v), VERSION])
	if int(v) < 1:
		return _fail("corrupt", "settings version %d is not valid; using defaults" % int(v))
	for key in ["music_muted", "effects_muted"]:
		if typeof(data.get(key)) != TYPE_BOOL:
			return _fail("corrupt", "settings field %s is missing or not true/false; using defaults" % key)
	if typeof(data.get("difficulty")) != TYPE_STRING or not LEVELS.has(data["difficulty"]):
		return _fail("corrupt", "settings difficulty %s is not easy/normal/hard; using defaults" % [data.get("difficulty")])
	status = "ok"
	return {"version": VERSION, "music_muted": data["music_muted"], "effects_muted": data["effects_muted"],
			"difficulty": data["difficulty"]}


## Writes the values: <path>.tmp first, then renamed over <path>. Returns true if saved.
func save_settings(values: Dictionary) -> bool:
	warning = ""
	if path == "":
		return false
	if _locked:
		return _warn("settings not saved: the file is a newer version and is kept as it is")
	var out := {"version": VERSION, "music_muted": bool(values["music_muted"]),
			"effects_muted": bool(values["effects_muted"]), "difficulty": String(values["difficulty"])}
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return _warn("settings not saved (%s)" % error_string(FileAccess.get_open_error()))
	f.store_string(JSON.stringify(out, "  ") + "\n")
	f.close()
	var err := DirAccess.rename_absolute(tmp, path)
	if err != OK:
		DirAccess.remove_absolute(tmp)
		return _warn("settings not saved: rename failed (%s)" % error_string(err))
	status = "ok"
	return true


func _fail(s: String, msg: String) -> Dictionary:
	status = s
	_warn(msg)
	return DEFAULTS.duplicate()


func _warn(msg: String) -> bool:
	warning = msg
	push_warning("SettingsStore: " + msg)
	return false
