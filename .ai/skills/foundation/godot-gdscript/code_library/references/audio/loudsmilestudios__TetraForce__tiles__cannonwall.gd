# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/tiles/cannonwall.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends StaticBody2D

func on_explosion():
	global.player.camera.on_screen_shake()
	$AnimationPlayer.play("explosion")
	sfx.play("explosion")
	$Sprite.hide()
	if !network.is_map_host():
		network.peer_call_id(network.get_map_host(), self, "on_explosion", [])


func _on_AnimationPlayer_animation_finished(explosion):
	queue_free()
