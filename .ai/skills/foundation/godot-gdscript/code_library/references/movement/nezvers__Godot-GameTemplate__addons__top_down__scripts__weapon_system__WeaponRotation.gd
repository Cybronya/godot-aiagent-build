# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/top_down/scripts/weapon_system/WeaponRotation.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
## Sets weapon direction relative to mouse position
class_name WeaponRotation
extends Node

@export var weapon:Weapon

## Rotates weapon and it's shooting direction
@export var rotate_node:Node2D

## preserve weapons visuals by keeping it's bottom down
@export var flip_vertically:bool = true

## used to flip scale only when changed
var current_flip:int = 1

var input_resource:InputResource

func _ready()->void:
	input_resource = weapon.resource_node.get_resource("input")
	
	# when using with pool node
	request_ready()

func _process(_delta:float)->void:
	var direction:Vector2 = input_resource.aim_direction
	var dir_x:int = sign(direction.x)
	if flip_vertically && (dir_x != 0 && dir_x != current_flip):
		current_flip = dir_x
		rotate_node.scale.y = current_flip
	rotate_node.rotation = direction.angle()
