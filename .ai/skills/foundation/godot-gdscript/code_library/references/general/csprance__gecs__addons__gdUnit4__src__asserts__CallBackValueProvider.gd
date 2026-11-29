# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/asserts/CallBackValueProvider.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
# a value provider unsing a callback to get `next` value from a certain function
class_name CallBackValueProvider
extends ValueProvider

var _cb :Callable
var _args :Array


func _init(instance :Object, func_name :String, args :Array = Array(), force_error := true) -> void:
	_cb = Callable(instance, func_name);
	_args = args
	if force_error and not _cb.is_valid():
		push_error("Can't find function '%s' checked instance %s" % [func_name, instance])


func get_value() -> Variant:
	if not _cb.is_valid():
		return null
	if _args.is_empty():
		return await _cb.call()
	return await _cb.callv(_args)


func dispose() -> void:
	_cb = Callable()
