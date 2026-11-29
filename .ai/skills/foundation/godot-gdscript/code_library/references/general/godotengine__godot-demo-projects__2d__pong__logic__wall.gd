# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/pong/logic/wall.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Area2D

func _on_wall_area_entered(area: Area2D) -> void:
	if area.name == "Ball":
		# Ball went out of bounds, reset.
		area.reset()
