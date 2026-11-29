# Source:  https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/Utils/Line2DDraw.gd
# Repo:    GDQuest/godot-steering-ai-framework (star 1588) | License: MIT | Collected: 2026-10-26
# Commit:  9d7cf0deff80
@tool
extends Line2D

@export var inner_color := Color(): set = set_inner_color


func _draw() -> void:
	draw_colored_polygon(points, inner_color)


func set_inner_color(val: Color) -> void:
	inner_color = val
	queue_redraw()
