# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/nodes/utility/BackgroundColorSetter.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
class_name BackgroundColorSetter
extends Node

## Games background color will be set to this color when _ready
@export var color:Color

func _ready() -> void:
	RenderingServer.set_default_clear_color(color)
