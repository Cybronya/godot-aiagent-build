# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/effects/bomb_explode.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends Weapon

func start():
	$Hitbox.connect("body_entered", self, "body_entered")
	var shooter = get_parent()
	get_parent().remove_child(self)
	shooter.get_parent().add_child(self)
	position = shooter.position
	TYPE = "BOMB"
	sfx.play("explosion")

func body_entered(body):
	if body is Entity:
		damage(body)
	if network.is_map_host() && body.is_in_group("bombable"):
		body.bombed()
		network.peer_call(body, "bombed")
