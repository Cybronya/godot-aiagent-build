# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Modules/Character/DefaultAnimations/slide_left_in_out.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
extends DialogicAnimation


func animate() -> void:
	var tween := (node.create_tween() as Tween)
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

	var end_position_x: float = base_position.x + node.get_parent().global_position.x

	if is_reversed:
		end_position_x = - get_node_size().x + get_node_origin().x
		tween.set_ease(Tween.EASE_IN)

	else:
		node.global_position.x = -get_node_size().x + get_node_origin().x

	tween.tween_property(node, 'global_position:x', end_position_x, time)

	await tween.finished
	finished_once.emit()


func _get_named_variations() -> Dictionary:
	return {
		"slide from left": {"reversed": false, "type": AnimationType.IN},
		"slide to left": {"reversed": true, "type": AnimationType.OUT},
	}
