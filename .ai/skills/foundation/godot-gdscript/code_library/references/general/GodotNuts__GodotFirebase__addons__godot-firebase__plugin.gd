# Source:  https://github.com/GodotNuts/GodotFirebase/blob/68be88690f8afd1be505f17e16af685bf33572b9/addons/godot-firebase/plugin.gd
# Repo:    GodotNuts/GodotFirebase (star 689) | License: MIT | Collected: 2026-11-29
# Commit:  68be88690f8a
@tool
extends EditorPlugin

func _enable_plugin() -> void:
    add_autoload_singleton("Firebase", "res://addons/godot-firebase/firebase/firebase.tscn")

func _disable_plugin() -> void:
    remove_autoload_singleton("Firebase")
