# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/networking/multiplayer_bomber/player_controls.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends Node

@export var motion := Vector2():
	set(value):
		# This will be sent by players, make sure values are within limits.
		motion = clamp(value, Vector2(-1, -1), Vector2(1, 1))

@export var bombing: bool = false

func update() -> void:
	var m := Vector2()
	if Input.is_action_pressed(&"move_left"):
		m += Vector2(-1, 0)
	if Input.is_action_pressed(&"move_right"):
		m += Vector2(1, 0)
	if Input.is_action_pressed(&"move_up"):
		m += Vector2(0, -1)
	if Input.is_action_pressed(&"move_down"):
		m += Vector2(0, 1)

	motion = m
	bombing = Input.is_action_pressed(&"set_bomb")
