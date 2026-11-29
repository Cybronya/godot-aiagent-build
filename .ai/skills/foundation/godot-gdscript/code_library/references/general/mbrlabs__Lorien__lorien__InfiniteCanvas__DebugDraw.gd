# Source:  https://github.com/mbrlabs/Lorien/blob/17e32227dfce5477292d9f0a55d6cb07d37a2bb1/lorien/InfiniteCanvas/DebugDraw.gd
# Repo:    mbrlabs/Lorien (star 6865) | License: MIT | Collected: 2026-10-27
# Commit:  17e32227dfce
extends Node2D

#
# This is used to draw debug stuff like bounding boxes etc.
#

# -------------------------------------------------------------------------------------------------
var _bounding_boxes: Array[Rect2]

# -------------------------------------------------------------------------------------------------
func set_bounding_boxes(boxes: Array[Rect2]) -> void:
	_bounding_boxes = boxes
	queue_redraw()

# -------------------------------------------------------------------------------------------------
func _draw() -> void:
	for box in _bounding_boxes:
		draw_rect(box, Color.RED, false)
