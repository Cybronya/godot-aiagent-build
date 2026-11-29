# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/plugins/addons/custom_node/heart_plugin.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
@tool
extends EditorPlugin


func _enter_tree() -> void:
	# When this plugin node enters tree, add the custom type.
	var icon: Texture2D = preload("res://addons/custom_node/heart.png")
	add_custom_type("Heart", "Node2D", preload("res://addons/custom_node/heart.gd"), icon)


func _exit_tree() -> void:
	# When the plugin node exits the tree, remove the custom type.
	remove_custom_type("Heart")
