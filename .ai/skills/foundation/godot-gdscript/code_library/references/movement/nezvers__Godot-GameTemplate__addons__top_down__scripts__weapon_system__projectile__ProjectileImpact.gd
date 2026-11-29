# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/top_down/scripts/weapon_system/projectile/ProjectileImpact.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
class_name ProjectileImpact
extends Node

@export var projectile:Projectile2D
@export var projectile_mover:ProjectileMover
@export var data_transmitter:DataChannelTransmitter
@export var impact_instance_resource:InstanceResource

func _ready()->void:
	assert(impact_instance_resource != null)
	data_transmitter.success.connect(spawn)
	projectile_mover.bounce_position.connect(spawn)
	projectile_mover.bounces_finished.connect(spawn)

func _config_callback(inst:Node2D)->void:
	inst.global_position = projectile.global_position
	var sprite:Sprite2D = inst.get_node("Sprite2D")
	sprite.rotation = projectile.direction.angle()

func spawn()->void:
	impact_instance_resource.instance(_config_callback)
