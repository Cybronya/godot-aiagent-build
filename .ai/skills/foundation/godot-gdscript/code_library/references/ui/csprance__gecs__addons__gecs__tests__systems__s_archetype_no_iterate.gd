# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/systems/s_archetype_no_iterate.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Test system that doesn't call iterate() (should error)
class_name ArchetypeNoIterateSystem
extends System

var processed = 0


func query() -> QueryBuilder:
	return ECS.world.query.with_all([C_TestA])  # Missing .iterate()!


func process(entities: Array[Entity], components: Array, delta: float) -> void:
	processed += 1
