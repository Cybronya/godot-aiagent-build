# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_network/components/c_player_number.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_PlayerNumber
extends Component
## Player number component (1-4) based on join order, not peer_id.
## Used for assigning fixed colors: 1=Blue, 2=Red, 3=Green, 4=Yellow.

@export var player_number: int = 0


func _init(number: int = 0) -> void:
	player_number = number
