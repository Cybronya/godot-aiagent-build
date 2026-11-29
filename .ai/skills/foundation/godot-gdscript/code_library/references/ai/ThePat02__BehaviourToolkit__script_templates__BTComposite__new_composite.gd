# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/script_templates/BTComposite/new_composite.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@tool
extends BTComposite


# Gets called every tick of the behavior tree
# `leaves` is an array of the children of this node set @onready
func tick(_delta: float, _actor: Node, _blackboard: Blackboard) -> BTStatus:
	# Logic for ticking one or more leaves
	# Return BTStatus depending on the result of the leaves
	# Return BTStatus.RUNNING, if there are still leaves to tick
	return BTStatus.SUCCESS


# Add custom configuration warnings
# Note: Can be deleted if you don't want to define your own warnings.
func _get_configuration_warnings() -> PackedStringArray:
	var warnings: Array = []

	warnings.append_array(super._get_configuration_warnings())

	# Add your own warnings to the array here

	return warnings
