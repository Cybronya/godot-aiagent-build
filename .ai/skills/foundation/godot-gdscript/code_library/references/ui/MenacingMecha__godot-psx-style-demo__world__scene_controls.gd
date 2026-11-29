# Source:  https://github.com/MenacingMecha/godot-psx-style-demo/blob/91bd24988f70/world/scene_controls.gd
# Repo:    MenacingMecha/godot-psx-style-demo (star 741) | License: MIT | Collected: 2026-10-31
# Commit:  91bd24988f70
extends Node

signal pause
signal reset

const PAUSE_ACTION := "ui_accept"
const RESET_ACTION := "reset_camera_position"

var _is_paused := false :
	set (value):
		_is_paused = value
		emit_signal("pause", !value)

@onready var _viewport := get_viewport()


func _ready():
	for node in get_tree().get_nodes_in_group("can_pause"):
		pause.connect(node.set_process.bind())

	for node in get_tree().get_nodes_in_group("can_restart"):
		assert(node.has_method("restart"))
		reset.connect(node.restart.bind())


func _unhandled_input(event: InputEvent):
	if event.is_action_pressed(PAUSE_ACTION):
		self._is_paused = !self._is_paused

	elif event.is_action_pressed(RESET_ACTION):
		emit_signal("reset")

	self._viewport.set_input_as_handled()

