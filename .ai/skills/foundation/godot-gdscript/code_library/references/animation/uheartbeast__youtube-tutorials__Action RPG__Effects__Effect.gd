# Source:  https://github.com/uheartbeast/youtube-tutorials/blob/87eba5bf8f7796029c39033b107b064e2969bbad/Action%20RPG/Effects/Effect.gd
# Repo:    uheartbeast/youtube-tutorials (star 627) | License: MIT | Collected: 2026-11-29
# Commit:  87eba5bf8f77
extends AnimatedSprite

func _ready():
	# warning-ignore:return_value_discarded
	connect("animation_finished", self, "_on_animation_finished")
	play("Animate")

func _on_animation_finished():
	queue_free()
