# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/matchers/AnyArgumentMatcher.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name AnyArgumentMatcher
extends GdUnitArgumentMatcher


@warning_ignore("unused_parameter")
func is_match(value :Variant) -> bool:
	return true


func _to_string() -> String:
	return "any()"
