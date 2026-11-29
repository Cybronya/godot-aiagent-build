# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Modules/Background/Transitions/Defaults/simple_fade.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
extends DialogicBackgroundTransition


func _fade() -> void:
	var shader := set_shader()
	shader.set_shader_parameter("wipe_texture", load(this_folder.path_join("simple_fade.tres")))

	shader.set_shader_parameter("feather", 1)

	shader.set_shader_parameter("previous_background", prev_texture)
	shader.set_shader_parameter("next_background", next_texture)

	tween_shader_progress()
