# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/windows/node_editor/parameter_boolean.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends HBoxContainer


func get_model_data() -> Dictionary:
	return {
		default = $Default.button_pressed,
	}

func set_model_data(data) -> void:
	if data.has("default"):
		$Default.button_pressed = data.default
