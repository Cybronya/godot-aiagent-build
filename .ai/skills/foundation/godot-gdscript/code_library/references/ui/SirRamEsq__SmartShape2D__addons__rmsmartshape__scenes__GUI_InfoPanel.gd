# Source:  https://github.com/SirRamEsq/SmartShape2D/blob/9617190250d017529519ef3a6af279ea96a42efd/addons/rmsmartshape/scenes/GUI_InfoPanel.gd
# Repo:    SirRamEsq/SmartShape2D (star 1761) | License: MIT | Collected: 2026-10-29
# Commit:  9617190250d0
@tool
extends PanelContainer
class_name SS2D_PointInfoPanel


@onready var idx_label: Label = %IDX
@onready var tex_label: Label = %Tex
@onready var width_label: Label = %Width
@onready var flip_label: Label = %Flip


func set_idx(i: int) -> void:
	idx_label.text = "IDX: %s" % i


func set_texture_idx(i: int) -> void:
	tex_label.text = "Texture2D: %s" % i


func set_width(f: float) -> void:
	width_label.text = "Width: %s" % f


func set_flip(b: bool) -> void:
	flip_label.text = "Flip: %s" % b
