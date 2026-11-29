# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/ui/options/options.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends TabContainer

func _ready():
	self.connect("tab_changed", self, "on_tab_changed")

func on_tab_changed(index = -1):
	sfx.play("sword3")
