# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_card_game/components/c_burst.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Confetti-burst request — S_Effects teleports the shared one-shot
## GPUParticles2D to `position` and restarts it, then removes the component.
## Stamped on round wins (at your deck), successful slaps, and the K.O.
class_name C_Burst
extends Component

@export var position: Vector2 = Vector2.ZERO
