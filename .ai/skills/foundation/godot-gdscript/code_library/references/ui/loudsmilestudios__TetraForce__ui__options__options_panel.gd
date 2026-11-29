# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/ui/options/options_panel.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends Control

func _ready():
	global.load_options()
	$back.grab_focus()

func _input(event):
	if Input.is_action_just_pressed("ESC"):
		global.save_options()
		on_back_button_pressed()

func on_back_button_pressed():
	global.save_options()
	queue_free()
