# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/systems/s_test_order_a.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name S_TestOrderA
extends System

const NAME = "S_TestOrderA"


func deps():
	return {
		Runs.Before: [ECS.wildcard],  # Run before all other systems
		Runs.After: [],
	}


func query():
	return ECS.world.query.with_all([C_TestOrderComponent])


func process(entities: Array[Entity], components: Array, delta: float):
	for entity in entities:
		var comp = entity.get_component(C_TestOrderComponent)
		comp.execution_log.append("A")
		comp.value += 1
