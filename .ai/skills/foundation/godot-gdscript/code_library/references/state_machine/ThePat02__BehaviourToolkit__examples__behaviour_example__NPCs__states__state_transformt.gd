# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/examples/behaviour_example/NPCs/states/state_transformt.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
extends FSMState


## Executes after the state is entered.
func _on_enter(actor: Node, _blackboard: Blackboard):
	# Make Transparent
	actor.set_modulate(Color(1, 1, 1, 0.5))
	actor.ghost_state_machine.fire_event("fully_transformed")


## Executes every _process call, if the state is active.
func _on_update(_delta: float, _actor: Node, _blackboard: Blackboard):
	pass


## Executes before the state is exited.
func _on_exit(_actor: Node, _blackboard: Blackboard):
	pass
