# Source:  https://github.com/imjp94/gd-YAFSM/blob/a4241b10b47512b0c542fc22c94855e3f9f69017/addons/imjp94.yafsm/src/states/State.gd
# Repo:    imjp94/gd-YAFSM (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  a4241b10b475
@tool
extends Resource
class_name State

signal name_changed(new_name)

# Reserved state name for Entry/Exit
const ENTRY_STATE = "Entry"
const EXIT_STATE = "Exit"

const META_GRAPH_OFFSET = "graph_offset" # Meta key for graph_offset

@export var name: = "":  # Name of state, unique within StateMachine
	set = set_name

var graph_offset:  # Position in FlowChart stored as meta, for editor only
	set = set_graph_offset, 
	get = get_graph_offset


func _init(p_name=""):
	name = p_name

func is_entry():
	return name == ENTRY_STATE

func is_exit():
	return name == EXIT_STATE

func set_graph_offset(offset):
	set_meta(META_GRAPH_OFFSET, offset)

func get_graph_offset():
	return get_meta(META_GRAPH_OFFSET) if has_meta(META_GRAPH_OFFSET) else Vector2.ZERO

func set_name(n):
	if name != n:
		name = n
		emit_signal("name_changed", name)
