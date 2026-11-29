# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/networking/multiplayer_bomber/player_spawner.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends MultiplayerSpawner

func _ready() -> void:
	set_spawn_function(spawn_player)


func spawn_player(data: Array) -> CharacterBody2D:
	if data.size() != 2 or typeof(data[0]) != TYPE_VECTOR2 or typeof(data[1]) != TYPE_INT:
		push_error("Invalid MultiplayerSpawner spawn parameter. The parameter must be an array with 2 elements, where index 0 is the Vector2 spawn position and index 1 is the spawn point index.")
		return null
	var player: CharacterBody2D = preload("res://player.tscn").instantiate()
	player.synced_position = data[0]
	player.name = str(data[1])
	return player
