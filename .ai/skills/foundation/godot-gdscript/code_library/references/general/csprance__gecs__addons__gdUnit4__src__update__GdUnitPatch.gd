# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/update/GdUnitPatch.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name GdUnitPatch
extends RefCounted

const PATCH_VERSION = "patch_version"

var _version :GdUnit4Version


func _init(version_ :GdUnit4Version) -> void:
	_version = version_


func version() -> GdUnit4Version:
	return _version


# this function needs to be implement
func execute() -> bool:
	push_error("The function 'execute()' is not implemented at %s" % self)
	return false
