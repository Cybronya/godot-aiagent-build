# Source:  https://github.com/loudsmilestudios/TetraForce/blob/e48e2f3a02dbea022df0f5326f82fe5b760fac81/ui/inventory/entry.gd
# Repo:    loudsmilestudios/TetraForce (star 673) | License: MIT | Collected: 2026-11-29
# Commit:  e48e2f3a02db
extends Panel

var text = "" setget set_text
var selected = false setget set_selected

func set_text(value):
	text = value
	$label.text = value

func set_selected(value):
	selected = value
	if selected:
		grab_focus()
		self_modulate = Color(0.33, 0.33, 0.33, 1)
	else:
		self_modulate = Color(1, 1, 1, 1)
