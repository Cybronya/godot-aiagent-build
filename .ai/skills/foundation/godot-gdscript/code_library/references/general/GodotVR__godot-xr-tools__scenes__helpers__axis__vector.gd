# Source:  https://github.com/GodotVR/godot-xr-tools/blob/6c6189bdfcdf855052ef1aeb9f3e0ec4c7a7eb60/scenes/helpers/axis/vector.gd
# Repo:    GodotVR/godot-xr-tools (star 740) | License: MIT | Collected: 2026-10-31
# Commit:  6c6189bdfcdf
@tool
extends Node3D

@export var color : Color = Color(1.0, 1.0, 1.0, 1.0):
	set(value):
		color = value
		if is_inside_tree():
			_on_color_changed()

@export_flags_3d_render var layers = 7:
	set(value):
		layers = value
		if is_inside_tree():
			_on_layers_changed()


func _on_color_changed():
	var material : StandardMaterial3D = $Stem.material_override
	material.albedo_color = color


func _on_layers_changed():
	if not layers:
		push_error("Unset layers on ", get_path())
		return

	$Stem.layers = layers
	$Head.layers = layers


func _ready():
	_on_color_changed()
	_on_layers_changed()
