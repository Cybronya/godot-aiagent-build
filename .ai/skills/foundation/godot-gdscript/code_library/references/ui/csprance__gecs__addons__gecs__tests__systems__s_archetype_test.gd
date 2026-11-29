# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/systems/s_archetype_test.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Basic archetype test system
class_name ArchetypeTestSystem
extends System

var archetype_call_count = 0
var entities_processed = 0


func query() -> QueryBuilder:
	return ECS.world.query.with_all([C_TestA]).iterate([C_TestA])


func process(entities: Array[Entity], components: Array, delta: float) -> void:
	archetype_call_count += 1
	entities_processed += entities.size()
