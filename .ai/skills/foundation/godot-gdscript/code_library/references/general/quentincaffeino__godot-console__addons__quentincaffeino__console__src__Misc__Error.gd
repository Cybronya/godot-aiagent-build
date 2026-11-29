# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/console/src/Misc/Error.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

# @var  String
var _message

# @var  Variant|null
var _code


# @param  String        message
# @param  Variant|null  code
func _init(message, code = null):
  self._message = message
  self._code = code


# @returns  String
func get_message():
  return self._message


# @returns  Variant|null
func get_code():
  return self._code


# @returns  String
func to_string():
  return self._message
