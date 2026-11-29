# Source:  https://github.com/uheartbeast/youtube-tutorials/blob/87eba5bf8f7796029c39033b107b064e2969bbad/Action%20RPG/Enemies/PlayerDetectionZone.gd
# Repo:    uheartbeast/youtube-tutorials (star 627) | License: MIT | Collected: 2026-11-29
# Commit:  87eba5bf8f77
extends Area2D

var player = null

func can_see_player():
	return player != null

func _on_PlayerDetectionZone_body_entered(body):
	player = body

func _on_PlayerDetectionZone_body_exited(_body):
	player = null
