# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Modules/Character/DefaultAnimations/fade_in_out.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
extends DialogicAnimation

func animate() -> void:

	var modulation_property := get_modulation_property()
	var end_modulation_alpha := 1.0

	if is_reversed:
		end_modulation_alpha = 0.0

	else:
		var original_modulation: Color = node.get(modulation_property)
		original_modulation.a = 0.0
		node.set(modulation_property, original_modulation)

	var tween := (node.create_tween() as Tween)
	if is_reversed:
		tween.set_ease(Tween.EASE_IN)
	else:
		tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(node, modulation_property + ":a", end_modulation_alpha, time)

	await tween.finished
	finished_once.emit()


func _get_named_variations() -> Dictionary:
	return {
		"fade in": {"reversed": false, "type": AnimationType.IN},
		"fade out": {"reversed": true, "type": AnimationType.OUT},
		"fade cross": {"type": AnimationType.CROSSFADE},
	}

