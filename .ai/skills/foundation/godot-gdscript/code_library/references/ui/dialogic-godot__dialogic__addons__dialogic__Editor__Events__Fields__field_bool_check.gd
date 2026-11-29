# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Editor/Events/Fields/field_bool_check.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
@tool
extends DialogicVisualEditorField

## Event block field for boolean values.

#region MAIN METHODS
################################################################################
func _ready() -> void:
	self.toggled.connect(_on_value_changed)


func _load_display_info(info:Dictionary) -> void:
	pass


func _set_value(value:Variant) -> void:
	match DialogicUtil.get_variable_value_type(value):
		DialogicUtil.VarTypes.STRING:
			self.button_pressed = value and not value.strip_edges() == "false"
		_:
			self.button_pressed = value and true
#endregion


#region SIGNAL METHODS
################################################################################
func _on_value_changed(value:bool) -> void:
	value_changed.emit(property_name, value)

#endregion
