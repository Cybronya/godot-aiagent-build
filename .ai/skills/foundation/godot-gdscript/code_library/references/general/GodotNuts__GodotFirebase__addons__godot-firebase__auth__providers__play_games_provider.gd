# Source:  https://github.com/GodotNuts/GodotFirebase/blob/68be88690f8afd1be505f17e16af685bf33572b9/addons/godot-firebase/auth/providers/play_games_provider.gd
# Repo:    GodotNuts/GodotFirebase (star 689) | License: MIT | Collected: 2026-11-29
# Commit:  68be88690f8a
# auth/providers/play_games_provider.gd
class_name PlayGamesProvider
extends AuthProvider

func _init() -> void:
	provider_id = "playgames.google.com"
	should_exchange = false
