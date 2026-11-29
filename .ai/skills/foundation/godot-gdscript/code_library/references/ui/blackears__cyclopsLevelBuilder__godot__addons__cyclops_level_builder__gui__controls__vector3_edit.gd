# Source:  https://github.com/blackears/cyclopsLevelBuilder/blob/ea41feaab5ddf38cfbd9e1e27e0cc22d10bad0f2/godot/addons/cyclops_level_builder/gui/controls/vector3_edit.gd
# Repo:    blackears/cyclopsLevelBuilder (star 1639) | License: MIT | Collected: 2026-10-29
# Commit:  ea41feaab5dd
@tool
extends PanelContainer
class_name Vector3Edit

signal value_changed(value:Vector3)

@export var value:Vector3:
	get:
		return value
	set(v):
		if value == v:
			return
			
		value = v
		value_changed.emit(v)
		dirty = true
		
var dirty:bool = true

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if dirty:
		%edit_x.value = value.x
		%edit_y.value = value.y
		%edit_z.value = value.z
		dirty = false


func _on_edit_x_value_changed(v:float):
	value = Vector3(v, value.y, value.z)


func _on_edit_y_value_changed(v:float):
	value = Vector3(value.x, v, value.z)


func _on_edit_z_value_changed(v:float):
	value = Vector3(value.x, value.y, v)
