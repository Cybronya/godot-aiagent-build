# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_card_game/components/c_hit.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## "You got hit" marker for a player — S_HealthBars shakes and flashes that
## player's health bar while this is present, then removes it. Stamped on the
## round loser at announce time, and on both players when a WAR breaks out.
class_name C_Hit
extends Component

@export var duration: float = 0.4
@export var elapsed: float = 0.0
