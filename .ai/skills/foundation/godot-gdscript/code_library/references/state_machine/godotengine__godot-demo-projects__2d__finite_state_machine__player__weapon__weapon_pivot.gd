# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/finite_state_machine/player/weapon/weapon_pivot.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Marker2D

var z_index_start := 0

func _ready() -> void:
	owner.direction_changed.connect(_on_Parent_direction_changed)
	z_index_start = z_index


func _on_Parent_direction_changed(direction: Vector2) -> void:
	rotation = direction.angle()
	match direction:
		Vector2.UP:
			z_index = z_index_start - 1
		_:
			z_index = z_index_start
