# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/loading/serialization/gui.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends VBoxContainer


func _ready() -> void:
	# Don't allow loading files that don't exist yet.
	($SaveLoad/LoadConfigFile as Button).disabled = not FileAccess.file_exists("user://save_config_file.ini")
	($SaveLoad/LoadJSON as Button).disabled = not FileAccess.file_exists("user://save_json.json")


func _on_open_user_data_folder_pressed() -> void:
	OS.shell_open(ProjectSettings.globalize_path("user://"))
