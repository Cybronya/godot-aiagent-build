# Source:  https://github.com/Orama-Interactive/Pixelorama/blob/fae9327992f1506f340b920e0fa6515a88298079/src/Tools/UtilityTools/Pan.gd
# Repo:    Orama-Interactive/Pixelorama (star 10855) | License: MIT | Collected: 2026-10-27
# Commit:  fae9327992f1
extends BaseTool


func draw_start(pos: Vector2i) -> void:
	super.draw_start(pos)
	for camera: CanvasCamera in get_tree().get_nodes_in_group("CanvasCameras"):
		camera.drag = true


func draw_move(pos: Vector2i) -> void:
	super.draw_move(pos)


func draw_end(pos: Vector2i) -> void:
	super.draw_end(pos)
	for camera: CanvasCamera in get_tree().get_nodes_in_group("CanvasCameras"):
		camera.drag = false
