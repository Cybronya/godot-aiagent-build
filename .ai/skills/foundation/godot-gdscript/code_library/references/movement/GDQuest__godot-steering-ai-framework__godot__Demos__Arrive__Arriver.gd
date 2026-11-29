# Source:  https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/Arrive/Arriver.gd
# Repo:    GDQuest/godot-steering-ai-framework (star 1588) | License: MIT | Collected: 2026-10-26
# Commit:  9d7cf0deff80
extends CharacterBody2D

var agent := await GSAICharacterBody2DAgent.new(self)
var target := GSAIAgentLocation.new()
var arrive := GSAIArrive.new(agent, target)
var _accel := GSAITargetAcceleration.new()

var _velocity := Vector2()
var _drag := 0.1

func _physics_process(delta: float) -> void:
	arrive.calculate_steering(_accel)
	agent._apply_steering(_accel, delta)


func setup(
	linear_speed_max: float,
	linear_acceleration_max: float,
	arrival_tolerance: float,
	deceleration_radius: float
) -> void:
	agent.linear_speed_max = linear_speed_max
	agent.linear_acceleration_max = linear_acceleration_max
	agent.linear_drag_percentage = _drag
	arrive.deceleration_radius = deceleration_radius
	arrive.arrival_tolerance = arrival_tolerance
	target.position = agent.position
