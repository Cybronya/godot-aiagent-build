# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/finite_state_machine/player/states/motion/on_ground/idle.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends "on_ground.gd"

func enter() -> void:
	owner.get_node(^"AnimationPlayer").play(PLAYER_STATE.idle)


func handle_input(input_event: InputEvent) -> void:
	return super.handle_input(input_event)


func update(_delta: float) -> void:
	var input_direction: Vector2 = get_input_direction()
	if input_direction:
		finished.emit(PLAYER_STATE.move)
