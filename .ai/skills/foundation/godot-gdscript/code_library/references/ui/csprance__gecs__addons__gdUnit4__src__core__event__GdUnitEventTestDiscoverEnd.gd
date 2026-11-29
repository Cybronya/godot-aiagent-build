# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/core/event/GdUnitEventTestDiscoverEnd.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name GdUnitEventTestDiscoverEnd
extends GdUnitEvent


var _total_testsuites: int


func _init(testsuite_count: int, test_count: int) -> void:
	_event_type = DISCOVER_END
	_total_testsuites = testsuite_count
	_total_count = test_count


func total_test_suites() -> int:
	return _total_testsuites


func total_tests() -> int:
	return _total_count
