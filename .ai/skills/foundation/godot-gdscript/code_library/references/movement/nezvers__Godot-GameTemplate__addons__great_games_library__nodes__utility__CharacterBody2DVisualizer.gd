# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/nodes/utility/CharacterBody2DVisualizer.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
extends Node2D
@export var character_body:CharacterBody2D
@export var mutiply:float = 1.0 / 60.0
@export var width:float = -1
@export var color:Color

func _process(_delta:float)->void:
	if !visible:
		return
	queue_redraw()

func _draw() -> void:
	draw_line(Vector2.ZERO, character_body.velocity * mutiply, color, width)
