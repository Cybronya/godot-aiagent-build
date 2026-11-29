# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/cmd/CmdOptions.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name CmdOptions
extends RefCounted


var _default_options :Array[CmdOption]
var _advanced_options :Array[CmdOption]


func _init(p_options :Array[CmdOption] = [], p_advanced_options :Array[CmdOption] = []) -> void:
	# default help options
	_default_options = p_options
	_advanced_options = p_advanced_options


func default_options() -> Array[CmdOption]:
	return _default_options


func advanced_options() -> Array[CmdOption]:
	return _advanced_options


func options() -> Array[CmdOption]:
	return default_options() + advanced_options()


func get_option(cmd :String) -> CmdOption:
	for option in options():
		if Array(option.commands()).has(cmd):
			return option
	return null
