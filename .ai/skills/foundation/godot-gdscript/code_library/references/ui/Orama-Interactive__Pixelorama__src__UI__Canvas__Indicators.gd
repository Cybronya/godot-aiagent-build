# Source:  https://github.com/Orama-Interactive/Pixelorama/blob/fae9327992f1506f340b920e0fa6515a88298079/src/UI/Canvas/Indicators.gd
# Repo:    Orama-Interactive/Pixelorama (star 10855) | License: MIT | Collected: 2026-10-27
# Commit:  fae9327992f1
extends Node2D


func _input(event: InputEvent) -> void:
	if event is InputEventMouse or event is InputEventKey:
		queue_redraw()


func _draw() -> void:
	# Draw rectangle to indicate the pixel currently being hovered on
	if Global.can_draw:
		Tools.draw_indicator()
