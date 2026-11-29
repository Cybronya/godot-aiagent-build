# Source:  https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/scripts/demo_scene.gd
# Repo:    ToumaKamijou/Yugens-Terrain-Authoring-Toolkit (star 663) | License: MIT | Collected: 2026-11-29
# Commit:  5a46446e757d
extends Node3D


@onready var world_environment : WorldEnvironment = $SubViewportContainer/SubViewport/WorldEnvironment


func _ready() -> void:
	world_environment.environment.background_mode = Environment.BG_CLEAR_COLOR
	RenderingServer.set_default_clear_color(Color.BLACK)
