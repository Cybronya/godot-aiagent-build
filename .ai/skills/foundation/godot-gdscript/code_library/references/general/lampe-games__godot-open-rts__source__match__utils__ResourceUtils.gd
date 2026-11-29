# Source:  https://github.com/lampe-games/godot-open-rts/blob/a628ad3bb6a9a903587a181a7ee3300dbf735e81/source/match/utils/ResourceUtils.gd
# Repo:    lampe-games/godot-open-rts (star 1136) | License: MIT | Collected: 2026-10-29
# Commit:  a628ad3bb6a9
static func find_resource_unit_closest_to_unit_yet_no_further_than(
	unit, distance_max, filter_predicate = null
):
	var resource_units = unit.get_tree().get_nodes_in_group("resource_units")
	if filter_predicate != null:
		resource_units = resource_units.filter(filter_predicate)
	# TODO: Make anonymous-inline again once GDToolkit and Godot bugs are fixed.
	var mapper = func(resource_unit):
		return {
			"distance":
			(unit.global_position * Vector3(1, 0, 1)).distance_to(
				resource_unit.global_position * Vector3(1, 0, 1)
			),
			"unit": resource_unit
		}
	var resource_units_sorted_by_distance = resource_units.map(mapper).filter(
		func(tuple): return tuple["distance"] <= distance_max
	)
	resource_units_sorted_by_distance.sort_custom(func(a, b): return a["distance"] < b["distance"])
	return (
		resource_units_sorted_by_distance[0]["unit"]
		if not resource_units_sorted_by_distance.is_empty()
		else null
	)
