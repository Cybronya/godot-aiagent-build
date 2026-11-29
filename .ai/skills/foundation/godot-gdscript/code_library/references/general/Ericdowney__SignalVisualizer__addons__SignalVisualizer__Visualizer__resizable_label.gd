# Source:  https://github.com/Ericdowney/SignalVisualizer/blob/06a46e553897cfdcf44cfcb148aa3ce8e6796edb/addons/SignalVisualizer/Visualizer/resizable_label.gd
# Repo:    Ericdowney/SignalVisualizer (star 692) | License: MIT | Collected: 2026-11-29
# Commit:  06a46e553897
@tool
extends Label

# Properties
# |===================================|
# |===================================|
# |===================================|



# Lifecycle
# |===================================|
# |===================================|
# |===================================|



# Signals
# |===================================|
# |===================================|
# |===================================|



# Methods
# |===================================|
# |===================================|
# |===================================|

func get_text_size() -> Vector2:
	return get_theme_default_font().get_string_size(text)
