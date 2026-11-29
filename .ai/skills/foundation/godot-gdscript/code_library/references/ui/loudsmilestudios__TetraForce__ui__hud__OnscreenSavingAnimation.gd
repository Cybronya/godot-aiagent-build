# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/ui/hud/OnscreenSavingAnimation.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends AnimationPlayer

func _ready():
	play("default")
	global.connect("save", self, "on_save")

func on_save():
	if is_playing():
		stop()
	play("fade_out")
