# Source:  https://github.com/godot-gdunit-labs/gdUnit4/blob/e031bd41368135246d1e9bedb4e9556d39cc026f/addons/gdUnit4/src/core/command/GdUnitCommandInspectorDebugTests.gd
# Repo:    godot-gdunit-labs/gdUnit4 (star 1283) | License: MIT | Collected: 2026-10-29
# Commit:  e031bd413681
class_name GdUnitCommandInspectorDebugTests
extends GdUnitCommandTestSession

const GdUnitInspectorTreeMainPanel := preload("res://addons/gdUnit4/src/ui/parts/GdUnitInspectorTreeMainPanel.gd")
const ID := "Debug Inspector Tests"


func _init() -> void:
	super(ID, GdUnitShortcut.ShortCut.RERUN_TESTS_DEBUG)
	icon = GdUnitUiTools.get_icon("PlayStart")


func execute(..._parameters: Array) -> void:
	var base_control := EditorInterface.get_base_control()
	var inspector: GdUnitInspectorTreeMainPanel = base_control.get_meta("GdUnit4Inspector")
	var selected_item := inspector._tree.get_selected()
	var tests_to_execute := inspector.collect_test_cases(selected_item)

	super.execute(tests_to_execute, true)
