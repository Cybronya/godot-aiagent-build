# Source:  https://github.com/gaea-godot/gaea/blob/79461f6491e796bc50939babceb14d34f019a588/addons/gaea/runtime/graph_nodes/root/map/filters/random_filter.gd
# Repo:    gaea-godot/gaea (star 1663) | License: MIT | Collected: 2026-10-28
# Commit:  79461f6491e7
@tool
class_name GaeaNodeMapRandomFilter
extends GaeaNodeRandomFilter
## Map version of [GaeaNodeRandomFilter].


func _get_description() -> String:
	return super().replace("sample", "map")


func _get_output_port_type(_output_name: StringName) -> GaeaValue.Type:
	return GaeaValue.Type.MAP
