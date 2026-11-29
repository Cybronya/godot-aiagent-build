# Source:  https://github.com/ToumaKamijou/Yugens-Terrain-Authoring-Toolkit/blob/5a46446e757d8a57ea42621a6fa77adcfd568e41/addons/MarchingSquaresTerrain/editor/tools/scripts/marching_squares_tool.gd
# Repo:    ToumaKamijou/Yugens-Terrain-Authoring-Toolkit (star 663) | License: MIT | Collected: 2026-11-29
# Commit:  5a46446e757d
@icon("uid://b0dphglel57ak")
extends Resource
class_name MarchingSquaresTool


# Tool data
@export var icon : CompressedTexture2D
@export var label : String
@export_multiline var tooltip : String
@export var attributes : MarchingSquaresToolAttributeSettings
