# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Editor/Events/Fields/field_text_singleline.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
@tool
extends DialogicVisualEditorField

## Event block field for a single line of text.


var placeholder := "":
	set(value):
		placeholder = value
		self.placeholder_text = placeholder


#region MAIN METHODS
################################################################################

func _ready() -> void:
	self.text_changed.connect(_on_text_changed)


func _load_display_info(info:Dictionary) -> void:
	self.placeholder = info.get('placeholder', '')


func _set_value(value:Variant) -> void:
	self.text = str(value)


func _autofocus() -> void:
	grab_focus()

#endregion


#region SIGNAL METHODS
################################################################################

func _on_text_changed(value := "") -> void:
	value_changed.emit(property_name, self.text)

#endregion
