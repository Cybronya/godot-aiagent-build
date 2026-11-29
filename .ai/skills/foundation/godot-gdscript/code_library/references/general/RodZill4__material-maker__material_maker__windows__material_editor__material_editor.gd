# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/windows/material_editor/material_editor.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends "res://material_maker/windows/node_editor/node_editor.gd"


@onready var preview_editor : TextEdit = $Sizer/TabBar/Preview
var exports : Dictionary = {}


func set_model_data(data) -> void:
	super.set_model_data(data)
	if data.has("preview_shader"):
		preview_editor.text = data.preview_shader
		preview_editor.clear_undo_history()
	if data.has("exports"):
		exports = data.exports

func get_model_data() -> Dictionary:
	var data = super.get_model_data()
	data.preview_shader = preview_editor.text
	data.exports = exports
	return data
