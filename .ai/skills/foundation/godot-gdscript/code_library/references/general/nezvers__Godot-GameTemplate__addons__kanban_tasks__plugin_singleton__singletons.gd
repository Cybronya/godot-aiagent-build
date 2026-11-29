# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/kanban_tasks/plugin_singleton/singletons.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
extends Object

## Allows the registration of anonymous singletons into the scene tree.


const HOLDER_NAME: String = "PluginSingletons"


static func instance_of(p_script: Script, requester: Node) -> Variant:
	var holder: Node = requester.get_tree().get_root().get_node_or_null(HOLDER_NAME)

	if not is_instance_valid(holder):
		holder = Node.new()
		holder.name = HOLDER_NAME
		requester.get_tree().get_root().add_child(holder)

	for child in holder.get_children():
		if child.get_script() == p_script:
			return child

	var instance: Node = p_script.new()
	holder.add_child(instance)
	return instance
