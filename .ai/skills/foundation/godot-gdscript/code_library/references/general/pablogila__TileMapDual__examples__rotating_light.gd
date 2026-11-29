# Source:  https://github.com/pablogila/TileMapDual/blob/b4dc7750035432fc7ec76076589bed34721cb147/examples/rotating_light.gd
# Repo:    pablogila/TileMapDual (star 1292) | License: MIT | Collected: 2026-10-29
# Commit:  b4dc77500354
extends DirectionalLight2D


func _process(delta: float) -> void:
	rotation += delta # intentional indefinitely increasing floating point value
