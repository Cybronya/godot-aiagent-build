# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/darken.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends ColorRect

func _ready():
	_set_color_from_theme()
	_on_resized()

func _on_resized():
	pass
	#material.set_shader_parameter("widget_size", size)

func _set_color_from_theme() -> void:
	var current_theme : Theme = mm_globals.main_window.theme
	color = current_theme.get_stylebox("panel", "Panel").bg_color
	color.a = 0.80

func _notification(what : int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		_set_color_from_theme()
