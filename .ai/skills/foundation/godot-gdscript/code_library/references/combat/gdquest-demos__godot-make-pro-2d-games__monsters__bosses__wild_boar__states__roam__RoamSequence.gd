# Source:  https://github.com/gdquest-demos/godot-make-pro-2d-games/blob/7290681309ffcd700c2c08a8e59a57bfbec14d5e/monsters/bosses/wild_boar/states/roam/RoamSequence.gd
# Repo:    gdquest-demos/godot-make-pro-2d-games (star 1276) | License: MIT | Collected: 2026-10-29
# Commit:  7290681309ff
extends "res://utils/state/Sequence.gd"

var start_position = Vector2()

func enter():
	start_position = owner.global_position
	.enter()

func exit():
	.exit()

func update(delta):
	.update(delta)
