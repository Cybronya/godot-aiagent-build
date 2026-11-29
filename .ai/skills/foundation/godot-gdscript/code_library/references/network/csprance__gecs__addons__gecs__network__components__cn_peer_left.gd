# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/network/components/cn_peer_left.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name CN_PeerLeft
extends Component
## Transient event component: emitted when a peer leaves the session.
## Added to the session entity for one frame, then cleared by NetworkSession.

@export var peer_id: int = 0


func _init(p_id: int = 0) -> void:
	peer_id = p_id
