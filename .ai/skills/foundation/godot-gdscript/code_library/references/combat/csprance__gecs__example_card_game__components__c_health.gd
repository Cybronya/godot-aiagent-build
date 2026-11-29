# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_card_game/components/c_health.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Fighting-game health for a player: current == cards owned. Kept in sync by
## O_Ui whenever any card changes spots, and read every frame by
## S_HealthBars. 0 cards = K.O.
class_name C_Health
extends Component

## Bar capacity. Both players start at 26; owning more than max still shows a
## full bar (the number label carries the real count).
@export var max_health: int = 26
@export var current: int = 26
