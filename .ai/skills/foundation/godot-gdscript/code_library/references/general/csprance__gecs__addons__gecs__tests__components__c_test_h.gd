# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/components/c_test_h.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_TestH
extends Component

@export var value: int = 0


# Simulates parameters with no default values
func _init(_value: int):
	value = _value
