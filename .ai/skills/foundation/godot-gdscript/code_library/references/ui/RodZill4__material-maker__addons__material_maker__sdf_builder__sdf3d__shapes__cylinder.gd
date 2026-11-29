# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/addons/material_maker/sdf_builder/sdf3d/shapes/cylinder.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends "res://addons/material_maker/sdf_builder/sdf3d/boolean/union.gd"

@export var shape : int # (int, "Cylinder", "Capsule", "Pyramid", "Cone")

const INCLUDES : Array = [
	[ "rotate", "sdf3d_cylinder" ],
	[ "rotate", "sdf3d_capsule2" ],
	[ "rotate", "sdf3d_pyramid" ],
	[ "rotate", "sdf3d_cone2" ]
]
const FUNCTIONS : Array = [
	"sdCylinder(%s, $height, $radius)",
	"sdCapsule(%s, $height, $radius)",
	"sdPyramid(0.5*%s/$radius, $height/$radius)*$radius*2.0",
	"sdCone(vec3(0.0, $height, 0.0)-%s, vec2($radius, 2.0*$height))"
]

func _ready():
	pass # Replace with function body.

func get_parameter_defs():
	return [
		{ label="Position.x", name="position_x", type="float", min=-1.0, max=1.0, step=0.01, default=0.0 },
		{ label="Position.y", name="position_y", type="float", min=-1.0, max=1.0, step=0.01, default=0.0 },
		{ label="Position.z", name="position_z", type="float", min=-1.0, max=1.0, step=0.01, default=0.0 },
		{ label="Rotation.x", name="angle_x", type="float", min=-180.0, max=180.0, step=0.01, default=0.0 },
		{ label="Rotation.y", name="angle_y", type="float", min=-180.0, max=180.0, step=0.01, default=0.0 },
		{ label="Rotation.z", name="angle_z", type="float", min=-180.0, max=180.0, step=0.01, default=0.0 },
		{ label="Axis", name="axis", type="enum", values=[{ name="X", value="xyz" }, { name="Y", value="yzx" }, { name="Z", value="zxy" }], default=0 },
		{ label="Scale", name="scale", type="float", min=-1.0, max=1.0, step=0.01, default=1.0 },
		{ label="Height", name="height", type="float", min=0.0, max=1.0, step=0.01, default=0.5 },
		{ label="Radius", name="radius", type="float", min=0.0, max=1.0, step=0.01, default=0.5 }
	]

func get_includes():
	return INCLUDES[shape]

func shape_code(scene : Dictionary, uv : String = "$uv") -> String:
	return FUNCTIONS[shape] % [ uv+".$axis" ]
