# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/components/c_position.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Test position component for observer performance tests
class_name C_TestPosition
extends Component

@export var position: Vector3 = Vector3.ZERO:
	set = set_position


func set_position(new_pos: Vector3):
	var old_pos = position
	position = new_pos
	# Emit signal for observers to detect the change
	property_changed.emit(self, "position", old_pos, new_pos)


func _init(_position: Vector3 = Vector3.ZERO):
	position = _position
