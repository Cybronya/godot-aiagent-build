# Source:  https://github.com/bitbrain/pandora/blob/fa48e30e6609ecd6dbd9edf25e0a26f64deb26a0/addons/pandora/ui/components/properties/bool/bool_property.gd
# Repo:    bitbrain/pandora (star 1129) | License: MIT | Collected: 2026-10-29
# Commit:  fa48e30e6609
@tool
extends PandoraPropertyControl


@onready var check_button: CheckButton = $CheckButton


func _ready() -> void:
	refresh()
	check_button.focus_exited.connect(func(): unfocused.emit())
	check_button.focus_entered.connect(func(): focused.emit())
	check_button.toggled.connect(
		func(toggled:bool):
			_property.set_default_value(toggled)
			property_value_changed.emit(toggled))


func refresh() -> void:
	check_button.set_pressed(_property.get_default_value() as bool)
