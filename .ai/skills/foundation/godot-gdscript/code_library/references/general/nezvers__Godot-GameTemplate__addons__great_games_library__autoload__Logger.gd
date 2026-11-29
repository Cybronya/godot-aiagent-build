# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/autoload/Logger.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
extends Node

var log_path:String = "user://log_file.txt"

func _ready()->void:
	if FileAccess.file_exists(log_path):
		DirAccess.remove_absolute(log_path)
	var _log_txt:FileAccess = FileAccess.open(log_path, FileAccess.WRITE)

func log_file(text:String)->void:
	if !FileAccess.file_exists(log_path):
		return
	var log_txt:FileAccess = FileAccess.open(log_path, FileAccess.READ_WRITE)
	log_txt.seek_end(0)
	log_txt.store_line(text)
