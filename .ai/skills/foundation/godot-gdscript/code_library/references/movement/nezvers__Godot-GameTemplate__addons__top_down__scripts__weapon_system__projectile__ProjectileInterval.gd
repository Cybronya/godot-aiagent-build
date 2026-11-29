# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/top_down/scripts/weapon_system/projectile/ProjectileInterval.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
extends Node

@export var weapon_trigger:WeaponTrigger
@export var interval:float = 0.5

var tween:Tween

func _ready()->void:
	weapon_trigger.shoot_event.connect(start)

## Disables weapon's ability to spawn and plays an attack animation
func start()->void:
	weapon_trigger.set_can_shoot(false)
	if tween != null:
		tween.kill()
	tween = create_tween()
	tween.tween_callback(timeout).set_delay(interval)

## enables trigger to shoot projectiles
func timeout()->void:
	weapon_trigger.can_shoot = true
	if weapon_trigger.can_retrigger():
		weapon_trigger.on_shoot()
