# Source:  https://github.com/GodotVR/godot-xr-tools/blob/6c6189bdfcdf855052ef1aeb9f3e0ec4c7a7eb60/addons/godot-xr-tools/objects/highlight/highlight_visible.gd
# Repo:    GodotVR/godot-xr-tools (star 740) | License: MIT | Collected: 2026-10-31
# Commit:  6c6189bdfcdf
@tool
class_name XRToolsHighlightVisible
extends Node3D

var _parent: Node


# When the node enters the scene tree for the first time.
func _ready() -> void:
	# Get the parent node
	_parent = get_parent()

	# Turn off until requested
	if not Engine.is_editor_hint():
		visible = false

	# Hook the highlight update
	if _parent.has_signal("highlight_updated"):
		_parent.highlight_updated.connect(_on_highlight_updated)


# Verifies the node
func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()

	# Verify parent supports highlighting
	if not _parent or not _parent.has_signal("highlight_updated"):
		warnings.append("Parent does not support highlighting")

	return warnings


## Adds support for [method is_xr_class] on XRTools classes
func is_xr_class(xr_name: String) -> bool:
	return xr_name == "XRToolsHighlightVisible"


# When the pickable highlight changes
func _on_highlight_updated(_pickable: Node3D, enable: bool) -> void:
	visible = enable
