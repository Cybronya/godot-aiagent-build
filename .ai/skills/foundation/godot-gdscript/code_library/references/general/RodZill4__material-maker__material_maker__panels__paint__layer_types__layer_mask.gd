# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/panels/paint/layer_types/layer_mask.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends MMLayer
class_name MMMaskLayer

var mask : Texture2D

func get_layer_type() -> int:
	return LAYER_MASK

func duplicate():
	var layer = super.duplicate()
	return layer

func get_channels() -> Array:
	return [ "mask" ]
