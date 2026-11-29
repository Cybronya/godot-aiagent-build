# Source:  https://github.com/MewPurPur/GodSVG/blob/52ad7944fcf981e80aee50b97022617a8b898905/src/config_classes/Optimizer.gd
# Repo:    MewPurPur/GodSVG (star 2784) | License: MIT | Collected: 2026-10-28
# Commit:  52ad7944fcf9
## A resource passed to ElementRoot.optimize() to determine configs.
class_name Optimizer extends ConfigResource

func get_setting_default(setting: String) -> Variant:
	match setting:
		"remove_comments": return true
		"convert_shapes": return true
		"simplify_paths": return true
	return null

@export var remove_comments := true:
	set(new_value):
		if remove_comments != new_value:
			remove_comments = new_value
			emit_changed()

@export var convert_shapes := true:
	set(new_value):
		if convert_shapes != new_value:
			convert_shapes = new_value
			emit_changed()

@export var simplify_paths := true:
	set(new_value):
		if simplify_paths != new_value:
			simplify_paths = new_value
			emit_changed()
