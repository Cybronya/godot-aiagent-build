# Source:  https://github.com/imjp94/gd-YAFSM/blob/a4241b10b47512b0c542fc22c94855e3f9f69017/addons/imjp94.yafsm/scenes/state_nodes/StateInspector.gd
# Repo:    imjp94/gd-YAFSM (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  a4241b10b475
extends EditorInspectorPlugin

const State = preload("res://addons/imjp94.yafsm/src/states/State.gd")

func _can_handle(object):
	return object is State

func _parse_property(object, type, path, hint, hint_text, usage, wide) -> bool:
	return false
	# Hide all property
	return true
