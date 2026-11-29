# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/components/c_velocity.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Test velocity component for observer performance tests
class_name C_TestVelocity
extends Component

@export var velocity: Vector3 = Vector3.ZERO:
	set = set_velocity


func set_velocity(new_vel: Vector3):
	var old_vel = velocity
	velocity = new_vel
	# Emit signal for observers to detect the change
	property_changed.emit(self, "velocity", old_vel, new_vel)


func _init(_velocity: Vector3 = Vector3.ZERO):
	velocity = _velocity
