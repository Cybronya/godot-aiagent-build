# Source:  https://github.com/imjp94/gd-YAFSM/blob/a4241b10b47512b0c542fc22c94855e3f9f69017/addons/imjp94.yafsm/src/conditions/StringCondition.gd
# Repo:    imjp94/gd-YAFSM (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  a4241b10b475
@tool
extends ValueCondition
class_name StringCondition

@export var value: String:
	set = set_value,
	get = get_value


func set_value(v):
	if value != v:
		value = v
		emit_signal("value_changed", v)
		emit_signal("display_string_changed", display_string())

func get_value():
	return value

func get_value_string():
	return "\"%s\"" % value

func compare(v):
	if typeof(v) != TYPE_STRING:
		return false
	return super.compare(v)
