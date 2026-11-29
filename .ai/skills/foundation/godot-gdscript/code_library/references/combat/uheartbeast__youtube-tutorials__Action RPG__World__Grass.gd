# Source:  https://github.com/uheartbeast/youtube-tutorials/blob/87eba5bf8f7796029c39033b107b064e2969bbad/Action%20RPG/World/Grass.gd
# Repo:    uheartbeast/youtube-tutorials (star 627) | License: MIT | Collected: 2026-11-29
# Commit:  87eba5bf8f77
extends Node2D

const GrassEffect = preload("res://Effects/GrassEffect.tscn")

func create_grass_effect():
	var grassEffect = GrassEffect.instance()
	get_parent().add_child(grassEffect)
	grassEffect.global_position = global_position

func _on_Hurtbox_area_entered(_area):
	create_grass_effect()
	queue_free()
