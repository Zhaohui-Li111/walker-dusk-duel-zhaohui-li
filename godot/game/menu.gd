extends Control
## A10 run 5: the front door (CHANGE-BRIEF.md, A6, A11). Two keyboard menus of Buttons, so each
## control has focus and an accessible name (text drawn with draw_string has neither):
##   StartMenu  Start / Difficulty: <level> / Prop Room / Quit   (title screen; Start focused)
##   PauseMenu  Resume / Quit to Title / Quit             (Esc in a fight; Resume focused)
## Quit is hidden on Web (A11). Arrow keys move focus (ui_up / ui_down), Enter or Space presses.
## This node only shows buttons and emits signals; main.gd decides what each press does.

signal start_pressed
signal difficulty_pressed
signal prop_room_pressed
signal resume_pressed
signal to_title_pressed
signal quit_pressed

@onready var start_menu: VBoxContainer = $StartMenu
@onready var pause_menu: VBoxContainer = $PauseMenu
@onready var start_button: Button = $StartMenu/Start
@onready var difficulty_button: Button = $StartMenu/Difficulty
@onready var prop_room_button: Button = $StartMenu/PropRoom
@onready var start_quit: Button = $StartMenu/Quit
@onready var resume_button: Button = $PauseMenu/Resume
@onready var to_title_button: Button = $PauseMenu/ToTitle
@onready var pause_quit: Button = $PauseMenu/Quit


func _ready() -> void:
	start_button.pressed.connect(func(): start_pressed.emit())
	difficulty_button.pressed.connect(func(): difficulty_pressed.emit())
	prop_room_button.pressed.connect(func(): prop_room_pressed.emit())
	start_quit.pressed.connect(func(): quit_pressed.emit())
	resume_button.pressed.connect(func(): resume_pressed.emit())
	to_title_button.pressed.connect(func(): to_title_pressed.emit())
	pause_quit.pressed.connect(func(): quit_pressed.emit())
	hide_all()


func show_start(level: String, web: bool) -> void:
	set_level(level)
	start_quit.visible = not web
	pause_menu.hide()
	start_menu.show()
	start_button.grab_focus.call_deferred()


func show_pause(web: bool) -> void:
	pause_quit.visible = not web
	start_menu.hide()
	pause_menu.show()
	resume_button.grab_focus.call_deferred()


func hide_all() -> void:
	start_menu.hide()
	pause_menu.hide()


func set_level(level: String) -> void:
	difficulty_button.text = "Difficulty: %s" % level.capitalize()
	difficulty_button.accessibility_name = "Difficulty, %s. Press to change." % level
