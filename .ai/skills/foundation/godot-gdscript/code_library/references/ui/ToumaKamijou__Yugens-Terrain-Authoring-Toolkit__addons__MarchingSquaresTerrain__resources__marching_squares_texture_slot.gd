# Source:  https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/addons/MarchingSquaresTerrain/resources/marching_squares_texture_slot.gd
# Repo:    ToumaKamijou/Yugens-Terrain-Authoring-Toolkit (star 663) | License: MIT | Collected: 2026-11-29
# Commit:  5a46446e757d
@tool
extends Resource
class_name MarchingSquaresTextureSlot


# Whether this slot is shown in the UI/selectors.
@export var active : bool = true

@export var texture : Texture2D
@export var scale : float = 1.0
@export var albedo : Color = Color(1, 1, 1, 0)

# Grass system (only used by first few slots currently)
@export var grass_texture : Texture2D
@export var has_grass : bool = false
