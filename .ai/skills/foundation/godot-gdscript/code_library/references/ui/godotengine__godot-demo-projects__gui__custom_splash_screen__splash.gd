# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/gui/custom_splash_screen/splash.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Control


func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	# Use `load()` instead of `preload()` to avoid delaying the splash screen's appearance.
	get_tree().change_scene_to_packed(load("res://main.tscn"))
