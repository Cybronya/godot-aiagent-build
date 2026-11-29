# Source:  https://github.com/gaea-godot/gaea/blob/79461f6491e796bc50939babceb14d34f019a588/addons/gaea/editor/graph/argument_editors/boolean.gd
# Repo:    gaea-godot/gaea (star 1663) | License: MIT | Collected: 2026-10-28
# Commit:  79461f6491e7
@tool
class_name GaeaEditorBooleanArgument
extends GaeaEditorGraphNodeArgument

@onready var check_box: CheckBox = $CheckBox


func _configure() -> void:
	if is_part_of_edited_scene():
		return
	await super()

	check_box.toggled.connect(argument_value_changed.emit)


func get_arg_value() -> bool:
	return check_box.button_pressed


func set_arg_value(new_value: Variant) -> Error:
	if typeof(new_value) != TYPE_BOOL:
		return ERR_INVALID_DATA

	check_box.set_pressed_no_signal(new_value)
	return OK
