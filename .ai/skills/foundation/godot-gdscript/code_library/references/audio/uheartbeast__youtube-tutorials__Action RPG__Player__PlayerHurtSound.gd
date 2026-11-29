# Source:  https://github.com/uheartbeast/youtube-tutorials/blob/87eba5bf8f7796029c39033b107b064e2969bbad/Action%20RPG/Player/PlayerHurtSound.gd
# Repo:    uheartbeast/youtube-tutorials (star 627) | License: MIT | Collected: 2026-11-29
# Commit:  87eba5bf8f77
extends AudioStreamPlayer

func _ready():
	# warning-ignore:return_value_discarded
	connect("finished", self, "queue_free")
