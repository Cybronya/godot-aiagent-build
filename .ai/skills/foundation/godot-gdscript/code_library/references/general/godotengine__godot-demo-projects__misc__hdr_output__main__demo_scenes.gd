# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/misc/hdr_output/main/demo_scenes.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Node

@export var scenes: Array[Control]


func _ready() -> void:
	_on_demo_scene_item_selected(0)


func _on_demo_scene_item_selected(index: int) -> void:
	for i in range(scenes.size()):
		scenes[i].visible = i == index
