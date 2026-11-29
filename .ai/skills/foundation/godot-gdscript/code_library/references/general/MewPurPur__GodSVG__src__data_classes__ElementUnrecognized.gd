# Source:  https://github.com/MewPurPur/GodSVG/blob/52ad7944fcf981e80aee50b97022617a8b898905/src/data_classes/ElementUnrecognized.gd
# Repo:    MewPurPur/GodSVG (star 2784) | License: MIT | Collected: 2026-10-28
# Commit:  52ad7944fcf9
## An element that GodSVG doesn't recognize.
class_name ElementUnrecognized extends Element

var name: String
const possible_conversions: PackedStringArray = []

func _init(new_name: String) -> void:
	name = new_name
	super()
