# Source:  https://github.com/nezvers/Godot-GameTemplate/blob/d5d8d15887423b3a8acf0502efb6271c600a80bc/addons/great_games_library/static/PhysicsHelper/PhysicsHelper.gd
# Repo:    nezvers/Godot-GameTemplate (star 1670) | License: MIT | Collected: 2026-10-26
# Commit:  d5d8d1588742
class_name PhysicsHelper
extends Node

## Create a physics body with a single function call that shows all needed information in one place.
static func body_create_2d(space:RID, collision_layer:int, collision_mask:int, shape:Shape2D, transform:Transform2D, body_mode:PhysicsServer2D.BodyMode, instance_id:int)->RID:
	var body:RID = PhysicsServer2D.body_create()
	PhysicsServer2D.body_set_space(body, space)
	PhysicsServer2D.body_set_collision_layer(body, collision_layer)
	PhysicsServer2D.body_set_collision_mask(body, collision_mask)
	PhysicsServer2D.body_add_shape(body, shape.get_rid(), transform)
	PhysicsServer2D.body_set_mode(body, body_mode)
	PhysicsServer2D.body_set_omit_force_integration(body, true)
	PhysicsServer2D.body_attach_object_instance_id(body, instance_id)
	return body

## Calculate impulse Vector2 for delta time amount
static func get_impulse_accelerated(velocity:Vector2, target_velocity:Vector2, acceleration:float, delta:float)->Vector2:
	var direction:Vector2 = target_velocity - velocity 
	var distance:float = direction.length()
	acceleration = delta * acceleration
	var ratio:float = 0
	if distance > 0.0:
		ratio = min(acceleration / distance, 1.0)
	return (direction * ratio)
