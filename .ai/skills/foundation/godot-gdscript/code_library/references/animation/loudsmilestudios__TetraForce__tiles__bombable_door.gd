# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/tiles/bombable_door.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends StaticBody2D

onready var bombed = false setget set_bombed
onready var animation = preload("res://effects/bombable_rock_explosion2.tscn").instance()

export(String) var direction = "up"

signal update_persistent_state

func _ready():
	add_to_group("bombable")
	spritedir()

func bombed(show_animation=true):
	$CollisionShape2D.queue_free()
	bombed = true
	hide()
	if show_animation:
		get_parent().add_child(animation)
		animation.position = position
	emit_signal("update_persistent_state")

func set_bombed(b):
	if b:
		bombed(false)

func spritedir():
	if direction == "up":
		self.rotation_degrees = 0
		animation.rotation_degrees = 0
	elif direction == "right":
		self.rotation_degrees = 90
		animation.rotation_degrees = 90
	elif direction == "down":
		self.rotation_degrees = 180
		animation.rotation_degrees = 180
	elif direction == "left":
		self.rotation_degrees = 270
		animation.rotation_degrees = 270
