# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_multimesh/components/c_transform.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_Transform
extends Component

@export var position: Vector3 = Vector3.ZERO
@export var rotation: Vector3 = Vector3.ZERO


func _init(_pos: Vector3 = Vector3.ZERO, _rot: Vector3 = Vector3.ZERO) -> void:
	position = _pos
	rotation = _rot
