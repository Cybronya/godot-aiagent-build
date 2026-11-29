# Source:  https://github.com/OctoD/godot-gameplay-systems/blob/9349931cc7a5/addons/godot_gameplay_systems/interactables/nodes/3d/interaction_raycast_3d.gd
# Repo:    OctoD/godot-gameplay-systems (star 746) | License: MIT | Collected: 2026-10-31
# Commit:  9349931cc7a5
@tool
@icon("res://addons/godot_gameplay_systems/interactables/assets/InteractionRayCast3DIcon.png")
class_name InteractionRayCast3D extends RayCast3D


## Emitted when an [InteractableArea3D] is detected.
signal interactable_detected(interactable: InteractableArea3D)
signal interactable_focus_in(interactable: InteractableArea3D)
signal interactable_focus_out(interactable: InteractableArea3D)


@export_category("Interaction owner")
@export_node_path("InteractionManager") var interaction_manager_path := NodePath()


var manager: Node = null
var interacting := false
var previous_collider: Object = null


func _get_configuration_warnings() -> PackedStringArray:
	if interaction_manager_path == null or interaction_manager_path.is_empty():
		return ["Tag manager path cannot be empty"]
	return []


func _ready() -> void:
	collide_with_areas = true
	manager = get_node(interaction_manager_path)


func _physics_process(delta: float) -> void:
	var collider = get_collider()

	if collider is InteractableArea3D:
		interactable_detected.emit(collider)
		interactable_focus_in.emit(collider)
	elif collider == null and previous_collider != null:
		interactable_focus_out.emit(previous_collider)
		previous_collider = null

	previous_collider = collider
