# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/misc/2.5d/assets/ui/control_hints.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Control


func _input(input_event: InputEvent) -> void:
	if input_event.is_action_pressed(&"toggle_control_hints"):
		visible = not visible
