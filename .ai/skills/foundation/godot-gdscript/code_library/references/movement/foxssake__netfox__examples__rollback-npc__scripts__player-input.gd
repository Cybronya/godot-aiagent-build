# Source:  https://github.com/foxssake/netfox/blob/cf5189d18e98766022c8c1c5e637a6a30c4c3703/examples/rollback-npc/scripts/player-input.gd
# Repo:    foxssake/netfox (star 1121) | License: MIT | Collected: 2026-10-29
# Commit:  cf5189d18e98
@tool
extends BaseNetInput

var movement: Vector3

func _get_rollback_input_properties() -> Array:
	return [
		"movement"
	]

func _gather():
	movement = Vector3(
		Input.get_axis("move_west", "move_east"),
		0.0,
		Input.get_axis("move_north", "move_south")
	)
