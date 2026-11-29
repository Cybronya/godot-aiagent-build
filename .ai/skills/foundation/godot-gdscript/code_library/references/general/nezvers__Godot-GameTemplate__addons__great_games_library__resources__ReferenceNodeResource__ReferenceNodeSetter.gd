# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/resources/ReferenceNodeResource/ReferenceNodeSetter.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
## Node to act as automatic reference assigner for ReferenceNodeResource.
class_name ReferenceNodeSetter
extends Node

## Node to be assigned to Reference resource
@export var reference_node:Node

## Reference resource that will be referencing a Node. If `reference_resource_path` is not empty it will overwrite resource.
@export var reference_resource:ReferenceNodeResource

## If not empty it will overwrite resource.
@export var reference_resource_path:String

## Initializes only if node is able to process in a tree
@export var process_only:bool = false

## Reference is removed when node exits tree
@export var until_tree_exit:bool = true

## Option to remove reference 
@export var signal_node:Node

@export var signal_name:StringName

func _ready()->void:
	if process_only && !can_process():
		return
	
	if !reference_resource_path.is_empty():
		reference_resource = load(reference_resource_path)
	
	assert(reference_resource != null)
	reference_resource.set_reference(reference_node, until_tree_exit)
	
	if signal_node != null:
		signal_node.connect(signal_name, reference_resource.remove_reference.bind(reference_node))
