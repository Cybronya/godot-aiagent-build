# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/systems/s_archetype_column_data_test.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Test system that verifies column data
class_name ArchetypeColumnDataTestSystem
extends System

var values_seen = []


func query() -> QueryBuilder:
	return ECS.world.query.with_all([C_TestA]).iterate([C_TestA])


func process(entities: Array[Entity], components: Array, delta: float) -> void:
	var test_a_components = components[0]
	for comp in test_a_components:
		if comp:
			values_seen.append(comp.value)
