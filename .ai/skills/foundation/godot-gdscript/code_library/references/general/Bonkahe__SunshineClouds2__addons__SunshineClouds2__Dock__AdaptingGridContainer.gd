# Source:  https://github.com/Bonkahe/SunshineClouds2/blob/a73a80b08fb37b255f8f10d49debd71e5541bd70/addons/SunshineClouds2/Dock/AdaptingGridContainer.gd
# Repo:    Bonkahe/SunshineClouds2 (star 643) | License: MIT | Collected: 2026-11-29
# Commit:  a73a80b08fb3
@tool
extends GridContainer

@export var TargetColumnCount : int = 1
@export var MinimumColumnSize : float = 100.0

func _enter_tree() -> void:
	if (!self.resized.is_connected(OnSizeChange.bind())):
		self.resized.connect(OnSizeChange.bind())

func OnSizeChange():
	if (TargetColumnCount <= 0):
		TargetColumnCount = 0
	
	var width = size.x
	var newColumnCount : int = clamp(floor(width / MinimumColumnSize), 1, TargetColumnCount)
	columns = newColumnCount
