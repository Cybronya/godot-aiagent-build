# Source:  https://github.com/gaea-godot/gaea/blob/79461f6491e796bc50939babceb14d34f019a588/addons/gaea/runtime/graph_nodes/root/vector/constants/vector2i_constant.gd
# Repo:    gaea-godot/gaea (star 1663) | License: MIT | Collected: 2026-10-28
# Commit:  79461f6491e7
@tool
class_name GaeaNodeVector2iConstant
extends GaeaNodeConstant
## [Vector2i] constant.


func _get_output_port_type(_output_name: StringName) -> GaeaValue.Type:
	return GaeaValue.Type.VECTOR2I


func _get_title() -> String:
	return "Vector2iConstant"


func _get_description() -> String:
	return "[code]Vector2i[/code] constant."
