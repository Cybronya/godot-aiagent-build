# Source:  https://github.com/gaea-godot/gaea/blob/79461f6491e796bc50939babceb14d34f019a588/addons/gaea/editor/graph/nodes/parameter.gd
# Repo:    gaea-godot/gaea (star 1663) | License: MIT | Collected: 2026-10-28
# Commit:  79461f6491e7
@tool
extends GaeaEditorGraphNode

var type: Variant.Type
var hint: PropertyHint
var hint_string: String


func _on_added() -> void:
	super()
	custom_minimum_size.x = 192.0


func _on_argument_value_changed(
	value: Variant, _node: GaeaEditorGraphNodeArgument, arg_name: String
) -> void:
	if arg_name != "name" and value is not String:
		return

	var current_name: String = graph_edit.graph.get_node_argument(resource.id, &"name")
	if value == current_name:
		return

	if graph_edit.graph.rename_parameter(current_name, value) == OK:
		graph_edit.graph.set_node_argument(resource.id, &"name", value)
