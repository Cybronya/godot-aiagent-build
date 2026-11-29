# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/3d/ik/addons/sade/plugin_main.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
@tool
extends EditorPlugin

func _enter_tree():
	# Plugin Initialization here!
	add_custom_type("IK_LookAt", "Node3D", preload("ik_look_at.gd"), preload("ik_look_at.png"))
	add_custom_type("IK_FABRIK", "Node3D", preload("ik_fabrik.gd"), preload("ik_fabrik.png"))


func _exit_tree():
	# Plugin Clean-up here!
	remove_custom_type("IK_LookAt")
	remove_custom_type("IK_FABRIK")
