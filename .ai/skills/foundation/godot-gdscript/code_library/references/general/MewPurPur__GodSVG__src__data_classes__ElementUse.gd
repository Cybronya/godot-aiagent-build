# Source:  https://github.com/MewPurPur/GodSVG/blob/52ad7944fcf981e80aee50b97022617a8b898905/src/data_classes/ElementUse.gd
# Repo:    MewPurPur/GodSVG (star 2784) | License: MIT | Collected: 2026-10-28
# Commit:  52ad7944fcf9
## A <use> element.
class_name ElementUse extends Element

const name = "use"
const possible_conversions: PackedStringArray = []

func user_setup(precise_position := PackedFloat64Array([0.0, 0.0])) -> void:
	if precise_position != PackedFloat64Array([0.0, 0.0]):
		set_attribute("x", precise_position[0])
		set_attribute("y", precise_position[1])

func _get_own_default(attribute_name: String) -> String:
	match attribute_name:
		"x", "y": return "0"
		_: return ""
