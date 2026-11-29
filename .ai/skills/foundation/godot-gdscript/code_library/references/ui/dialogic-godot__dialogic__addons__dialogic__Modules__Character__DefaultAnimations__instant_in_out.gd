# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Modules/Character/DefaultAnimations/instant_in_out.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
extends DialogicAnimation

func animate() -> void:
	await node.get_tree().process_frame
	finished.emit()


func _get_named_variations() -> Dictionary:
	return {
		"instant in": {"reversed": false, "type": AnimationType.IN},
		"instant out": {"reversed": true, "type": AnimationType.OUT},
	}
