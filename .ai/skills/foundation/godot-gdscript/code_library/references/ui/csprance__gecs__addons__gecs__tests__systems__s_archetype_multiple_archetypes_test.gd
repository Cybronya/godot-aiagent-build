# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/systems/s_archetype_multiple_archetypes_test.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Test system that tracks multiple archetype calls
class_name ArchetypeMultipleArchetypesTestSystem
extends System

var archetype_call_count = 0
var total_entities_processed = 0


func query() -> QueryBuilder:
	return ECS.world.query.with_all([C_TestA, C_TestB]).iterate([C_TestA, C_TestB])


func process(entities: Array[Entity], components: Array, delta: float) -> void:
	archetype_call_count += 1
	total_entities_processed += entities.size()
