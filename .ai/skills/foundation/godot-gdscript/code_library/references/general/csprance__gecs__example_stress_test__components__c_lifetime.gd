# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_stress_test/components/c_lifetime.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_Lifetime
extends Component

@export var lifetime: float = 15.0  # Time in seconds before the entity is removed


func _init(_min: float = 1.0, _max: float = 10.0):
	lifetime = randf_range(_min, _max)
