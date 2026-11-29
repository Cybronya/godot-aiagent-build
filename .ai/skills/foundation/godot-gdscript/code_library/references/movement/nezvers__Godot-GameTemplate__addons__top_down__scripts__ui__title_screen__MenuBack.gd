# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/top_down/scripts/ui/title_screen/MenuBack.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
## Small script to go back in menu
extends Node

@export var menu_traverse_manager:MenuTraverseManager
@export var action_resource:ActionResource


func _input(event:InputEvent)->void:
	if event.is_action_released(action_resource.pause_action) || event.is_action_released("ui_cancel"):
		if menu_traverse_manager.directory_resource.selected_directory != NodePath("."):
			menu_traverse_manager.back()
