# Source:  https://github.com/HungryProton/scatter/blob/7198cc00078ebde61307578137c3f35223c6e438/addons/proton_scatter/src/modifiers/debug_modifier.gd
# Repo:    HungryProton/scatter (star 3017) | License: MIT | Collected: 2026-10-28
# Commit:  7198cc00078e
@tool
extends "base_modifier.gd"


@export var amount := 10
@export var curve := Curve.new()


func _init() -> void:
	display_name = "Debug Modifier"
	category = "Debug"

	documentation.add_paragraph("Only exists for debug purposes")


func _process_transforms(transforms, domain, random_seed) -> void:
	pass

