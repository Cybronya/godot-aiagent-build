# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/examples/behaviour_example/NPCs/states/trans_on_revive.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
extends FSMTransition

## Executed when the transition is taken.
func _on_transition(_delta: float, actor: Node, _blackboard: Blackboard):
	actor.alive = true
	actor.age = 1
	actor.set_modulate(Color(1, 1, 1, 1))


## Evaluates true, if the transition conditions are met.
func is_valid(_actor: Node, _blackboard: Blackboard):
	return false
