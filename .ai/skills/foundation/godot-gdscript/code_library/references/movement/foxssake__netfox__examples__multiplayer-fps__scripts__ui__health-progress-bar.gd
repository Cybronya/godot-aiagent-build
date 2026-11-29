# Source:  https://github.com/foxssake/netfox/blob/cf5189d18e98766022c8c1c5e637a6a30c4c3703/examples/multiplayer-fps/scripts/ui/health-progress-bar.gd
# Repo:    foxssake/netfox (star 1121) | License: MIT | Collected: 2026-10-29
# Commit:  cf5189d18e98
extends ProgressBar

@export var player: CharacterBody3D

func _process(delta: float):
	value = player.health
