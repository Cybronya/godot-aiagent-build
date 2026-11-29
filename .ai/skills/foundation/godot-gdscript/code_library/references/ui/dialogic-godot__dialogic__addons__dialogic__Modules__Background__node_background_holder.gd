# Source:  https://github.com/dialogic-godot/dialogic/blob/701b67bbe60114e010476d1685f7de1261091c29/addons/dialogic/Modules/Background/node_background_holder.gd
# Repo:    dialogic-godot/dialogic (star 6121) | License: MIT | Collected: 2026-10-26
# Commit:  701b67bbe601
class_name DialogicNode_BackgroundHolder
extends ColorRect


func _ready() -> void:
	add_to_group('dialogic_background_holders')
