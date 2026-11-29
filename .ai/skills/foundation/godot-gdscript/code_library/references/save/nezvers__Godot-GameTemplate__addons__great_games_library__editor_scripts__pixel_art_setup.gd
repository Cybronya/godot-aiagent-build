# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/editor_scripts/pixel_art_setup.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
@tool extends EditorScript

## File/Run
## Ctrl + Shift + X
func _run()->void:
	ProjectSettings.set("display/window/size/viewport_width", 480)
	ProjectSettings.set("display/window/size/viewport_height", 270)
	ProjectSettings.set("display/window/size/window_width_override", 1280)
	ProjectSettings.set("display/window/size/window_height_override", 720)
	ProjectSettings.set("display/window/stretch/mode", "canvas_items")
	ProjectSettings.set("rendering/textures/canvas_textures/default_texture_filter", "Nearest")
	ProjectSettings.save()
