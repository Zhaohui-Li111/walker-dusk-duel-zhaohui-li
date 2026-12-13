extends Node2D
## A9 debug view of the CPU FSM, toggled by the "debug_ai" action (F2, game/controls.gd). Off at
## start. For every fighter driven by a CpuFsm it shows, above that fighter:
##   - the current state and the rule that chose it ("APPROACH  3 far")
##   - ticks to the next decision, kick cooldown, and "LOW HP" below 25 %
##   - the distance lines on the ground on both sides: RETREAT_LINE (30 px), APPROACH_LINE (90 px)
##     and FAR (150 px),
##     and a line to the opponent coloured by the band it is in
## Presentation only: it reads the fighters and their FSM and writes nothing on them. The text is
## worked out on the physics tick, after main has stepped (priority 1000), so a headless test can
## read `lines` without anything being drawn.

const COLOR_NEAR := Color(1.0, 0.35, 0.3)
const COLOR_BUFFER := Color(1.0, 0.6, 0.85)
const COLOR_MIDDLE := Color(1.0, 0.8, 0.3)
const COLOR_FAR := Color(0.45, 0.75, 1.0)
const TEXT_Y := -96.0
const FONT_SIZE := 9

var lines := {}            # fighter name -> Array of text lines shown above it (empty when hidden)
var _fighters: Array[Fighter] = []


func _ready() -> void:
	visible = false
	process_physics_priority = 1000
	var main := get_parent()
	_fighters = [main.get_node("P1") as Fighter, main.get_node("P2") as Fighter]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_ai"):
		visible = not visible
		print("ai_debug: %s" % ("on" if visible else "off"))
		_refresh()


func _physics_process(_delta: float) -> void:
	_refresh()


## The FSM behind a fighter's controller, or null. A test may wrap the FSM (its `fsm` property).
static func fsm_of(f: Fighter) -> CpuFsm:
	var c: Variant = f.controller
	if c is CpuFsm:
		return c
	if c != null and "fsm" in c and c.fsm is CpuFsm:
		return c.fsm
	return null


func _refresh() -> void:
	lines.clear()
	if visible:
		for f in _fighters:
			var fsm := fsm_of(f)
			if fsm == null:
				continue
			var low: bool = f.health < Fighter.MAX_HEALTH * CpuFsm.LOW_HEALTH
			lines[f.name] = [
				"%s  %s" % [CpuFsm.state_name(fsm.state), fsm.reason],
				"next %d  cd %d%s" % [maxi(fsm.ticks_to_decision, 0), fsm.cooldown, "  LOW HP" if low else ""],
			]
	queue_redraw()


func _draw() -> void:
	if not visible:
		return
	var font := ThemeDB.fallback_font
	for f in _fighters:
		if not lines.has(f.name):
			continue
		var x: float = f.position.x
		var y: float = f.position.y
		for side in [-1.0, 1.0]:
			draw_line(Vector2(x + side * CpuFsm.RETREAT_LINE, y - 30), Vector2(x + side * CpuFsm.RETREAT_LINE, y + 4), COLOR_NEAR, 1.0)
			draw_line(Vector2(x + side * CpuFsm.APPROACH_LINE, y - 30), Vector2(x + side * CpuFsm.APPROACH_LINE, y + 4), COLOR_MIDDLE, 1.0)
			draw_line(Vector2(x + side * CpuFsm.FAR, y - 30), Vector2(x + side * CpuFsm.FAR, y + 4), COLOR_FAR, 1.0)
		var ox: float = f.opponent.position.x
		var dist := absf(ox - x)
		var band := COLOR_NEAR if dist < CpuFsm.RETREAT_LINE else (COLOR_BUFFER if dist <= CpuFsm.APPROACH_LINE \
				else (COLOR_MIDDLE if dist <= CpuFsm.FAR else COLOR_FAR))
		draw_line(Vector2(x, y + 2), Vector2(ox, y + 2), band, 1.0)
		var text: Array = lines[f.name]
		for i in text.size():
			var pos := Vector2(x - 40, y + TEXT_Y + i * (FONT_SIZE + 2))
			draw_string(font, pos + Vector2(1, 1), text[i], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color.BLACK)
			draw_string(font, pos, text[i], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color.WHITE)
