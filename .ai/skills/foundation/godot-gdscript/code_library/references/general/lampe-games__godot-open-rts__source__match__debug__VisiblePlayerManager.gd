# Source:  https://github.com/lampe-games/godot-open-rts/blob/a628ad3bb6a9a903587a181a7ee3300dbf735e81/source/match/debug/VisiblePlayerManager.gd
# Repo:    lampe-games/godot-open-rts (star 1136) | License: MIT | Collected: 2026-10-29
# Commit:  a628ad3bb6a9
extends PanelContainer

@onready var _match = find_parent("Match")

@onready var _visible_player = find_child("VisiblePlayerSpinBox")


func _ready():
	await _match.ready
	if (
		_match.settings.visibility
		in [_match.settings.Visibility.FULL, _match.settings.Visibility.ALL_PLAYERS]
	):
		_visible_player.editable = false
	_visible_player.value = get_tree().get_nodes_in_group("players").find(_match.visible_player)
	_visible_player.value_changed.connect(_on_visible_player_spin_box_value_changed)


func _on_visible_player_spin_box_value_changed(value):
	var players = get_tree().get_nodes_in_group("players")
	_match.visible_player = players[value] if value >= 0 and value < players.size() else null
