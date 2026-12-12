extends Node2D
## The tutorial's arena: two greybox fighters, stepped once per physics tick, as in Dusk Duel's
## main.gd. P1 is the player (keyboard); P2 is the CPU, a CpuFsm (ai/cpu_fsm.gd) or, with
## use_if_else, the old if/elif CPU (ai/cpu_if_else.gd) to compare against.
## Each scenario scene sets the exports: where the fighters start and P2's health.
## Keys: A/D move, W jump, S crouch, J punch, K kick, L block, F2 AI debug view,
## R restart, 1 / 2 / 3 load the three scenarios.

signal round_over(winner: Fighter)

const HITSTOP_TICKS := 4
const SCENES := ["res://scenes/far_opening.tscn", "res://scenes/close_exchange.tscn",
		"res://scenes/low_health.tscn"]

@export var scenario_name := "far opening"
@export var p1_x := 220.0
@export var p2_x := 420.0
@export var p2_health := 100
@export var cpu_seed := 7271
@export var use_if_else := false

@onready var p1: Fighter = $P1
@onready var p2: Fighter = $P2

var phase := "fight"            # "fight", then "ko"
var hitstop := 0
var ticks := 0


func _ready() -> void:
	p1.opponent = p2
	p2.opponent = p1
	p1.reset(p1_x, 1)
	p2.reset(p2_x, -1)
	p2.health = p2_health
	p1.controller = PlayerController.new()
	p2.controller = CpuIfElse.new(cpu_seed) if use_if_else else CpuFsm.new(cpu_seed)


func _physics_process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	ticks += 1
	queue_redraw()
	if hitstop > 0:
		hitstop -= 1
		return
	var allow := phase == "fight"
	p1.step(delta, allow)
	p2.step(delta, allow)
	if phase == "fight":
		for f in [p1, p2]:
			if f.check_hit() == "hit":
				hitstop = HITSTOP_TICKS
	_separate()
	if phase == "fight" and (p1.state == "ko" or p2.state == "ko"):
		phase = "ko"
		round_over.emit(p2 if p1.state == "ko" else p1)


func _separate() -> void:
	if not (p1.is_grounded() and p2.is_grounded()) or p1.state == "ko" or p2.state == "ko":
		return
	var min_gap := p1.body_half_width() + p2.body_half_width()
	var dx := p2.position.x - p1.position.x
	if absf(dx) >= min_gap:
		return
	var push := (min_gap - absf(dx)) / 2.0
	var dir := signf(dx) if dx != 0.0 else 1.0
	p1.position.x = clampf(p1.position.x - dir * push, Fighter.ARENA_LEFT, Fighter.ARENA_RIGHT)
	p2.position.x = clampf(p2.position.x + dir * push, Fighter.ARENA_LEFT, Fighter.ARENA_RIGHT)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
	for i in SCENES.size():
		if event.is_action_pressed("scenario_%d" % (i + 1)):
			get_tree().change_scene_to_file(SCENES[i])


func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_line(Vector2(0, Fighter.GROUND_Y), Vector2(640, Fighter.GROUND_Y), Color(0.6, 0.6, 0.6), 1.0)
	draw_string(font, Vector2(12, 20), "P1 (you)  %d HP" % p1.health, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, p1.color)
	draw_string(font, Vector2(460, 20), "P2 (%s)  %d HP" % ["if/elif" if use_if_else else "FSM", p2.health],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, p2.color)
	draw_string(font, Vector2(12, 38), "scenario: %s%s" % [scenario_name, "   K.O.  (R restart)" if phase == "ko" else ""],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.85, 0.85, 0.85))
	draw_string(font, Vector2(12, 350), "A/D move  W jump  S crouch  J punch  K kick  L block   F2 AI view   R restart   1/2/3 scenario",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.7, 0.7, 0.7))
