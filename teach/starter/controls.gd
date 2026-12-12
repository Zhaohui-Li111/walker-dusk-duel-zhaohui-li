extends Node
## Registers the input actions in code so the bindings are readable in one place (as in Dusk Duel).

const BINDINGS := {
	"p1_left": [KEY_A, KEY_LEFT],
	"p1_right": [KEY_D, KEY_RIGHT],
	"p1_jump": [KEY_W, KEY_UP],
	"p1_crouch": [KEY_S, KEY_DOWN],
	"p1_punch": [KEY_J],
	"p1_kick": [KEY_K],
	"p1_block": [KEY_L],
	"debug_ai": [KEY_F2],
	"restart": [KEY_R],
	"scenario_1": [KEY_1],
	"scenario_2": [KEY_2],
	"scenario_3": [KEY_3],
}


func _ready() -> void:
	for action in BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.3)
		for code in BINDINGS[action]:
			var key := InputEventKey.new()
			key.physical_keycode = code
			InputMap.action_add_event(action, key)
