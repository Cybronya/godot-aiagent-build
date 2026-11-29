# Source:  https://github.com/ThePat02/BehaviourToolkit/blob/8c8164c19c63377d8decb1c369dc0c47c418e756/examples/fsm_character_controller/states/SPRINTING.gd
# Repo:    ThePat02/BehaviourToolkit (star 684) | License: MIT | Collected: 2026-11-29
# Commit:  8c8164c19c63
extends FSMState


# Executes after the state is entered.
func _on_enter(actor, _blackboard: Blackboard):
	# Cast actor
	actor = actor as CharacterBody2D

	actor.particles_walking.emitting = true


# Executes every _process call, if the state is active.
func _on_update(_delta: float, actor: Node, _blackboard: Blackboard) -> void:
	# Cast actor
	actor = actor as CharacterBody2D

	actor.velocity = actor.movement_direction * actor.SPEED * actor.SPRINT_MULTIPLIER

	# Flip the sprite if the actor is moving right.
	if actor.velocity.x < 0:
		actor.sprite.flip_h = true
	else:
		actor.sprite.flip_h = false

	actor.move_and_slide()


# Executes before the state is exited.
func _on_exit(actor, _blackboard: Blackboard):
	# Cast actor
	actor = actor as CharacterBody2D

	actor.particles_walking.emitting = false

