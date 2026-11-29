# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/console/src/Misc/Result.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

const Error = preload("./Error.gd")


# @var  Variant
var _value

# @var  Variant
var _error


# @param  Variant  value
# @param  Variant  error
func _init(value, error = null):
	self._value = value

	if error is String:
		error = self.get_script().create_error(error)

	self._error = error


# @returns Variant
func get_value():
	return self._value


# @returns  Variant
func get_error():
	return self._error

# @returns  bool
func has_error():
	return !!self._error


# @param    String  message
# @returns  Error
static func create_error(message):
	return Error.new(message)
