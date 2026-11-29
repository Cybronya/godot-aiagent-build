# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_sheep_herding/main.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
extends Node

@onready var world: World = $World


func _ready() -> void:
	ECS.world = world
	# Observers (O_Penned, O_SheepEnteredPen) live under World/Systems in the
	# editor tree and are auto-registered by World on initialization.


func _physics_process(delta: float) -> void:
	world.process(delta, "sim")
