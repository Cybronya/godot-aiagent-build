# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/top_down/scripts/damage/StatusSetup.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
class_name StatusSetup
extends Node2D

@export var resource_node:ResourceNode
@export var status_list:Array[DamageStatusResource]

var damage_resource:DamageResource

func _ready() -> void:
	# BUG: workaround - https://github.com/godotengine/godot/issues/96181
	status_list = status_list.duplicate()
	
	_setup_status()
	# in case used with PoolNode
	resource_node.ready.connect(_setup_status)

func _setup_status()->void:
	damage_resource = resource_node.get_resource("damage")
	assert(damage_resource != null)
	if damage_resource.store_status.is_connected(_store_status):
		# it is the same DamageResource
		return
	damage_resource.store_status.connect(_store_status)
	for _status:DamageStatusResource in status_list:
		assert(_status != null)
		_status.process(resource_node, null, true)

func _store_status(status_effect:DamageStatusResource)->void:
	status_list.append(status_effect)
