# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_network/components/c_net_velocity.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_NetVelocity
extends Component
## Velocity component for network example.
## Uses "direction" to differentiate from example/'s C_Velocity.

## Movement direction and speed combined as a vector
@export_group(CN_NetSync.HIGH)
@export var direction: Vector3 = Vector3.ZERO


func _init(initial_dir: Vector3 = Vector3.ZERO) -> void:
	direction = initial_dir
