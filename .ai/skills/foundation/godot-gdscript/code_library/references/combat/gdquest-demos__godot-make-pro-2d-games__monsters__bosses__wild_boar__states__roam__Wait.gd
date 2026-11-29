# Source:  https://github.com/gdquest-demos/godot-make-pro-2d-games/blob/7290681309ffcd700c2c08a8e59a57bfbec14d5e/monsters/bosses/wild_boar/states/roam/Wait.gd
# Repo:    gdquest-demos/godot-make-pro-2d-games (star 1276) | License: MIT | Collected: 2026-10-29
# Commit:  7290681309ff
extends "res://utils/state/State.gd"

func enter():
	owner.get_node('AnimationPlayer').play('idle')
	$Timer.start()

func update(delta):
	if $Timer.time_left <= 0.0:
		emit_signal('finished')

func exit():
	$Timer.stop()
