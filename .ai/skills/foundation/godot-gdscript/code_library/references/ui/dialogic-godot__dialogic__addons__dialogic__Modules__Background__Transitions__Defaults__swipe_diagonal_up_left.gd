# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Modules/Background/Transitions/Defaults/swipe_diagonal_up_left.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
extends "res://addons/dialogic/Modules/Background/Transitions/simple_swipe_transitions.gd"

func _fade() -> void:
	var shader := setup_swipe_shader()
	var texture: GradientTexture2D = shader.get_shader_parameter('wipe_texture')
	texture.fill_from = Vector2.DOWN
	texture.fill_to = Vector2.RIGHT
	tween_shader_progress()
