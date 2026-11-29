# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/viewport/dynamic_split_screen/wall_coloring.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
@tool
extends Node3D
## Sets a random color to all objects in the "walls" group.
## To use, attach this script to the "Walls" node.


func _ready() -> void:
	var walls := get_tree().get_nodes_in_group(&"walls")
	for wall in walls:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(randf(), randf(), randf())

		wall.material_override = material
