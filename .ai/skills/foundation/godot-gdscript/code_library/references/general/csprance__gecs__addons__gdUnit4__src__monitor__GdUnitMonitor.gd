# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/monitor/GdUnitMonitor.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
# GdUnit Monitoring Base Class
class_name GdUnitMonitor
extends RefCounted

var _id :String

# constructs new Monitor with given id
func _init(p_id :String) -> void:
	_id = p_id


# Returns the id of the monitor to uniqe identify
func id() -> String:
	return _id


# starts monitoring
func start() -> void:
	pass


# stops monitoring
func stop() -> void:
	pass
