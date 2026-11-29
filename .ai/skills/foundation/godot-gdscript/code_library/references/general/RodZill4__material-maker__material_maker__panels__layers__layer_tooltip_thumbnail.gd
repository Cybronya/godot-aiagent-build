# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/material_maker/panels/layers/layer_tooltip_thumbnail.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends ColorRect

func init(layer, channel : String) -> void:
	$Label.text = channel
	material.set_shader_parameter("tex", layer.get(channel))

func init_mr(layer, channel : String, element : String, text : String) -> void:
	$Label.text = text
	material.shader = load("res://material_maker/panels/layers/layer_tooltip_thumbnail_"+element+".shader")
	material.set_shader_parameter("tex", layer.get(channel))
