# Source:  https://github.com/mbrlabs/Lorien/blob/17e32227dfce5477292d9f0a55d6cb07d37a2bb1/lorien/InfiniteCanvas/Tools/SelectionRectangle.gd
# Repo:    mbrlabs/Lorien (star 6865) | License: MIT | Collected: 2026-10-27
# Commit:  17e32227dfce
extends Node2D
class_name SelectionRectangle

const OUTLINE_COLOR = Color.WHITE
const FILL_COLOR = Color(1.0, 1.0, 1.0, 0.05)

# -------------------------------------------------------------------------------------------------
@onready var _canvas: Control = $"../../"
var start_position: Vector2
var end_position: Vector2

# -------------------------------------------------------------------------------------------------
func reset() -> void:
	start_position = Vector2.ZERO
	end_position = Vector2.ZERO

# -------------------------------------------------------------------------------------------------
func _draw() -> void:
	if !(start_position - end_position).is_zero_approx():
		material.set_shader_parameter("background_color", _canvas.get_background_color())
		draw_rect(Rect2(start_position, end_position - start_position), FILL_COLOR)
		draw_rect(Rect2(start_position, end_position - start_position), OUTLINE_COLOR, false, 1.0)
