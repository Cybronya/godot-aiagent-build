# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_stress_test/systems/s_velocity.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name SimpleVelocitySystem
extends System


func setup():
	safe_iteration = false


func query() -> QueryBuilder:
	return q.with_all([C_Velocity]).iterate([C_Velocity])


func process(entities: Array[Entity], components: Array, delta: float) -> void:
	var velocities = components[0]
	for i in entities.size():
		var velocity = velocities[i]
		if velocity:
			var val = velocity.velocity * delta
			entities[i].position += val
			entities[i].rotation += val
