# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/systems/s_test_c.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name TestCSystem
extends System


func deps():
	return {
		Runs.After: [TestBSystem],  # Runs after SystemA
		Runs.Before: [TestDSystem],  # This system rubs before SystemC
	}


func query():
	return ECS.world.query.with_all([C_TestC])


func process(entities: Array[Entity], components: Array, delta: float):
	for entity in entities:
		var a = entity.get_component(C_TestC)
		a.value += 1
		print("TestASystem: ", a.value)
