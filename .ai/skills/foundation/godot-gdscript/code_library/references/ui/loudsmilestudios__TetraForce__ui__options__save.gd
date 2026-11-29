# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/ui/options/save.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends Button

func _ready():
	self.connect("button_down", self, "_on_save_pressed")

func _on_save_pressed():
	sfx.play("sword3")
	global.save_options()
