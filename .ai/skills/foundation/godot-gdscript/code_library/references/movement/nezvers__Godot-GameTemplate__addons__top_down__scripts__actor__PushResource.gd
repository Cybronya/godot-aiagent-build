# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/top_down/scripts/actor/PushResource.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
## Signals an intention to be pushed
class_name PushResource
extends SaveableResource

signal impulse_event(impulse:Vector2)

func add_impulse(impulse:Vector2)->void:
	impulse_event.emit(impulse)
