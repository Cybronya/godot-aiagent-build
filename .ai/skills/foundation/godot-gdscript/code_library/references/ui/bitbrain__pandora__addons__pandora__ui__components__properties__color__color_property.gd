# Source:  https://github.com/bitbrain/pandora/blob/fa48e30e6609ecd6dbd9edf25e0a26f64deb26a0/addons/pandora/ui/components/properties/color/color_property.gd
# Repo:    bitbrain/pandora (star 1129) | License: MIT | Collected: 2026-10-29
# Commit:  fa48e30e6609
@tool
extends PandoraPropertyControl


@onready var color_picker_button: ColorPickerButton = $ColorPickerButton


func _ready() -> void:
	refresh()
	color_picker_button.focus_exited.connect(func(): unfocused.emit())
	color_picker_button.focus_entered.connect(func(): focused.emit())
	color_picker_button.color_changed.connect(
		func(color:Color):
			_property.set_default_value(color)
			property_value_changed.emit(color))


func refresh() -> void:
	color_picker_button.color = _property.get_default_value() as Color
