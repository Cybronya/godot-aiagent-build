# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/entities/e_serialization_test.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name E_SerializationTest
extends Entity


func define_components() -> Array:
	return [
		C_SerializationTest.new(),
		C_Persistent.new("TestPlayer", 5, 75.0, Vector2(10.0, 20.0), ["sword", "potion"]),
	]
