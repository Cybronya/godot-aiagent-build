# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/2d/physics_tests/utils/label_slider_value.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
@tool
extends Label


func _process(_delta: float) -> void:
	var slider: HSlider = get_node(^"../HSlider")
	text = "%.1f" % slider.value
