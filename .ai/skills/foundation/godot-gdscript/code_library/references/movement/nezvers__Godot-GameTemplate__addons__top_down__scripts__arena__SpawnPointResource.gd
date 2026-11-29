# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/top_down/scripts/arena/SpawnPointResource.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
class_name SpawnPointResource
extends SaveableResource

@export var position_list:Array[Vector2]

@export var boss_position_list:Array[Vector2]

func add_position(position:Vector2)->void:
	position_list.append(position)

func add_boss_position(position:Vector2)->void:
	boss_position_list.append(position)
