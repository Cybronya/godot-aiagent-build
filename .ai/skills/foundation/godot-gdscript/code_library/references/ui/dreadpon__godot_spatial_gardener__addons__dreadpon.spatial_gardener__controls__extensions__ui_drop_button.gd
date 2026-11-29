# Source:  https://github.com/dreadpon/godot_spatial_gardener/blob/77b822f50ded7211f91c0f0588d7b7c8bedac5f6/addons/dreadpon.spatial_gardener/controls/extensions/ui_drop_button.gd
# Repo:    dreadpon/godot_spatial_gardener (star 1319) | License: MIT | Collected: 2026-10-29
# Commit:  77b822f50ded
@tool
extends Button


#-------------------------------------------------------------------------------
# A button that accepts drop events
# Kind of surprised I need to attach a separate script for that functionality :/
#-------------------------------------------------------------------------------


signal dropped




func _init():
	set_meta("class", "UI_DropButton")


#-------------------------------------------------------------------------------
# Drag'n'drop handling
#-------------------------------------------------------------------------------


func _can_drop_data(position, data):
	if typeof(data) == TYPE_DICTIONARY && data.has("files") && data["files"].size() == 1:
		return true


func _drop_data(position, data):
	dropped.emit(data["files"][0])
