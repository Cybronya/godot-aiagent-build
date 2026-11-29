# Source:  https://github.com/gaea-godot/gaea/blob/79461f6491e796bc50939babceb14d34f019a588/addons/gaea/runtime/gaea_runtime.gd
# Repo:    gaea-godot/gaea (star 1663) | License: MIT | Collected: 2026-10-28
# Commit:  79461f6491e7
@tool
extends EditorPlugin


var _custom_project_settings: GaeaProjectSettings


func _enter_tree() -> void:
	_custom_project_settings = GaeaProjectSettings.new()
	_custom_project_settings.add_settings()


func _exit_tree() -> void:
	_custom_project_settings.remove_settings()
