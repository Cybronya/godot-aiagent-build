# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/addons/identity-service/plugin.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
tool
extends EditorPlugin


func _enter_tree():
	add_autoload_singleton("IdentityService", "res://addons/identity-service/IdentityService.gd")


func _exit_tree():
	remove_autoload_singleton("IdentityService")
