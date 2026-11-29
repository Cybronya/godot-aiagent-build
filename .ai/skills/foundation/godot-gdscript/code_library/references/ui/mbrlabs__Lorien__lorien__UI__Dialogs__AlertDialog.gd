# Source:  https://github.com/mbrlabs/Lorien/blob/17e32227dfce5477292d9f0a55d6cb07d37a2bb1/lorien/UI/Dialogs/AlertDialog.gd
# Repo:    mbrlabs/Lorien (star 6865) | License: MIT | Collected: 2026-10-27
# Commit:  17e32227dfce
extends AcceptDialog

# ------------------------------------------------------------------------------------------------
func _ready() -> void:
	close_requested.connect(hide)
