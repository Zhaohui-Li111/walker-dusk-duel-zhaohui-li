class_name Fighter
extends Node2D
## A greybox fighter for the FSM tutorial: the same rules as Dusk Duel's fighter (walk, crouch,
## jump, block, punch, kick, hurt, K.O.; frame data at 60 ticks/s), drawn as rectangles.
## The arena steps it once per physics tick. A controller (player or CPU) only answers
## read(fighter) -> Intent; it never changes the fighter itself.
##
## Every attack is resolved exactly once, by attack_resolved(result): "hit", "blocked", "whiff"
## or "interrupted".

signal attack_started(fighter: Fighter, kind: String)
signal attack_resolved(fighter: Fighter, kind: String, result: String)

const GROUND_Y := 305.0
const ARENA_LEFT := 24.0
const ARENA_RIGHT := 616.0
const WALK_FORWARD := 90.0     # px/s
const WALK_BACK := 70.0
const JUMP_SPEED := 330.0
const GRAVITY := 900.0
const MAX_HEALTH := 100
const HALF_WIDTH := 11.0
const HEIGHT := 60.0
## Frame data at 60 fps, as in the game.
const ATTACKS := {
	"punch": {"startup": 4, "active": 4, "recovery": 10, "damage": 8},
	"kick": {"startup": 7, "active": 5, "recovery": 16, "damage": 14},
}
## Hitboxes facing right, relative to the feet. The kick reaches 64 px (as Aotake's in the game).
const HITBOXES := {
	"punch": Rect2(28, -52, 27, 10),
	"kick": Rect2(30, -42, 34, 12),
}
const HITSTUN := 18
const BLOCKSTUN := 10
const HIT_PUSH := 120.0
const BLOCK_PUSH := 70.0

@export var color := Color(0.85, 0.3, 0.3)

var controller = null           # anything with read(fighter) -> Intent
var opponent: Fighter
var state := "idle"
var frame := 0                  # ticks spent in the current state
var facing := 1                 # 1 = facing right, -1 = facing left
var velocity := Vector2.ZERO
var health := MAX_HEALTH
var stun := 0
var attack_kind := ""           # attack in progress, "" if none
var attack_done := false


func reset(x: float, face: int) -> void:
	position = Vector2(x, GROUND_Y)
	facing = face
	velocity = Vector2.ZERO
	health = MAX_HEALTH
	stun = 0
	attack_kind = ""
	_set_state("idle")


## One tick of movement and timing. Hits are checked afterwards by check_hit().
func step(delta: float, allow_input := true) -> void:
	var it: Intent = controller.read(self) if (controller and allow_input) else Intent.new()
	frame += 1
	match state:
		"idle", "walk", "crouch":
			_ground_control(it)
		"block":
			if stun > 0:
				stun -= 1
				velocity.x *= 0.85
			else:
				_ground_control(it)
		"punch", "kick":
			velocity.x = 0.0
			var a: Dictionary = ATTACKS[state]
			if not attack_done and frame > a["startup"] + a["active"]:
				_resolve("whiff")
			if frame >= a["startup"] + a["active"] + a["recovery"]:
				attack_kind = ""
				_set_state("idle")
		"hurt":
			stun -= 1
			velocity.x *= 0.85
			if stun <= 0:
				_set_state("idle")
		"ko":
			velocity.x = 0.0
	_move(delta)
	queue_redraw()


func _ground_control(it: Intent) -> void:
	_face_opponent()
	if it.attack != "":
		velocity.x = 0.0
		attack_kind = it.attack
		attack_done = false
		_set_state(it.attack)
		attack_started.emit(self, it.attack)
	elif it.block:
		velocity.x = 0.0
		_set_state("block")
	elif it.jump:
		velocity = Vector2(it.move * WALK_FORWARD, -JUMP_SPEED)
		_set_state("jump")
	elif it.crouch:
		velocity.x = 0.0
		_set_state("crouch")
	elif absf(it.move) > 0.1:
		var forward := signf(it.move) == float(facing)
		velocity.x = signf(it.move) * (WALK_FORWARD if forward else WALK_BACK)
		_set_state("walk")
	else:
		velocity.x = 0.0
		_set_state("idle")


func _move(delta: float) -> void:
	if state == "jump":
		velocity.y += GRAVITY * delta
		position += velocity * delta
		if position.y >= GROUND_Y:
			position.y = GROUND_Y
			velocity = Vector2.ZERO
			_set_state("idle")
	else:
		position.x += velocity.x * delta
	position.x = clampf(position.x, ARENA_LEFT, ARENA_RIGHT)


## Called by the arena after both fighters have stepped. Returns "hit", "blocked" or "".
func check_hit() -> String:
	if attack_kind == "" or attack_done or state != attack_kind:
		return ""
	var a: Dictionary = ATTACKS[attack_kind]
	if frame <= a["startup"] or frame > a["startup"] + a["active"]:
		return ""
	var hb := hitbox()
	if not hb.intersects(opponent.hurtbox()):
		return ""
	var blocked := opponent.receive_hit(self, a["damage"])
	var result := "blocked" if blocked else "hit"
	_resolve(result)
	return result


## Returns true if the hit was blocked.
func receive_hit(attacker: Fighter, damage: int) -> bool:
	var away := -1.0 if attacker.position.x > position.x else 1.0
	var facing_attacker := (attacker.position.x - position.x) * facing > 0.0
	if state == "block" and facing_attacker:
		stun = BLOCKSTUN
		frame = 0
		velocity.x = away * BLOCK_PUSH
		return true
	if attack_kind != "" and not attack_done:
		_resolve("interrupted")
	attack_kind = ""
	health = maxi(health - damage, 0)
	if state == "jump":
		position.y = GROUND_Y
	if health == 0:
		velocity = Vector2.ZERO
		_set_state("ko")
	else:
		stun = HITSTUN
		velocity = Vector2(away * HIT_PUSH, 0.0)
		state = ""
		_set_state("hurt")
		_face_opponent()
	queue_redraw()
	return false


func is_grounded() -> bool:
	return state != "jump"


func is_attacking() -> bool:
	return attack_kind != ""


func hurtbox() -> Rect2:
	return Rect2(position + Vector2(-HALF_WIDTH, -HEIGHT), Vector2(HALF_WIDTH * 2.0, HEIGHT))


func hitbox() -> Rect2:
	var r: Rect2 = HITBOXES[attack_kind]
	if facing < 0:
		r = Rect2(-r.end.x, r.position.y, r.size.x, r.size.y)
	return Rect2(r.position + position, r.size)


func body_half_width() -> float:
	return HALF_WIDTH


## Horizontal reach of an attack from this fighter's origin.
func reach(kind: String) -> float:
	return HITBOXES[kind].end.x if HITBOXES.has(kind) else 0.0


func _resolve(result: String) -> void:
	attack_done = true
	attack_resolved.emit(self, attack_kind, result)


func _face_opponent() -> void:
	if opponent and absf(opponent.position.x - position.x) > 1.0:
		facing = 1 if opponent.position.x > position.x else -1


func _set_state(s: String) -> void:
	if s == state:
		return
	state = s
	frame = 0


func _draw() -> void:
	var body := color
	if state == "hurt":
		body = Color.WHITE
	if state == "ko":
		draw_rect(Rect2(-HEIGHT / 2.0, -HALF_WIDTH * 2.0, HEIGHT, HALF_WIDTH * 2.0), body.darkened(0.4))
		return
	var h := HEIGHT * (0.6 if state == "crouch" else 1.0)
	draw_rect(Rect2(-HALF_WIDTH, -h, HALF_WIDTH * 2.0, h), body)
	draw_rect(Rect2(facing * 4.0 - 3.0, -h + 6.0, 6.0, 6.0), Color.BLACK)   # eye: which way it faces
	if state == "block":
		draw_rect(Rect2(facing * (HALF_WIDTH + 2.0) - 2.0, -h, 4.0, h), Color(0.9, 0.9, 1.0))
	if attack_kind != "" and state == attack_kind:
		var a: Dictionary = ATTACKS[attack_kind]
		var active: bool = frame > a["startup"] and frame <= a["startup"] + a["active"]
		var r: Rect2 = HITBOXES[attack_kind]
		if facing < 0:
			r = Rect2(-r.end.x, r.position.y, r.size.x, r.size.y)
		draw_rect(r, Color(1.0, 0.9, 0.2) if active else body.lightened(0.3))
