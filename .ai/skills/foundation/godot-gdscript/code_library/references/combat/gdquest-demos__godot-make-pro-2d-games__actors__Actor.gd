# Source:  https://github.com/gdquest-demos/godot-make-pro-2d-games/blob/7290681309ffcd700c2c08a8e59a57bfbec14d5e/actors/Actor.gd
# Repo:    gdquest-demos/godot-make-pro-2d-games (star 1276) | License: MIT | Collected: 2026-10-29
# Commit:  7290681309ff
extends KinematicBody2D

signal direction_changed(new_direction)
signal position_changed(new_position)
signal died()

onready var health = $Health

var look_direction = Vector2(1, 0) setget set_look_direction

func take_damage_from(damage_source):
	health.take_damage(damage_source.damage)

func set_dead(value):
	set_process_input(not value)
	set_physics_process(not value)
	$CollisionPolygon2D.disabled = value
	emit_signal('died')

func set_look_direction(value):
	look_direction = value
	emit_signal("direction_changed", value)

func reset(target_global_position):
	global_position = target_global_position
