# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/systems/s_self_removing.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## One-shot init-system pattern: removes itself from the world on its first run.
class_name SelfRemovingSystem
extends System

var run_count := 0


func query():
	process_empty = true
	return ECS.world.query


func process(_entities: Array[Entity], _components: Array, _delta: float) -> void:
	run_count += 1
	ECS.world.remove_system(self)
