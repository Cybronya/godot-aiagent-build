# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gecs/network/components/cn_session_state.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name CN_SessionState
extends Component
## Permanent state component: tracks live connection state for the session entity.
## Kept on the session entity throughout the session lifetime.

@export var is_connected: bool = false
@export var is_hosting: bool = false
@export var peer_count: int = 0
