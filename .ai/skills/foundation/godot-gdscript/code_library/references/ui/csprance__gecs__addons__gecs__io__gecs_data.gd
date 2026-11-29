# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/io/gecs_data.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name GecsData
extends Resource

## Save format version. "0.3": entity ids are int generational handles
## (pre-0.3 saves stored String UUIDs) and the optional `alias` field exists.
@export var version: String = "0.3"
@export var entities: Array[GecsEntityData] = []


func _init(_entities: Array[GecsEntityData] = []):
	entities = _entities
