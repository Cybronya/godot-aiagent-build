# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/kanban_tasks/view/edit_context.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
@tool
extends Node

## Global stuff for the view system.


const __Filter := preload("filter.gd")
const __SettingData := preload("../data/settings.gd")

signal filter_changed()
signal save_board()
signal create_board()
signal reload_board()

## The currently active filter.
var filter: __Filter = null:
	set(value):
		filter = value
		filter_changed.emit()

## The undo redo for task operations.
var undo_redo := UndoRedo.new()

## uuid of the object that should have focus. This is used to persist focus
## when updating some views.
var focus: String = ""

## Settings that are not tied to the board.
var settings := __SettingData.new()
