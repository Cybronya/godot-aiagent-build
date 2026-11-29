# Source:  https://github.com/gdquest-demos/godot-open-rpg/blob/d59f2f71bc046ac53239a4e590861269e7100a36/src/field/map.gd
# Repo:    gdquest-demos/godot-open-rpg (star 3028) | License: MIT | Collected: 2026-10-26
# Commit:  d59f2f71bc04
@tool
extends Node2D

## The map defines the properties of the playable grid, which will be applied on _ready to the
## [Gameboard]. These properties usually correspond to one or multiple tilesets.
@export var gameboard_properties: GameboardProperties:
	set(value):
		gameboard_properties = value
		
		if not is_inside_tree():
			await ready
		
		_debug_boundaries.gameboard_properties = gameboard_properties 

@onready var _debug_boundaries: DebugGameboardBoundaries = $Overlay/DebugBoundaries

func _ready() -> void:
	if not Engine.is_editor_hint():
		Camera.gameboard_properties = gameboard_properties
		Gameboard.properties = gameboard_properties
		
		# Gamepieces need to be registered according to which cells they currently occupy.
		# Gamepieces may not overlap, and only the first gamepiece registered to a given cell will
		# be kept.
		#for gamepiece: Gamepiece in find_children("*", "Gamepiece"):
			#var cell: = Gameboard.get_cell_under_node(gamepiece)
			#gamepiece.position = Gameboard.cell_to_pixel(cell)
			#
			#if GamepieceRegistry.register(gamepiece, cell) == false:
				#gamepiece.queue_free()
