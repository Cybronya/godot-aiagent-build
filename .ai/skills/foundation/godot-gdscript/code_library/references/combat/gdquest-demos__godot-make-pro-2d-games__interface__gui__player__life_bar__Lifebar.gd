# Source:  https://github.com/gdquest-demos/godot-make-pro-2d-games/blob/7290681309ffcd700c2c08a8e59a57bfbec14d5e/interface/gui/player/life_bar/Lifebar.gd
# Repo:    gdquest-demos/godot-make-pro-2d-games (star 1276) | License: MIT | Collected: 2026-10-29
# Commit:  7290681309ff
extends Control

signal maximum_changed(maximum)

var maximum = 100
var current_health = 0

func initialize(health_node):
	health_node.connect('health_changed', self, '_on_Player_Health_health_changed')
	maximum = health_node.max_health
	current_health = health_node.health
	emit_signal("maximum_changed", maximum)
	animate_bar(current_health)

func _on_Player_Health_health_changed(new_health):
	animate_bar(new_health)
	current_health = new_health

func animate_bar(target_health):
	$TextureProgress.animate_value(current_health, target_health)
	$TextureProgress.update_color(target_health)
