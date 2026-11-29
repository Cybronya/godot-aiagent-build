# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Modules/Core/index.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
@tool
extends DialogicIndexer


func _get_events() -> Array:
	return [this_folder.path_join('event_end_branch.gd')]


func _get_subsystems() -> Array:
	return [
		{'name':'Expressions', 'script':this_folder.path_join('subsystem_expression.gd')},
		{'name':'Animations', 'script':this_folder.path_join('subsystem_animation.gd')},
		{'name':'Inputs', 'script':this_folder.path_join('subsystem_input.gd')},
		]


func _get_text_effects() -> Array[Dictionary]:
	return [
		{'command':'aa', 'subsystem':'Inputs', 'method':'effect_autoadvance'},
		{'command':'ns', 'subsystem':'Inputs', 'method':'effect_noskip'},
		{'command':'nrs', 'subsystem':'Inputs', 'method':'effect_norevealskip'},
		{'command':'input', 'subsystem':'Inputs', 'method':'effect_input'},
	]

func _get_text_modifiers() -> Array[Dictionary]:
	return [
		{'subsystem':'Expressions', 'method':"modifier_condition", 'command':'if', 'mode':-1, "order":20},
	]
