# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_card_game/components/c_player.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Identity component for a player (id 0 = human, id 1 = AI).
## Spots reference players via owner_id rather than a relationship —
## relationships are reserved for the high-traffic card↔spot layer.
class_name C_Player
extends Component

@export var id: int = 0
@export var display_name: String = "Player"
