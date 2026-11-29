# Source:  https://github.com/Ericdowney/SignalVisualizer/blob/06a46e553897cfdcf44cfcb148aa3ce8e6796edb/Demos/CharacterBody2D.gd
# Repo:    Ericdowney/SignalVisualizer (star 692) | License: MIT | Collected: 2026-11-29
# Commit:  06a46e553897
extends CharacterBody2D

const SPEED = 300.0

func _physics_process(delta):
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if direction:
		velocity = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.y = move_toward(velocity.y, 0, SPEED)

	move_and_slide()
