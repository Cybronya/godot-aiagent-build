# Source:  https://github.com/GodotNuts/GodotFirebase/blob/68be88690f8afd1be505f17e16af685bf33572b9/addons/godot-firebase/remote_config/remote_config.gd
# Repo:    GodotNuts/GodotFirebase (star 689) | License: MIT | Collected: 2026-11-29
# Commit:  68be88690f8a
class_name RemoteConfig
extends RefCounted

var default_config = {}

func _init(values : Dictionary) -> void:
	default_config = values
	
func get_value(key : String) -> Variant:
	if default_config.has(key):
		return default_config[key]
	
	Firebase._printerr("Remote config does not contain key: " + key)
	return null
