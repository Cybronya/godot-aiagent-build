# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/systems/s_noop.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## No-op system for measuring overhead
class_name NoOpSystem
extends System


func query():
	return ECS.world.query.with_all([C_Velocity])


func process(entities: Array[Entity], components: Array, delta: float):
	for entity in entities:
		pass  # Do nothing - used for measuring pure framework overhead
