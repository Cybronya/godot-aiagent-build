# Source:  https://github.com/ywmaa/Advanced-Movement-System-Godot/blob/bc16f8f621d8c5465bda81bef48235fc08bde35e/addons/AMSG/Components/AttributesComponent/GameAttribute.gd
# Repo:    ywmaa/Advanced-Movement-System-Godot (star 629) | License: MIT | Collected: 2026-11-29
# Commit:  bc16f8f621d8
extends Node
class_name GameAttribute


@onready var attributes_manager : AttributesManager = get_parent()

@export_category("Attribute")
## Is the attribute name
@export var attribute_name : String
## Is the attribute minimum value
@export var minimum_value : float
## Is the attribute maximum value
@export var maximum_value : float
## Is the attribute initial value
@export var current_value : float : 
	set(v):
		set_attribute(current_value, v)
		current_value = v
var can_use:bool = true


func set_attribute(prev_v, current_v):
	pass

