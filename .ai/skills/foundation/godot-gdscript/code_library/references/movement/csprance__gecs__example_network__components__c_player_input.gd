# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_network/components/c_player_input.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_PlayerInput
extends Component
## Player input component - synced to server for authoritative game state.
## Uses @export_group(CN_NetSync.HIGH) so CN_NetSync prioritizes these properties at ~20 Hz.

@export_group(CN_NetSync.HIGH)
## Movement input direction (WASD/Arrow keys normalized)
@export var move_direction: Vector2 = Vector2.ZERO

## Whether shoot key is pressed (Space)
@export var is_shooting: bool = false

## Direction to shoot (facing direction)
@export var shoot_direction: Vector3 = Vector3.FORWARD
