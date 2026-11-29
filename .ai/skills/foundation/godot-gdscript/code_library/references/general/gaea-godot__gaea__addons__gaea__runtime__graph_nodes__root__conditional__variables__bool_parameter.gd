# Source:  https://github.com/gaea-godot/gaea/blob/79461f6491e796bc50939babceb14d34f019a588/addons/gaea/runtime/graph_nodes/root/conditional/variables/bool_parameter.gd
# Repo:    gaea-godot/gaea (star 1663) | License: MIT | Collected: 2026-10-28
# Commit:  79461f6491e7
@tool
class_name GaeaNodeBoolParameter
extends GaeaNodeParameter
## [bool] parameter editable in the inspector.


func _get_variant_type() -> int:
	return TYPE_BOOL


func _get_title() -> String:
	return "BoolParameter"


func _get_description() -> String:
	return "[code]bool[/code] parameter editable in the inspector."
