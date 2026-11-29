# Source:  https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/src/stack/inspector_plugin/editor_property.gd
# Repo:    HungryProton/scatter (star 3017) | License: MIT | Collected: 2026-10-28
# Commit:  7198cc00078e
@tool
extends EditorProperty


var _ui: Control


func _init():
	_ui = preload("./ui/stack_panel.tscn").instantiate()
	add_child(_ui)
	set_bottom_editor(_ui)


func set_node(object) -> void:
	_ui.set_node(object)
