# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/systems/s_archetype_subset_test.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Test system that queries for subset of entity components
class_name ArchetypeSubsetTestSystem
extends System

var entities_processed = 0


func query() -> QueryBuilder:
	# Query for A and B, even though entity has A, B, C
	return ECS.world.query.with_all([C_TestA, C_TestB]).iterate([C_TestA, C_TestB])


func process(entities: Array[Entity], components: Array, delta: float) -> void:
	entities_processed += entities.size()
