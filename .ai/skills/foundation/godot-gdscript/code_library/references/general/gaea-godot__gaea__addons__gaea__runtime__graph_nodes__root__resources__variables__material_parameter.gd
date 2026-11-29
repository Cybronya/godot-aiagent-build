# Source:  https://github.com/gaea-godot/gaea/blob/79461f6491e796bc50939babceb14d34f019a588/addons/gaea/runtime/graph_nodes/root/resources/variables/material_parameter.gd
# Repo:    gaea-godot/gaea (star 1663) | License: MIT | Collected: 2026-10-28
# Commit:  79461f6491e7
@tool
class_name GaeaNodeMaterialParameter
extends GaeaNodeParameter
## [GaeaMaterial] parameter editable in the inspector.


func _get_variant_type() -> int:
	return TYPE_OBJECT


func _get_property_hint() -> PropertyHint:
	return PROPERTY_HINT_RESOURCE_TYPE


func _get_property_hint_string() -> String:
	return "GaeaMaterial"


func _get_title() -> String:
	return "MaterialParameter"


func _get_description() -> String:
	return "GaeaMaterial parameter editable in the inspector."
