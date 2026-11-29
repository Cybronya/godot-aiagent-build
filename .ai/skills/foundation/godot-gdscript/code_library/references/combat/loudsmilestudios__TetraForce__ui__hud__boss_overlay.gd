# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/ui/hud/boss_overlay.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
class_name BossOverlay
extends Control

onready var bossbar = $Bossbar
onready var animation_player = $AnimationPlayer

func _ready():
	self.show()
	bossbar.hide()

func show_boss_bar():
	animation_player.play("show_bossbar")

func hide_boss_bar():
	animation_player.play("hide_bossbar")

func set_max_boss_hp(max_hp : float):
	bossbar.max_value = max_hp

func set_current_boss_hp(current_hp : float):
	bossbar.value = current_hp
