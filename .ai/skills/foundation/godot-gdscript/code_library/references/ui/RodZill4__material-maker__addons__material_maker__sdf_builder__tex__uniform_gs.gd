# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/addons/material_maker/sdf_builder/tex/uniform_gs.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends "res://addons/material_maker/sdf_builder/tex/fbm.gd"


func _ready():
	pass # Replace with function body.

func get_parameter_defs():
	return [
		{ label="Value", name="value", type="float", min=0.0, max=1.0, step=0.01, default=1.0 }		]

func get_includes():
	return [ ]

func get_color_code_gs(ctxt : Dictionary = { uv="$uv" }) -> String:
		return "$value"
