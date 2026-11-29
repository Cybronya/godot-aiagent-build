# Source:  https://github.com/Orama-Interactive/Pixelorama/blob/fae9327992f1506f340b920e0fa6515a88298079/src/UI/Canvas/Previews.gd
# Repo:    Orama-Interactive/Pixelorama (star 10855) | License: MIT | Collected: 2026-10-27
# Commit:  fae9327992f1
extends Node2D


func _ready() -> void:
	Global.camera.zoom_changed.connect(_update_on_zoom)


func _input(event: InputEvent) -> void:
	if event is InputEventMouse or event is InputEventKey:
		queue_redraw()


func _draw() -> void:
	if Global.can_draw:
		Tools.draw_preview()


func _update_on_zoom() -> void:
	material.set_shader_parameter("width", 1.0 / Global.camera.zoom.x)
