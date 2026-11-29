# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/widgets/file_picker_button/file_picker_button.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends Button
class_name FilePickerButton

var mode = FileDialog.FILE_MODE_OPEN_FILE
var path : String = "": set = set_path
var filters : PackedStringArray = PackedStringArray()

signal file_selected(f)

func _ready() -> void:
	if ! is_connected("pressed", Callable(self, "_on_Control_pressed")):
		connect("pressed", Callable(self, "_on_Control_pressed"))

func set_mode(m):
	mode = m

func set_path(p : String) -> void:
	if not icon:
		path = p
		text = path.get_file()

func add_filter(f : String) -> void:
	filters.append(f)

func _on_Control_pressed() -> void:
	var dialog = preload("res://material_maker/windows/file_dialog/file_dialog.tscn").instantiate()
	dialog.min_size = Vector2i(500, 500)
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.file_mode = mode
	dialog.current_dir = path.get_base_dir()
	for f in filters:
		dialog.add_filter(f)
	var files = await dialog.select_files()
	if files.size() == 1:
		set_path(files[0])
		emit_signal("file_selected", files[0])
