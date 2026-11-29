# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/top_down/scripts/arena/EnemyManager.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
class_name EnemyManager
extends Node


@export var wave_queue:SpawnQueueResource

func _ready()->void:
	if wave_queue == null:
		return
	## BUG: Workaround for stupid bug. Arrays, dictionaries and resources reference from PackedScene
	wave_queue = wave_queue.duplicate()
	wave_queue.waves = wave_queue.waves.duplicate()
	
	for i:int in wave_queue.waves.size():
		wave_queue.waves[i] = wave_queue.waves[i].duplicate()
