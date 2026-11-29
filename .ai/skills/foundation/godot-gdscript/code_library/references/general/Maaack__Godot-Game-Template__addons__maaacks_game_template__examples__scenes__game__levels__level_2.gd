# Source:  https://github.com/Maaack/Godot-Game-Template/blob/5cc611f7dfcd1850f0f5877c8315dd59a0388938/addons/maaacks_game_template/examples/scenes/game/levels/level_2.gd
# Repo:    Maaack/Godot-Game-Template (star 1709) | License: MIT | Collected: 2026-10-26
# Commit:  5cc611f7dfcd
extends "level.gd"

func _on_lose_area_2d_body_entered(_node: Node2D) -> void:
	level_lost.emit()

func _on_win_area_2d_body_entered(_node: Node2D) -> void:
	level_won.emit(next_level_path)
