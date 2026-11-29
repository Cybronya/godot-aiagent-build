# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/tests/components/c_test_g.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name C_TestG
extends Component

@export var value: int = 0

static var init_count: int = 0


func _init(_value: int = 0):
	value = _value
	init_count += 1
	# to test _init() calling problem
	print("Component c_test_g init, value=%d" % value)
