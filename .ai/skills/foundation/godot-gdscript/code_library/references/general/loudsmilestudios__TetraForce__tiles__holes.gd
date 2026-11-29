# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/tiles/holes.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends TileMap

class_name Holes

func _ready():
	set_collision_layer_bit(0, 0)
	set_collision_mask_bit(0, 0)
	set_collision_layer_bit(1, 0)
	set_collision_mask_bit(1, 0)
	set_collision_layer_bit(7, 1)
	set_collision_mask_bit(7, 1)
