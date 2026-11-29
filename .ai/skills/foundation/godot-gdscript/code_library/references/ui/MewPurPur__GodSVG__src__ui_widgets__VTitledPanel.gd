# Source:  https://github.com/MewPurPur/GodSVG/blob/52ad7944fcf981e80aee50b97022617a8b898905/src/ui_widgets/VTitledPanel.gd
# Repo:    MewPurPur/GodSVG (star 2784) | License: MIT | Collected: 2026-10-28
# Commit:  52ad7944fcf9
@icon("res://no_export/class_icons/VTitledPanel.svg")
class_name VTitledPanel extends TitledPanel

func _get_minimum_size() -> Vector2:
	return _get_minimum_size_common_logic(true)

func _notification(what: int) -> void:
	_notification_common_logic(what, true)
