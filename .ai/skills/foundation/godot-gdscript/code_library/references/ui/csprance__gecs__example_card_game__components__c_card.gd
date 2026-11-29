# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_card_game/components/c_card.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Identity component for a playing card.
## Suit is 0..3 (Hearts, Diamonds, Clubs, Spades) — matches the row order of the
## Kenney cardsLarge_tilemap atlas. Rank is 1..13 (Ace=1, J=11, Q=12, K=13).
## In WAR, Ace is high — see CardAtlas.compare_rank if you need that ordering.
class_name C_Card
extends Component

@export var suit: int = 0
@export var rank: int = 1
