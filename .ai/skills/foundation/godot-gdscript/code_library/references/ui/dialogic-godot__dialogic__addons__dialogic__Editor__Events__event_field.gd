# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Editor/Events/event_field.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
@tool
class_name DialogicVisualEditorField
extends Control

@warning_ignore("unused_signal")
signal value_changed(property_name:String, value:Variant)
var property_name := ""

var event_resource: DialogicEvent = null

#region OVERWRITES
################################################################################

## To be overwritten
func _load_display_info(_info:Dictionary) -> void:
	pass


## To be overwritten
func _set_value(_value:Variant) -> void:
	pass


## To be overwritten
func _autofocus() -> void:
	pass

#endregion


func set_value(value:Variant) -> void:
	_set_value(value)


func take_autofocus() -> void:
	_autofocus()
