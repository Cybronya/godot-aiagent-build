# Source:  https://github.com/godot-gdunit-labs/gdUnit4/blob/e031bd41368135246d1e9bedb4e9556d39cc026f/addons/gdUnit4/src/cmd/CmdOptions.gd
# Repo:    godot-gdunit-labs/gdUnit4 (star 1283) | License: MIT | Collected: 2026-10-29
# Commit:  e031bd413681
class_name CmdOptions
extends RefCounted

var _default_options: Array[CmdOption]
var _advanced_options: Array[CmdOption]


func _init(p_options: Array[CmdOption] = [], p_advanced_options: Array[CmdOption] = []) -> void:
	# default help options
	_default_options = p_options
	_advanced_options = p_advanced_options


func default_options() -> Array[CmdOption]:
	return _default_options


func advanced_options() -> Array[CmdOption]:
	return _advanced_options


func options() -> Array[CmdOption]:
	return default_options() + advanced_options()


func get_option(cmd: String) -> CmdOption:
	for option in options():
		if Array(option.commands()).has(cmd):
			return option
	return null
