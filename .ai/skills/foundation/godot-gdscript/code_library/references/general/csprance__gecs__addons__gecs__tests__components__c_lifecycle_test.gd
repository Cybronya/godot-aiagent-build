# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/components/c_lifecycle_test.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_LifecycleTest
extends Component
## Test component for COMP-01 / COMP-03 lifecycle regression tests.
##
## Exposes one @export property (preserved by duplicate(true)) and one
## plain var (reset to script default by duplicate(true)), so the two
## test cases can assert both sides of the bug independently.

@export var exported_value: int = 0
var non_exported_value: int = 0


func _init(_exported: int = 0, _non_exported: int = 0) -> void:
	exported_value = _exported
	non_exported_value = _non_exported
