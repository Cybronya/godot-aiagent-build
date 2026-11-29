# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/nodes/ResourceNode/ResourceNodeItem.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
## Data entry for ResourceNode, because Inspector is not fun.
class_name ResourceNodeItem
extends Resource

## Reference to a SaveableResource
@export var resource:SaveableResource

## Marks resource to be duplicated when a new ResourceNode is created
@export var make_unique:bool

@export_multiline var description:String

## Reference to actually used resource that probably is a duplicate
var value:SaveableResource
