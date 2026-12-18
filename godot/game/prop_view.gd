extends SubViewportContainer
## A10 run 6 (CHANGE-BRIEF.md, A7 option a; Zhaohui's choice "View + orbit camera"): the A3 prop
## room, opened from the start menu. The room scene (props3d/prop_room.tscn) is instanced into
## this container's SubViewport, which has its own 3D world, only while it is shown, and freed
## on close. The scene is not changed; this script is the one writer of the room's Camera while
## it is open: it orbits the camera around the props (A/D or Left/Right, the player's move keys).

const ROOM := "res://props3d/prop_room.tscn"
const RADIUS := 4.5                       # the room's own camera distance (z 4.5)
const HEIGHT := 1.3                       # and height
const TARGET := Vector3(0.0, 0.70, 0.0)   # where the room's own camera looks (7.6 degrees down)
const SPEED := deg_to_rad(60.0)           # per second while a move key is held

var angle := 0.0                          # radians around the y axis; 0 = the room's own view
var room: Node3D = null

@onready var sub: SubViewport = $SubViewport


func _ready() -> void:
	hide()


func open() -> void:
	if room == null:
		room = load(ROOM).instantiate()
		sub.add_child(room)
	angle = 0.0
	_place()
	show()


func close() -> void:
	if room != null:
		room.queue_free()
		room = null
	hide()


func is_open() -> bool:
	return room != null


func camera() -> Camera3D:
	return room.get_node("Camera") as Camera3D if room != null else null


func _physics_process(delta: float) -> void:
	if room == null:
		return
	var dir := Input.get_axis("p1_left", "p1_right")
	if dir != 0.0:
		angle = wrapf(angle + dir * SPEED * delta, -PI, PI)
		_place()


func _place() -> void:
	var cam := camera()
	cam.position = Vector3(sin(angle) * RADIUS, HEIGHT, cos(angle) * RADIUS)
	cam.look_at(TARGET)
