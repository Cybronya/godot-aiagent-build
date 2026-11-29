# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/core/command/GdUnitCommandScriptEditorRunTests.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name GdUnitCommandScriptEditorRunTests
extends GdUnitCommandScriptEditor


const ID := "Run ScriptEditor Tests"


func _init(test_session_command: GdUnitCommandTestSession) -> void:
	super(ID, GdUnitShortcut.ShortCut.RUN_TESTCASE, test_session_command)
	icon =  GdUnitUiTools.get_icon("Play")


func execute(..._parameters: Array) -> void:
	execute_tests(false)
