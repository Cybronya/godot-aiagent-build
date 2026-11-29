# Source:  https://github.com/GDQuest/godot-steering-ai-framework/blob/9d7cf0deff805d8f2a5316c33f3c85cffa3376a7/godot/Demos/Arrive/ArriveDemo.gd
# Repo:    GDQuest/godot-steering-ai-framework (star 1588) | License: MIT | Collected: 2026-10-26
# Commit:  9d7cf0deff80
extends Node

@export_range(0, 3200, 100) var linear_speed_max := 800.0: set = set_linear_speed_max
@export_range(0, 10000, 100) var linear_acceleration_max := 80.0: set = set_linear_acceleration_max
@export_range(0, 100, 0.1) var arrival_tolerance := 25.0: set = set_arrival_tolerance
@export_range(0, 500, 10) var deceleration_radius := 125.0: set = set_deceleration_radius

@onready var arriver := $Arriver
@onready var target_drawer := $TargetDrawer


func _ready() -> void:
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	
	arriver.setup(linear_speed_max, linear_acceleration_max, arrival_tolerance, deceleration_radius)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		arriver.target.position = Vector3(event.position.x, event.position.y, 0)
		target_drawer.queue_redraw()


func set_arrival_tolerance(value: float) -> void:
	arrival_tolerance = value
	if not is_inside_tree():
		return

	arriver.arrive.arrival_tolerance = value


func set_deceleration_radius(value: float) -> void:
	deceleration_radius = value
	if not is_inside_tree():
		return

	arriver.arrive.deceleration_radius = value


func set_linear_speed_max(value: float) -> void:
	linear_speed_max = value
	if not is_inside_tree():
		return

	arriver.agent.linear_speed_max = value


func set_linear_acceleration_max(value: float) -> void:
	linear_acceleration_max = value
	if not is_inside_tree():
		return

	arriver.agent.linear_acceleration_max = value
