# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Modules/Choice/index.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
@tool
extends DialogicIndexer


func _get_events() -> Array:
	return [this_folder.path_join('event_choice.gd')]


func _get_subsystems() -> Array:
	return [{'name':'Choices', 'script':this_folder.path_join('subsystem_choices.gd')}]


func _get_settings_pages() -> Array:
	return [this_folder.path_join('settings_choices.tscn')]
