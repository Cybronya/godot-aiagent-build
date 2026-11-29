# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_sheep_herding/components/c_shepherd.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_Shepherd
extends Component

## Movement speed in units per second.
@export var move_speed: float = 14.0
## Additional multiplier while sprint is held.
@export var sprint_multiplier: float = 1.6
## How quickly the shepherd rotates to face its movement direction.
@export var rotation_speed: float = 12.0
