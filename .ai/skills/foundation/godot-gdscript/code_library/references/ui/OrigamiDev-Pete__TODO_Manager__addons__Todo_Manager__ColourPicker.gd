# Source:  https://github.com/OrigamiDev-Pete/TODO_Manager/blob/8c8db80c4fd9297c1d6d9a441c776f89828f45c4/addons/Todo_Manager/ColourPicker.gd
# Repo:    OrigamiDev-Pete/TODO_Manager (star 514) | License: MIT | Collected: 2026-11-29
# Commit:  8c8db80c4fd9
@tool
extends HBoxContainer

var colour : Color
var title : String:
	set = set_title
var index : int

@onready var colour_picker := $TODOColourPickerButton

func _ready() -> void:
	$TODOColourPickerButton.color = colour
	$Label.text = title

func set_title(value: String) -> void:
	title = value
	$Label.text = value 
