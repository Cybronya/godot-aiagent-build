# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/panels/preview_3d/preview_light.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends Area3D

func _on_Light_input_event(camera, event, click_position, click_normal, shape_idx) -> void:
	print(event)
