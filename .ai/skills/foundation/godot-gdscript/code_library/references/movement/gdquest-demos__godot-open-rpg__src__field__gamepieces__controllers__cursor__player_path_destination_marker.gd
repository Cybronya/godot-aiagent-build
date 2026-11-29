# Source:  https://github.com/gdquest-demos/godot-open-rpg/blob/d59f2f71bc046ac53239a4e590861269e7100a36/src/field/gamepieces/controllers/cursor/player_path_destination_marker.gd
# Repo:    gdquest-demos/godot-open-rpg (star 3028) | License: MIT | Collected: 2026-10-26
# Commit:  d59f2f71bc04
extends Sprite2D


func _ready() -> void:
	Player.player_path_set.connect(
		func(gamepiece: Gamepiece, destination_cell: Vector2i) -> void:
			if not gamepiece.arrived.is_connected(_on_gp_arrived):
				gamepiece.arrived.connect(_on_gp_arrived, CONNECT_ONE_SHOT)
			position = Gameboard.cell_to_pixel(destination_cell)
			#show()
	)


func _on_gp_arrived() -> void:
	hide()
