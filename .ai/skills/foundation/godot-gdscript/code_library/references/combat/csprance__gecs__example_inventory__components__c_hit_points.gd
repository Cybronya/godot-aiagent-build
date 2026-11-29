# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_inventory/components/c_hit_points.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Hero health, consumed by the health-kit action and displayed by [O_HeroStatus].
##
## The [member current] setter emits [signal Component.property_changed], which is
## what lets an observer query like
## [code]q.with_all([C_Hero, C_HitPoints]).on_changed([&"current"])[/code] drive
## the health bar with no polling. Direct property writes that skip the setter
## would be invisible to observers; this is intentional GECS behavior.
class_name C_HitPoints
extends Component

## Maximum hit points.
@export var total: int = 100
## Current hit points, clamped to [code][0, total][/code] by the setter.
@export var current: int = 100:
	set = _set_current


func _init(_total: int = 100, _current: int = 100) -> void:
	total = _total
	current = _current


func _set_current(new_value: int) -> void:
	var old_value := current
	current = clampi(new_value, 0, total)
	property_changed.emit(self, "current", old_value, current)
