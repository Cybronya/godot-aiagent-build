# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/network/components/cn_session_started.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name CN_SessionStarted
extends Component
## Transient event component: emitted when a multiplayer session starts.
## Added to the session entity for one frame, then cleared by NetworkSession.

@export var is_host: bool = false


func _init(p_is_host: bool = false) -> void:
	is_host = p_is_host
