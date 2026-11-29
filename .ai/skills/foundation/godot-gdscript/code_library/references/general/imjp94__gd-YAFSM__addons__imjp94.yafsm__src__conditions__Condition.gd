# Source:  https://github.com/imjp94/gd-YAFSM/blob/a4241b10b47512b0c542fc22c94855e3f9f69017/addons/imjp94.yafsm/src/conditions/Condition.gd
# Repo:    imjp94/gd-YAFSM (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  a4241b10b475
@tool
extends Resource
class_name Condition

signal name_changed(old, new)
signal display_string_changed(new)

@export var name: = "":  # Name of condition, unique to Transition
	set = set_name


func _init(p_name=""):
	name = p_name

func set_name(n):
	if name != n:
		var old = name
		name = n
		emit_signal("name_changed", old, n)
		emit_signal("display_string_changed", display_string())

func display_string():
	return name
