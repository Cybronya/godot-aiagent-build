# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/finite_state_machine/player/states/combat/stagger.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends "res://player/player_state.gd"
# The stagger state end with the stagger animation from the AnimationPlayer.
# The animation only affects the Body Sprite2D's modulate property so it
# could stack with other animations if we had two AnimationPlayer nodes.

func enter() -> void:
	owner.get_node(^"AnimationPlayer").play(PLAYER_STATE.stagger)


func _on_animation_finished(anim_name: String) -> void:
	assert(anim_name == PLAYER_STATE.stagger)
	finished.emit(PLAYER_STATE.previous)
