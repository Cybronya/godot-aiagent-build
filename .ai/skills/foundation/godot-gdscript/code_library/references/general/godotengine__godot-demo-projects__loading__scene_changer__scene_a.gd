# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/loading/scene_changer/scene_a.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Panel

func _on_goto_scene_pressed() -> void:
	# Change the scene to the one located at the given path.
	get_tree().change_scene_to_file("res://scene_b.tscn")
