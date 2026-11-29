# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/widgets/splines_edit/splines_dialog.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends Window


@export var closed : bool = true: set = set_closed
var previous_value


signal splines_changed(splines)
signal return_splines(splines)


func _ready():
	min_size = $VBoxContainer.get_combined_minimum_size()

func set_closed(c : bool = true):
	closed = c
	title = "Edit splines" if closed else "Edit polyline"
	$VBoxContainer/EditorContainer/SplinesEditor.set_closed(closed)

func _on_CurveDialog_popup_hide():
	emit_signal("return_splines", previous_value)

func _on_OK_pressed():
	emit_signal("return_splines", $VBoxContainer/EditorContainer/SplinesEditor.splines)

func _on_Cancel_pressed():
	emit_signal("return_splines", previous_value)

func edit_splines(splines : MMSplines) -> Dictionary:
	previous_value = splines.duplicate()
	$VBoxContainer/EditorContainer/SplinesEditor.set_splines(splines)
	popup_centered()
	var result = await self.return_splines
	queue_free()
	return { value=result, previous_value=previous_value }

func _on_SplinesEditor_value_changed(value):
	emit_signal("splines_changed", value)
