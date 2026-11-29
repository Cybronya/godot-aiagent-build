# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/examples/fsm_character_controller/transitions/onStopSprinting.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
extends FSMTransition

# Executed when the transition is taken.
func _on_transition(_delta, _actor, _blackboard: Blackboard):
	pass


# Evaluates true, if the transition conditions are met.
func is_valid(_actor, _blackboard: Blackboard):
	if not Input.is_action_pressed("action_sprint"):
		return true
	else:
		return false
	
