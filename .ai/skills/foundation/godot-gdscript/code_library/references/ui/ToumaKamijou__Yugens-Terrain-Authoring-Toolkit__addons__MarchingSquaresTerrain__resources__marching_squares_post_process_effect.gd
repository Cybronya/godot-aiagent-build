# Source:  https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/addons/MarchingSquaresTerrain/resources/marching_squares_post_process_effect.gd
# Repo:    ToumaKamijou/Yugens-Terrain-Authoring-Toolkit (star 663) | License: MIT | Collected: 2026-11-29
# Commit:  5a46446e757d
@tool
extends Resource
class_name MarchingSquaresPostProcessEffect


enum Target { TERRAIN, GRASS, BOTH }


@export var enabled : bool = false
@export var effect_name : String = ""
@export var target : Target = Target.TERRAIN
@export var shader : Shader
@export var material_override : Material


func build_runtime_material() -> Material:
	if material_override != null:
		return material_override.duplicate(true)
	if shader != null:
		var material := ShaderMaterial.new()
		material.shader = shader
		return material
	return null


func has_source() -> bool:
	return material_override != null or shader != null
