# Source:  https://github.com/gdquest-demos/godot-make-pro-2d-games/blob/7290681309ffcd700c2c08a8e59a57bfbec14d5e/core/LevelLoader.gd
# Repo:    gdquest-demos/godot-make-pro-2d-games (star 1276) | License: MIT | Collected: 2026-10-29
# Commit:  7290681309ff
extends Node

signal loaded(level)

export(String, FILE, "*.tscn") var LEVEL_START

var map
onready var player = $Player

func initialize():
	remove_child(player)
	change_level(LEVEL_START)

func change_level(scene_path):
	if map:
		map.get_ysort_node().remove_child(player)
		remove_child(map)
		map.queue_free()
	map = load(scene_path).instance()
	add_child(map)
	
	map.get_ysort_node().add_child(player)
	var spawn = map.get_node("PlayerSpawningPoint")
	player.reset(spawn.global_position)
	
	for monster in get_tree().get_nodes_in_group("monster"):
		monster.initialize(player)
	map.initialize()
	emit_signal("loaded", map)

func get_doors():
	var doors = []
	for door in get_tree().get_nodes_in_group("doors"):
		if not map.is_a_parent_of(door):
			continue
		doors.append(door)
	return doors
