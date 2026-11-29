# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/components/c_persistent.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
extends Component

class_name C_Persistent

@export var player_name: String = "Player1"
@export var level: int = 1
@export var health: float = 100.0
@export var position: Vector2 = Vector2.ZERO
@export var inventory: Array[String] = []


func _init(
	_player_name: String = "Player1",
	_level: int = 1,
	_health: float = 100.0,
	_position: Vector2 = Vector2.ZERO,
	_inventory: Array[String] = [],
):
	player_name = _player_name
	level = _level
	health = _health
	position = _position
	inventory = _inventory
