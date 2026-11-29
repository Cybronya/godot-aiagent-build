# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/resources/ValueResource/TweenValueResource.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
class_name TweenValueResource
extends ValueResource

var value:Tween : set = set_value

func set_value(_value:Tween)->void:
	# TODO: interupt with validate or override (clamp)
	value = _value
	updated.emit()
