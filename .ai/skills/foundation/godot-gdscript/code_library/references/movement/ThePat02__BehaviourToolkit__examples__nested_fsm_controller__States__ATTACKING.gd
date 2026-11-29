# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/examples/nested_fsm_controller/States/ATTACKING.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
extends FSMState


# Executes after the state is entered.
func _on_enter(actor, _blackboard: Blackboard):
	# Cast actor
	actor = actor as CharacterBody2D

	actor.animation_player.play("attack")


# Executes every _process call, if the state is active.
func _on_update(_delta, _actor, _blackboard: Blackboard):
	pass


# Executes before the state is exited.
func _on_exit(_actor, _blackboard: Blackboard):
	pass
