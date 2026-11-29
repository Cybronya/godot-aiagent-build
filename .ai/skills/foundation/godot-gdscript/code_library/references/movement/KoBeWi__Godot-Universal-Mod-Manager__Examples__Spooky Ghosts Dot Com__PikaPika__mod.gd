# Source:  https://github.com/KoBeWi/Godot-Universal-Mod-Manager/blob/80a2590d11f56d9b5d91f7a9f827b360fdeb640c/Examples/Spooky%20Ghosts%20Dot%20Com/PikaPika/mod.gd
# Repo:    KoBeWi/Godot-Universal-Mod-Manager (star 190) | License: MIT | Collected: 2026-11-29
# Commit:  80a2590d11f5
extends "GUMM_mod.gd"

func _initialize(scene_tree):
	# Simply replace some resources, nothing special.
	replace_resource_at("res://assets/player/laser.png", load_texture("mod://Textures/laser.png", 0))
	replace_resource_at("res://assets/player/player-sit.png", load_texture("mod://Textures/player-sit.png", 0))
	replace_resource_at("res://assets/player/player-dead.png", load_texture("mod://Textures/player-dead.png, 0"))
	replace_resource_at("res://assets/player/player-gun.png", load_texture("mod://Textures/player-gun.png", 0))
	replace_resource_at("res://assets/player/player-gun-down.png", load_texture("mod://Textures/player-gun-down.png", 0))
	replace_resource_at("res://assets/player/player-gun-up.png", load_texture("mod://Textures/player-gun-up.png", 0))
	replace_resource_at("res://assets/player/player-jump.png", load_texture("mod://Textures/player-jump.png", 0))
	replace_resource_at("res://assets/player/player-run.png", load_texture("mod://Textures/player-run.png", 0))
	replace_resource_at("res://assets/player/player-shoot-down-run.png", load_texture("mod://Textures/player-shoot-down-run.png", 0))
	replace_resource_at("res://assets/player/player-shoot-up-run.png", load_texture("mod://Textures/player-shoot-up-run.png", 0))