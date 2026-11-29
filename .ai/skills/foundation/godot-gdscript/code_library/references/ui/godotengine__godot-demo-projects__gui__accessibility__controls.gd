# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/gui/accessibility/controls.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Control


func _ready() -> void:
	$LineEditName.grab_focus() # Accessible UI should always have keyboard focus, since it is a main way of interacting with UI.


func _on_button_set_pressed() -> void:
	$Panel/LabelRegion.text = $LineEditLiveReg.text # Set live region text.
