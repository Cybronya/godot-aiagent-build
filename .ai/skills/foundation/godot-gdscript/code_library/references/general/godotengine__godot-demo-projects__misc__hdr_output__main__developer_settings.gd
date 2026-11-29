# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/misc/hdr_output/main/developer_settings.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends VBoxContainer


func _process(_delta: float) -> void:
	var window: Window = get_window()
	var adjustment_step_1 = 0.2
	var adjustment_step_2 = 0.4

	var max_val: float = window.get_output_max_linear_value()

	%MaxLumAdjustBacking.color = Color(max_val, max_val, max_val).linear_to_srgb()

	var max_adjust_material_value = pow(2.0, (log(max_val) / log(2.0)) - adjustment_step_2)
	%MaxLumAdjustBelow2.self_modulate = Color(max_adjust_material_value, max_adjust_material_value, max_adjust_material_value).linear_to_srgb()

	max_adjust_material_value = pow(2.0, (log(max_val) / log(2.0)) - adjustment_step_1)
	%MaxLumAdjustBelow3.self_modulate = Color(max_adjust_material_value, max_adjust_material_value, max_adjust_material_value).linear_to_srgb()

	#Examples:

	max_adjust_material_value = pow(2.0, (log(1.0) / log(2.0)) - adjustment_step_2)
	%ExampleMaxLumAdjustBelow.self_modulate = Color(max_adjust_material_value, max_adjust_material_value, max_adjust_material_value).linear_to_srgb()

	max_adjust_material_value = pow(2.0, (log(1.0) / log(2.0)) - adjustment_step_1)
	%ExampleMaxLumAdjustBelow2.self_modulate = Color(max_adjust_material_value, max_adjust_material_value, max_adjust_material_value).linear_to_srgb()
