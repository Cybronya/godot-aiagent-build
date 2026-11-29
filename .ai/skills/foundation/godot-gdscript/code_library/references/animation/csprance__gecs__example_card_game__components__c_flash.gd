# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_card_game/components/c_flash.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Full-screen flash request — S_Effects pulses the overlay ColorRect with
## `color` (its alpha is the peak intensity) and fades it out over
## `duration`, then removes the component. Red for WAR, gold for victory.
class_name C_Flash
extends Component

@export var color: Color = Color(1.0, 1.0, 1.0, 0.3)
@export var duration: float = 0.45
@export var elapsed: float = 0.0
