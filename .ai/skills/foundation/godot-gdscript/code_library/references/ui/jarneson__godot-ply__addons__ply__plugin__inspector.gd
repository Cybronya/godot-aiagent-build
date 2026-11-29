# Source:  https://github.com/jarneson/godot-ply/blob/4457a19e0316aeabcf81badfb7e0b906410a97b9/addons/ply/plugin/inspector.gd
# Repo:    jarneson/godot-ply (star 427) | License: MIT | Collected: 2026-11-29
# Commit:  4457a19e0316
@tool
extends EditorInspectorPlugin

const PlyEditor = preload("res://addons/ply/nodes/ply.gd")
const InspectorControl = preload("res://addons/ply/gui/inspector/inspector.tscn")

var plugin


func _init(p):
	plugin = p


func _can_handle(o: Object) -> bool:
	return o is PlyEditor


func _parse_begin(o: Object) -> void:
	var inst = InspectorControl.instantiate()
	inst.plugin = plugin
	add_custom_control(inst)
