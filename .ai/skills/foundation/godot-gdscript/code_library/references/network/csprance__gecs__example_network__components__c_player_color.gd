# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_network/components/c_player_color.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_PlayerColor
extends Component

@export var color: Color = Color.WHITE:
	set(v):
		var old = color
		color = v
		property_changed.emit(self, "color", old, v)


func _init(_color: Color = Color.WHITE) -> void:
	color = _color
