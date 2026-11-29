# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/addons/behaviour_toolkit/behaviour_tree/bt_leaf_integration.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@tool
@icon("res://addons/behaviour_toolkit/icons/BTLeafIntegration.svg")
class_name BTLeafIntegration extends BTLeaf
## Base class to build [BTLeaf]s that act on [FiniteStateMachine].


@export var state_machine: FiniteStateMachine:
	set(value):
		state_machine = value
		update_configuration_warnings()


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: Array = []

	warnings.append_array(super._get_configuration_warnings())

	if state_machine == null:
		warnings.append("No state machine set.")

	return warnings
