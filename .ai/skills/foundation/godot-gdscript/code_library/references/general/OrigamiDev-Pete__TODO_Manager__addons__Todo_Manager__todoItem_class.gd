# Source:  https://github.com/OrigamiDev-Pete/TODO_Manager/blob/8c8db80c4fd9297c1d6d9a441c776f89828f45c4/addons/Todo_Manager/todoItem_class.gd
# Repo:    OrigamiDev-Pete/TODO_Manager (star 514) | License: MIT | Collected: 2026-11-29
# Commit:  8c8db80c4fd9
@tool
extends RefCounted

var script_path : String
var todos : Array
var ignored : bool

func _init(script_path: String, todos: Array):
	self.script_path = script_path
	self.todos = todos

func get_short_path() -> String:
	var temp_array := script_path.rsplit('/', false, 1)
	var short_path : String
	if not temp_array.size() > 1:
		short_path = "(!)" + temp_array[0]
	else:
		short_path = temp_array[1]
	return short_path
