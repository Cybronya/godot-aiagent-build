# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_stress_test/components/c_velocity.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_Velocity
extends Component

@export var velocity: Vector3


func _init(_vel: Vector3 = Vector3.ZERO) -> void:
	velocity = _vel
