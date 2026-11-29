# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Core/save_state.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
class_name DialogicSaveState
extends Resource

@export var timeline := ""
@export var event_index := -1
@export var subsystems: Dictionary[String, Dictionary] = {}
