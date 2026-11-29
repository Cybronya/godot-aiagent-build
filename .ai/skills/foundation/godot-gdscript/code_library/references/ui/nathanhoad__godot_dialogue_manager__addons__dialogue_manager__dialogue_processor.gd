# Source:  https://github.com/nathanhoad/godot_dialogue_manager/blob/ebfc3f0cb6e146f8b27c76be288157fcde0f0ffc/addons/dialogue_manager/dialogue_processor.gd
# Repo:    nathanhoad/godot_dialogue_manager (star 3946) | License: MIT | Collected: 2026-10-26
# Commit:  ebfc3f0cb6e1
class_name DMDialogueProcessor extends RefCounted


## Override to modify the incoming raw string.
func _preprocess_line(raw_line: String) -> String:
	return raw_line


## Override to modify the outgoing dialogue line.
func _process_line(_line: DMCompiledLine) -> void:
	pass
