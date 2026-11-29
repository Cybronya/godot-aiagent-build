# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/audio/midi_piano/piano_keys/piano_key_color.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends ColorRect

@onready var parent: PianoKey = get_parent()

# Yes, this script exists just for this one method.
func _gui_input(input_event: InputEvent) -> void:
	if input_event is InputEventMouseButton and input_event.pressed:
		parent.activate()
