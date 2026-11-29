# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/network/rpc/RPCGdUnitEvent.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name RPCGdUnitEvent
extends RPC


static func of(p_event: GdUnitEvent) -> RPCGdUnitEvent:
	return RPCGdUnitEvent.new(p_event)


func event() -> GdUnitEvent:
	return GdUnitEvent.new().deserialize(_data)


func _to_string() -> String:
	return "RPCGdUnitEvent: " + str(_data)
