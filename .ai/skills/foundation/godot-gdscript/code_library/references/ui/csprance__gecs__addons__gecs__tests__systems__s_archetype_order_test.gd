# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/systems/s_archetype_order_test.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Test system that verifies component order
class_name ArchetypeOrderTestSystem
extends System

var order_correct = false


func query() -> QueryBuilder:
	# Intentionally reverse order from with_all to test iterate() controls order
	return ECS.world.query.with_all([C_TestA, C_TestB]).iterate([C_TestB, C_TestA])


func process(entities: Array[Entity], components: Array, delta: float) -> void:
	if components.size() == 2:
		# First should be C_TestB, second should be C_TestA
		var first = components[0][0] if components[0].size() > 0 else null
		var second = components[1][0] if components[1].size() > 0 else null

		if first is C_TestB and second is C_TestA:
			order_correct = true
