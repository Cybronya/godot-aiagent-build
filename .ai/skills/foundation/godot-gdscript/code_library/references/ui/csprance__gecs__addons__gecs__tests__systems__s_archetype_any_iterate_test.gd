# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/systems/s_archetype_any_iterate_test.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Test system that records the shape of the `components` array produced by
## `with_any([...]).iterate([...])`. Used to document how iterate() columns
## behave when a query matches entities spread across multiple archetypes.
class_name ArchetypeAnyIterateTestSystem
extends System

# One entry per process() invocation:
#   { entities: int, col_sizes: Array[int], any_null: bool }
var invocations: Array = []


func query() -> QueryBuilder:
	return ECS.world.query.with_any([C_TestA, C_TestB, C_TestC]).iterate(
		[C_TestA, C_TestB, C_TestC]
	)


func process(entities: Array[Entity], components: Array, delta: float) -> void:
	var col_sizes: Array = []
	var any_null := false
	for col in components:
		var arr := col as Array
		col_sizes.append(arr.size())
		for item in arr:
			if item == null:
				any_null = true
	invocations.append(
		{
			"entities": entities.size(),
			"col_sizes": col_sizes,
			"any_null": any_null,
		}
	)
