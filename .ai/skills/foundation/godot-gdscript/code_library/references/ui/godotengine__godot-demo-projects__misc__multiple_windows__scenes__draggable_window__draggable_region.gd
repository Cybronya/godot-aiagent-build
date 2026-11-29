# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/misc/multiple_windows/scenes/draggable_window/draggable_region.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Area2D


func _input_event(_viewport: Viewport, input_event: InputEvent, _shape_index: int) -> void:
	if input_event is InputEventMouseButton:
		if input_event.pressed:
			get_window().start_drag()
