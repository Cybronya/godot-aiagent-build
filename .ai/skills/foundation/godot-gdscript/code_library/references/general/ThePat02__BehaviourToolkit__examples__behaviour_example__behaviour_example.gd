# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/examples/behaviour_example/behaviour_example.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
extends Node2D


@export var global_blackboard: Blackboard


func _ready():
	# Fill the global blackboard with the locations
	global_blackboard.set_value("locations", $Locations.get_children())
	global_blackboard.set_value("well_area", $WellArea)


func _on_well_area_body_entered(body:Node2D):
	if body is TileMap:
		return

	body.thirst += 10
