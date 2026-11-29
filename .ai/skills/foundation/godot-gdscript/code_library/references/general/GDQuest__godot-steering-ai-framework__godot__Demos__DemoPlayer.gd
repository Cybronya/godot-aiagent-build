# Source:  https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/DemoPlayer.gd
# Repo:    GDQuest/godot-steering-ai-framework (star 1588) | License: MIT | Collected: 2026-10-26
# Commit:  9d7cf0deff80
extends Node2D


func load_demo(scene_path: String) -> void:
	if not scene_path:
		return

	var demo = load(scene_path)
	if demo:
		add_child(demo.instantiate())


func unload() -> void:
	for node in get_children():
		call_deferred("remove_child", node)
		node.queue_free()
