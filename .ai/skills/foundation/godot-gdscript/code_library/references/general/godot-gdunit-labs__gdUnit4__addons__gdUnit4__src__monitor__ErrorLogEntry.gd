# Source:  https://github.com/godot-gdunit-labs/gdUnit4/blob/e031bd41368135246d1e9bedb4e9556d39cc026f/addons/gdUnit4/src/monitor/ErrorLogEntry.gd
# Repo:    godot-gdunit-labs/gdUnit4 (star 1283) | License: MIT | Collected: 2026-10-29
# Commit:  e031bd413681
class_name ErrorLogEntry
extends RefCounted

enum Type {
	SCRIPT_ERROR,
	PUSH_ERROR,
	PUSH_WARNING,
}

const GdUnitTools := preload("res://addons/gdUnit4/src/core/GdUnitTools.gd")

var _type: Type
var _line: int
var _message: String
var _stack_trace: GdUnitStackTrace


func _init(type: Type, line: int, message: String, stack_trace: GdUnitStackTrace) -> void:
	_type = type
	_line = line
	_message = message
	_stack_trace = stack_trace


func _to_string() -> String:
	return _message


static func of_push_warning(line: int, message: String, stack_trace: GdUnitStackTrace) -> ErrorLogEntry:
	return ErrorLogEntry.new(Type.PUSH_WARNING, line, message, stack_trace)


static func of_push_error(line: int, message: String, stack_trace: GdUnitStackTrace) -> ErrorLogEntry:
	return ErrorLogEntry.new(Type.PUSH_ERROR, line, message, stack_trace)


static func of_script_error(line: int, message: String, stack_trace: GdUnitStackTrace) -> ErrorLogEntry:
	return ErrorLogEntry.new(Type.SCRIPT_ERROR, line, message, stack_trace)
