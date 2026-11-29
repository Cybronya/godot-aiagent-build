# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Example%20Assets/already_read_indicator.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
extends Control

func _ready() -> void:
	if DialogicUtil.autoload().has_subsystem('History'):
		DialogicUtil.autoload().History.visited_event.connect(_on_visited_event)
		DialogicUtil.autoload().History.unvisited_event.connect(_on_not_read_event)

func _on_visited_event() -> void:
	show()

func _on_not_read_event() -> void:
	hide()
