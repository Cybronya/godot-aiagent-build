# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/panels/preview_3d/preview_3d_ui.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends HBoxContainer

@export var target : NodePath = ".."
var target_node

func _ready() -> void:
	target_node = get_node(target)

	$Model.icon = get_theme_icon("model", "MM_Icons")
	$Environment.icon = get_theme_icon("environment", "MM_Icons")
