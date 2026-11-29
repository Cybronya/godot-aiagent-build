# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_network/components/c_net_position.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_NetPosition
extends Component
## Position component for network example.
## Synced at HIGH priority (~20 Hz). Remote clients interpolate between updates
## using velocity for smooth movement (see S_NetworkMovement).

@export_group(CN_NetSync.HIGH)
@export var position: Vector3 = Vector3.ZERO


func _init(initial_pos: Vector3 = Vector3.ZERO) -> void:
	position = initial_pos
