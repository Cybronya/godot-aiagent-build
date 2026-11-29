# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/ui/options/pvp_toggle.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends Button

func _ready():
	global.connect("options_loaded", self, "update_options")
	self.connect("pressed", self, "toggle_pvp")

func toggle_pvp():
	
	if pressed:
		global.options["pvp"] = true
		sfx.play("sword0")
	else:
		global.options["pvp"] = false
		sfx.play("swordcharge")

func update_options():
	if not "pvp" in global.options or global.options["pvp"]:
		self.pressed = true
		global.pvp = true
	else:
		self.pressed = false
		global.pvp = false
