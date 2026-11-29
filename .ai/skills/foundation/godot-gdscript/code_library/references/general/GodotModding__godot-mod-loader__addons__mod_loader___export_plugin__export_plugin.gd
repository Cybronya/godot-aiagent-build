# Source:  https://github.com/GodotModding/godot-mod-loader/blob/2fbf7b0671aec9e1999617055e40c275214d3ae9/addons/mod_loader/_export_plugin/export_plugin.gd
# Repo:    GodotModding/godot-mod-loader (star 704) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  2fbf7b0671ae
extends EditorExportPlugin


static var hook_pre_processor: _ModLoaderModHookPreProcessor

func _get_name() -> String:
	return "Godot Mod Loader Export Plugin"


func _export_begin(features: PackedStringArray, is_debug: bool, path: String, flags: int) -> void:
	hook_pre_processor = _ModLoaderModHookPreProcessor.new()
	hook_pre_processor.process_begin()


func _export_file(path: String, type: String, features: PackedStringArray) -> void:
	if path.begins_with("res://addons") or path.begins_with("res://mods-unpacked"):
		return

	if type != "GDScript":
		return

	skip()
	add_file(
		path,
		hook_pre_processor.process_script(path, true).to_utf8_buffer(),
		false
	)
