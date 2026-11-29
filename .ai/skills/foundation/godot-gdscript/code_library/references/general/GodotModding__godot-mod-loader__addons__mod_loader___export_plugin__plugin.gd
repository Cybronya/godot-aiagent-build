# Source:  https://github.com/GodotModding/godot-mod-loader/blob/2fbf7b0671aec9e1999617055e40c275214d3ae9/addons/mod_loader/_export_plugin/plugin.gd
# Repo:    GodotModding/godot-mod-loader (star 704) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  2fbf7b0671ae
@tool
extends EditorPlugin


var _export_plugin: EditorExportPlugin


func _enter_tree():
	_export_plugin = preload("res://addons/mod_loader/_export_plugin/export_plugin.gd").new()
	add_export_plugin(_export_plugin)


func _exit_tree() -> void:
	remove_export_plugin(_export_plugin)
