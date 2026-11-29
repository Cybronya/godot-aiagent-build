# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_inventory/components/c_move_speed.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Base movement speed for [HeroMovementSystem], in pixels per second.
## Kept separate from [C_Hero] so buffs ([C_SpeedBoost]) multiply a stat
## component instead of poking at identity.
class_name C_MoveSpeed
extends Component

## Movement speed in pixels per second.
@export var speed: float = 220.0


func _init(_speed: float = 220.0) -> void:
	speed = _speed
