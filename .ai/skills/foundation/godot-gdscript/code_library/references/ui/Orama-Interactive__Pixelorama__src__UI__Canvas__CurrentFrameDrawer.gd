# Source:  https://github.com/Orama-Interactive/Pixelorama/blob/fae9327992f1506f340b920e0fa6515a88298079/src/UI/Canvas/CurrentFrameDrawer.gd
# Repo:    Orama-Interactive/Pixelorama (star 10855) | License: MIT | Collected: 2026-10-27
# Commit:  fae9327992f1
extends Node2D


func _draw() -> void:
	# Placeholder so we can have a material here
	var image_to_draw := Global.current_project.empty_image_texture
	draw_texture(image_to_draw, Vector2.ZERO)
