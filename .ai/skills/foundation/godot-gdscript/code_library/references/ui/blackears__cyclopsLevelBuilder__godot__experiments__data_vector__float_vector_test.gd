# Source:  https://github.com/blackears/cyclopsLevelBuilder/blob/ea41feaab5ddf38cfbd9e1e27e0cc22d10bad0f2/godot/experiments/data_vector/float_vector_test.gd
# Repo:    blackears/cyclopsLevelBuilder (star 1639) | License: MIT | Collected: 2026-10-29
# Commit:  ea41feaab5dd
extends Control


func _on_button_pressed() -> void:
	var f:DataVectorFloat = DataVectorFloat.new([1.0, 2.0, 3.0, 4.0])
	
	f.set_value_vec2(Vector2(7.7, 8.8), 0)
	
	print(f)
	
	
	pass # Replace with function body.
