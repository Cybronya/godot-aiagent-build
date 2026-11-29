# Source:  https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/DemoPickerUI.gd
# Repo:    GDQuest/godot-steering-ai-framework (star 1588) | License: MIT | Collected: 2026-10-26
# Commit:  9d7cf0deff80
class_name DemoPickerUI
extends Control

# warning-ignore:unused_signal
signal demo_requested

var demo_path := "": set = set_demo_path

@onready var list: ItemList = $VBoxContainer/ItemList
@onready var button: Button = $VBoxContainer/Button


func _ready() -> void:
	# warning-ignore:return_value_discarded
	list.connect("demo_selected", Callable(self, "set_demo_path"))
	# warning-ignore:return_value_discarded
	list.connect("item_activated", Callable(self, "_on_ItemList_item_activated"))
	# warning-ignore:return_value_discarded
	button.connect("pressed", Callable(self, "emit_signal").bind("demo_requested"))
	demo_path = list.file_paths[0]


func set_demo_path(value: String) -> void:
	demo_path = value


func _on_ItemList_item_activated(_index: int) -> void:
	emit_signal("demo_requested")
