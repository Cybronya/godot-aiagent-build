# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/core/parse/GdClassDescriptor.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name GdClassDescriptor
extends RefCounted


var _name :String
var _is_inner_class :bool
var _functions :Array[GdFunctionDescriptor]


func _init(p_name :String, p_is_inner_class :bool, p_functions :Array[GdFunctionDescriptor]) -> void:
	_name = p_name
	_is_inner_class = p_is_inner_class
	_functions = p_functions


func name() -> String:
	return _name


func is_inner_class() -> bool:
	return _is_inner_class


func functions() -> Array[GdFunctionDescriptor]:
	return _functions
