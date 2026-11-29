# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_sheep_herding/components/c_flee.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Marker component tagging a sheep that is currently fleeing the shepherd.
## Flee direction is recomputed each frame from shepherd position; no stored state.
class_name C_Flee
extends Component
