# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/physics_tests/utils/time_scale.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends HBoxContainer


func _on_h_slider_value_changed(value: float) -> void:
	value = maxf(0.1, value)
	$Value.text = "%.1f×" % value
	Engine.time_scale = value
	Engine.physics_ticks_per_second = $"../TicksPerSecond/HSlider".value * value
