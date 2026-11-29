# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/gui/msdf_font/sdf_font_demo.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Control

func _input(input_event: InputEvent) -> void:
	if input_event.is_action_pressed(&"toggle_msdf_font"):
		if %FontLabel.get_theme_font(&"font").multichannel_signed_distance_field:
			%FontLabel.add_theme_font_override(&"font", preload("res://montserrat_semibold.ttf"))
		else:
			%FontLabel.add_theme_font_override(&"font", preload("res://montserrat_semibold_msdf.ttf"))

		update_label()


func update_label() -> void:
	%FontMode.text = "Font rendering: %s" % (
			"MSDF" if %FontLabel.get_theme_font(&"font").multichannel_signed_distance_field else "Traditional"
		)


func _on_outline_size_value_changed(value: float) -> void:
	%FontLabel.add_theme_constant_override(&"outline_size", int(value))
	%Value.text = str(int(value))
