# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/entities/e_complex_serialization_test.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name E_ComplexSerializationTest
extends Entity


func define_components() -> Array:
	return [
		(
			C_ComplexSerializationTest
			.new(
				[10, 20, 30],
				["alpha", "beta", "gamma"],
				{"hp": 100, "mp": 50, "items": 3},
				[],
				{},
			)
		),
		C_SerializationTest.new(
			999,
			2.718,
			"complex_entity",
			false,
			Vector2(5.0, 10.0),
			Vector3(1.0, 2.0, 3.0),
			Color.BLUE
		),
	]
