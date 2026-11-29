# Source:  https://github.com/SirRamEsq/SmartShape2D/blob/9617190250d017529519ef3a6af279ea96a42efd/addons/rmsmartshape/editors/NormalRangeEditor/NormalRangeEditorProperty.gd
# Repo:    SirRamEsq/SmartShape2D (star 1761) | License: MIT | Collected: 2026-10-29
# Commit:  9617190250d0
extends EditorProperty
class_name SS2D_NormalRangeEditorProperty

var control: SS2D_NormalRangeEditor = preload(
		"res://addons/rmsmartshape/editors/NormalRangeEditor/NormalRangeEditor.tscn"
	).instantiate()


func _init() -> void:
	add_child(control)
	add_focusable(control)


func _enter_tree() -> void:
	control.connect("value_changed", self._value_changed)
	_value_changed()


func _exit_tree() -> void:
	control.disconnect("value_changed", self._value_changed)


func _value_changed() -> void:
	var obj: SS2D_NormalRange = get_edited_object()
	control.end = obj.distance
	control.start = obj.begin
