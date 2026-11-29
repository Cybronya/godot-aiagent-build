# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/addons/behaviour_toolkit/behaviour_tree/bt_behaviour.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
@icon("res://addons/behaviour_toolkit/icons/BTBehaviour.svg")
class_name BTBehaviour extends BehaviourToolkit
## Base class for building behaviour nodes in BehaviourToolkit.
##
## Behaviours can return [enum BTBehaviour.BTStatus.SUCCESS],
## [enum BTBehaviour.BTStatus.FAILURE] or [enum BTBehaviour.BTStatus.RUNNING]
## which control the flow of the behaviours in Behaviour Tree system.


enum BTStatus {
	SUCCESS,
	FAILURE,
	RUNNING,
}
