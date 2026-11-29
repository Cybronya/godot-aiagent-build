# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_multimesh/multimesh_main.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
extends Node3D

@onready var world: World = $World


func _ready() -> void:
	ECS.world = world
	# O_MMLifecycleDemo is placed as a child of World/Systems in multimesh_main.tscn
	# so it appears in the editor scene tree. The World auto-registers it from the
	# tree on initialization.


func _process(delta: float) -> void:
	world.process(delta, "physics")
	world.process(delta, "render")


func _physics_process(delta: float) -> void:
	world.process(delta, "gameplay")
