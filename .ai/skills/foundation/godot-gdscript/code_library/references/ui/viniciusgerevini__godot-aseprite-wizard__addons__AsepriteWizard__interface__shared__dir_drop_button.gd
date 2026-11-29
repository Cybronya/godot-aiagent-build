# Source:  https://github.com/viniciusgerevini/godot-aseprite-wizard/blob/18ebea9868ea567782ae9e53b27ad260dbc8e062/addons/AsepriteWizard/interface/shared/dir_drop_button.gd
# Repo:    viniciusgerevini/godot-aseprite-wizard (star 1396) | License: MIT | Collected: 2026-10-29
# Commit:  18ebea9868ea
@tool
extends Button

signal dir_dropped(path)

func _can_drop_data(_pos, data):
	if data.type == "files_and_dirs":
		var dir_access = DirAccess.open(data.files[0])
		return dir_access != null
	return false


func _drop_data(_pos, data):
	dir_dropped.emit(data.files[0])
