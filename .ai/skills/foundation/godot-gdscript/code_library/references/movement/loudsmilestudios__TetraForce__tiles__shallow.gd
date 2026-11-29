# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/tiles/shallow.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends TileMap

var walkfx_texture = preload("res://effects/walkfx_shallow.png")

func _ready():
	add_to_group("fxtile")
