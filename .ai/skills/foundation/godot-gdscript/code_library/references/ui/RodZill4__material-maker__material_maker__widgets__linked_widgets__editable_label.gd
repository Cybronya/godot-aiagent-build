# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/widgets/linked_widgets/editable_label.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends HBoxContainer

signal label_changed(new_label)

func get_text() -> String:
	return $Label.text

func set_text(t) -> void:
	$Label.text = t

func _on_gui_input(ev) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		$Label.visible = false
		$Editor.text = $Label.text
		$Editor.visible = true
		$Editor.select()
		$Editor.grab_focus()

func _on_Editor_text_entered(__) -> void:
	_on_Editor_focus_exited()

func _on_Editor_focus_exited() -> void:
	$Label.text = $Editor.text
	$Label.visible = true
	$Editor.visible = false
	emit_signal("label_changed", $Editor.text)
