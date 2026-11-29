# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_inventory/entities/e_hero.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## The player character. All gameplay state lives in components (returned from
## [method define_components]); this script is pure scene glue on a
## CharacterBody2D root so [HeroMovementSystem] can drive
## [method CharacterBody2D.move_and_slide].
##
## Starts wounded (35/100 HP) on purpose: the health-kit item has something to
## heal on first use.
@tool
class_name Hero
extends Entity


func define_components() -> Array:
	return [
		C_Hero.new(),
		C_HitPoints.new(100, 35),
		C_MoveSpeed.new(220.0),
	]
