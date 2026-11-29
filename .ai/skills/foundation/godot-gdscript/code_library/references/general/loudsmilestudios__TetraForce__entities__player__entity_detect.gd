# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/entities/player/entity_detect.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends Area2D

var player

func _ready():
	add_to_group("entity_detect")
	set_process(false)

func _process(delta):
	if !is_instance_valid(player):
		remove_from_group("entity_detect")
		queue_free()
	
	position = player.current_zone.position + player.current_zone.get_node("CollisionShape2D").shape.extents
	scale = player.current_zone.get_node("CollisionShape2D").shape.extents / $CollisionShape2D.shape.extents
