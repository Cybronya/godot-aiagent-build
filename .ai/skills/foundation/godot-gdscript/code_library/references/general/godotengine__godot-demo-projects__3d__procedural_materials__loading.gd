# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/procedural_materials/loading.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
# This acts as a staging scene shown until the main scene is fully loaded.
extends Control


func _ready() -> void:
	for i in 2:
		# Wait 2 frames before starting to change to the main scene,
		# so that the loading text can be shown instead of the splash screen.
		await get_tree().process_frame

	# Do not use `preload()` to avoid incurring the loading time before the
	# loading text can be shown.
	get_tree().change_scene_to_packed(load("res://test.tscn"))
