# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/addons/behaviour_toolkit/behaviour_tree/leaves/leaf_event.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@tool
class_name LeafFSMEvent extends BTLeafIntegration
## This node fires an event on a specified state machine.


@export var event: StringName:
	set(value):
		event = value
		update_configuration_warnings()
@export var return_status: BTStatus = BTStatus.SUCCESS


func tick(_delta: float, _actor: Node, _blackboard: Blackboard) -> BTStatus:
	state_machine.fire_event(event)
	return return_status


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: Array = []

	warnings.append_array(super._get_configuration_warnings())

	if event == "":
		warnings.append("Event is empty.")

	return warnings
