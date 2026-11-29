# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/entities/collectables/arrow.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends Collectable

func _on_collect(body):
	global.ammo.arrow += 1
	if body.hud:
		body.hud.update_weapons()
