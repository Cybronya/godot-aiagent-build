# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/top_down/scripts/weapon_system/WeaponAnimationTrigger.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
class_name WeaponAnimationTrigger
extends Node

@export var weapon_trigger:WeaponTrigger
@export var animation_player:AnimationPlayer
@export var animation_list:Array[StringName]

var animation_index:int

func _ready()->void:
	if animation_player == null || animation_list.is_empty():
		return
	weapon_trigger.shoot_event.connect(play)

func play()->void:
	animation_player.stop()
	animation_player.play(animation_list[animation_index])
	animation_index = (animation_index +1) % animation_list.size()
