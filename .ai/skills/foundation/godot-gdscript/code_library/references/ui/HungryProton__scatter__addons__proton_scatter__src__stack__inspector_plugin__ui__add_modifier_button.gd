# Source:  https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/src/stack/inspector_plugin/ui/add_modifier_button.gd
# Repo:    HungryProton/scatter (star 3017) | License: MIT | Collected: 2026-10-28
# Commit:  7198cc00078e
@tool
extends Button


@onready var _popup: PopupPanel = $ModifiersPopup


func _ready() -> void:
	_popup.popup_hide.connect(_on_popup_closed)


func _toggled(button_pressed):
	if button_pressed:
		_popup.position = global_position + Vector2(0.0, size.y)
		_popup.popup()


func _on_popup_closed() -> void:
	button_pressed = false
