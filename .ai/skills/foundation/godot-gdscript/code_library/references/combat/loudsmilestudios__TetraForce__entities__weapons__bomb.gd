# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/entities/weapons/bomb.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends Weapon

func start():
	$AnimationPlayer.play("tick")
	var shooter = get_parent()
	get_parent().remove_child(self)
	shooter.get_parent().add_child(self)
	position = shooter.position
	sfx.play("bow")

func explode():
	var explosion = preload("res://effects/bomb_explode.tscn").instance()
	add_child(explosion)
	explosion.start()
