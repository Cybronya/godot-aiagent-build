# Source:  https://github.com/ywmaa/Advanced-Movement-System-Godot/blob/bc16f8f621d8c5465bda81bef48235fc08bde35e/addons/AMSG/Components/AttributesComponent/AttributesManager.gd
# Repo:    ywmaa/Advanced-Movement-System-Godot (star 629) | License: MIT | Collected: 2026-11-29
# Commit:  bc16f8f621d8
extends Node
class_name AttributesManager


@export var character : Node
var attributes : Dictionary

func _ready():
	for child in get_children():
		if !(child is GameAttribute):
			assert("Only GameAttribute childs are allowed")
		attributes[child.attribute_name] = child
