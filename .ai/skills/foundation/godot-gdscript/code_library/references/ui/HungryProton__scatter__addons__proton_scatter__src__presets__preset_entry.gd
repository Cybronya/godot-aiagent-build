# Source:  https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/src/presets/preset_entry.gd
# Repo:    HungryProton/scatter (star 3017) | License: MIT | Collected: 2026-10-28
# Commit:  7198cc00078e
@tool
extends MarginContainer

signal load_full
signal load_stack_only
signal delete


func _ready() -> void:
	$%LoadStackOnly.pressed.connect(func (): load_stack_only.emit())
	$%LoadFullPreset.pressed.connect(func (): load_full.emit())
	$%DeleteButton.pressed.connect(func (): delete.emit())


func set_preset_name(preset_name: String) -> void:
	preset_name = preset_name.trim_suffix(".tres")
	$%Label.set_text(preset_name.capitalize())


func show_save_controls() -> void:
	$%SaveButtons.visible = true
	$%LoadButtons.visible = false


func show_load_controls() -> void:
	$%SaveButtons.visible = false
	$%LoadButtons.visible = true

