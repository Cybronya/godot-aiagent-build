# Source:  https://github.com/GodotNuts/GodotFirebase/blob/68be88690f8afd1be505f17e16af685bf33572b9/addons/http-sse-client/httpsseclient_plugin.gd
# Repo:    GodotNuts/GodotFirebase (star 689) | License: MIT | Collected: 2026-11-29
# Commit:  68be88690f8a
@tool
extends EditorPlugin

func _enter_tree():
    add_custom_type("HTTPSSEClient", "Node", preload("HTTPSSEClient.gd"), preload("icon.png"))

func _exit_tree():
    remove_custom_type("HTTPSSEClient")
